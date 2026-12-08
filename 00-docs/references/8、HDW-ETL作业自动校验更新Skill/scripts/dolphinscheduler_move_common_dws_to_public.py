#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_deduplicate_shared_dws import (
    candidate_workflow_names,
    fetch_detail,
    remove_dws_from_detail,
)
from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config
from dolphinscheduler_prune_odr_workflow import DEFAULT_WORKFLOW_NAME, relation_payload, task_payload, write_json
from dolphinscheduler_relayout_split_workflows import build_locations
from dolphinscheduler_split_odr_workflow_by_profession import update_workflow


ROOT = Path(__file__).resolve().parents[1]
PUBLIC_WORKFLOW = "质量指标_口径前置_公共"
COMMON_DWS = [
    "dws_inp_encounter_d",
    "dws_outp_visit_d",
    "dws_ae_main_d",
    "dws_oper_exec_proc_d",
    "dws_inp_record_d",
    "dws_outp_encounter_d",
]


def normalize_relation(relation: dict[str, Any]) -> dict[str, Any]:
    return {
        "name": relation.get("name") or "",
        "preTaskCode": relation.get("preTaskCode", 0),
        "preTaskVersion": relation.get("preTaskVersion", 0),
        "postTaskCode": relation.get("postTaskCode"),
        "postTaskVersion": relation.get("postTaskVersion", 1),
        "conditionType": relation.get("conditionType") or "NONE",
        "conditionParams": relation.get("conditionParams") or {},
    }


def workflow_payload(detail: dict[str, Any], tasks: list[dict[str, Any]], relations: list[dict[str, Any]]) -> dict[str, Any]:
    process = detail["processDefinition"]
    locations = build_locations(tasks, relations)
    return {
        "name": process["name"],
        "description": process.get("description") or "",
        "globalParams": process.get("globalParams") or "[]",
        "locations": json.dumps(locations, ensure_ascii=False, separators=(",", ":")),
        "timeout": process.get("timeout", 0) or 0,
        "tenantCode": process.get("tenantCode") or "default",
        "executionType": process.get("executionType") or "PARALLEL",
        "taskRelationJson": json.dumps(relations, ensure_ascii=False, separators=(",", ":")),
        "taskDefinitionJson": json.dumps([task_payload(task) for task in tasks], ensure_ascii=False, separators=(",", ":")),
    }


def root_relation_exists(relations: list[dict[str, Any]], task_code: int) -> bool:
    return any(int(item.get("preTaskCode") or 0) == 0 and int(item.get("postTaskCode") or -1) == task_code for item in relations)


def add_missing_dws_to_public(
    public_detail: dict[str, Any],
    source_tasks: dict[str, dict[str, Any]],
) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[str]]:
    tasks = list(public_detail["taskDefinitionList"])
    relations = [normalize_relation(item) for item in public_detail["processTaskRelationList"]]
    existing = {str(task.get("name", "")).lower(): task for task in tasks}
    added: list[str] = []
    for dws in COMMON_DWS:
        if dws in existing:
            task = existing[dws]
            if not root_relation_exists(relations, int(task["code"])):
                relations.append(relation_payload(None, task))
            continue
        source_task = source_tasks.get(dws)
        if not source_task:
            continue
        tasks.append(source_task)
        existing[dws] = source_task
        relations.append(relation_payload(None, source_task))
        added.append(dws)
    return tasks, relations, added


def main() -> int:
    parser = argparse.ArgumentParser(description="Move common DWS tasks to the public split workflow")
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_move_common_dws_to_public_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code = client.ensure_project_code()
    workflow_names = candidate_workflow_names(project_code, client, DEFAULT_WORKFLOW_NAME + "_")

    workflow_details: dict[str, tuple[str, dict[str, Any]]] = {}
    current_locations: dict[str, list[str]] = {dws: [] for dws in COMMON_DWS}
    source_tasks: dict[str, dict[str, Any]] = {}
    for workflow_name in workflow_names:
        process_code, detail = fetch_detail(client, project_code, workflow_name)
        workflow_details[workflow_name] = (process_code, detail)
        for task in detail["taskDefinitionList"]:
            task_name = str(task.get("name", "")).lower()
            if task_name not in COMMON_DWS:
                continue
            current_locations[task_name].append(workflow_name)
            source_tasks.setdefault(task_name, task)

    if PUBLIC_WORKFLOW not in workflow_details:
        raise SystemExit(f"public workflow not found: {PUBLIC_WORKFLOW}")

    updates: list[dict[str, Any]] = []
    public_code, public_detail = workflow_details[PUBLIC_WORKFLOW]
    public_tasks, public_relations, added_to_public = add_missing_dws_to_public(public_detail, source_tasks)
    if added_to_public:
        updates.append({
            "workflowName": PUBLIC_WORKFLOW,
            "workflowCode": public_code,
            "action": "add_to_public",
            "addedDws": added_to_public,
            "removedDws": [],
            "payload": workflow_payload(public_detail, public_tasks, public_relations),
            "backup": public_detail,
        })

    for workflow_name, (process_code, detail) in sorted(workflow_details.items()):
        if workflow_name == PUBLIC_WORKFLOW:
            continue
        task_names = {str(task.get("name", "")).lower() for task in detail["taskDefinitionList"]}
        remove_dws = set(COMMON_DWS) & task_names
        if not remove_dws:
            continue
        kept_tasks, relations, removed_names = remove_dws_from_detail(detail, remove_dws)
        updates.append({
            "workflowName": workflow_name,
            "workflowCode": process_code,
            "action": "remove_from_non_public",
            "addedDws": [],
            "removedDws": sorted(removed_names),
            "payload": workflow_payload(detail, kept_tasks, relations),
            "backup": detail,
            "beforeTaskCount": len(detail["taskDefinitionList"]),
            "afterTaskCount": len(kept_tasks),
            "beforeRelationCount": len(detail["processTaskRelationList"]),
            "afterRelationCount": len(relations),
        })

    plan_rows: list[dict[str, Any]] = []
    results: list[dict[str, Any]] = []
    for item in updates:
        safe_name = item["workflowName"].replace("/", "_").replace("\\", "_")
        write_json(out_dir / "backups" / f"{safe_name}.json", item["backup"])
        write_json(out_dir / "payloads" / f"{safe_name}.json", item["payload"])
        plan_rows.append({k: item.get(k) for k in [
            "workflowName",
            "workflowCode",
            "action",
            "addedDws",
            "removedDws",
            "beforeTaskCount",
            "afterTaskCount",
            "beforeRelationCount",
            "afterRelationCount",
        ]})
        if args.execute:
            response = update_workflow(client, project_code, item["workflowCode"], item["payload"])
            failed = bool(isinstance(response, dict) and response.get("code") not in (0, "0", None))
            results.append({"workflowName": item["workflowName"], "failed": failed, "response": response})

    write_json(out_dir / "move_plan.json", {
        "dryRun": not args.execute,
        "publicWorkflow": PUBLIC_WORKFLOW,
        "commonDws": COMMON_DWS,
        "currentLocations": current_locations,
        "summary": plan_rows,
    })
    if args.execute:
        write_json(out_dir / "execute_results.json", results)

    print(json.dumps({
        "dryRun": not args.execute,
        "outDir": str(out_dir),
        "affectedWorkflowCount": len(updates),
        "addedToPublic": len(added_to_public),
        "removedFromNonPublic": sum(len(item["removedDws"]) for item in updates),
        "updatedCount": len(results),
        "failedCount": sum(1 for item in results if item.get("failed")),
    }, ensure_ascii=False, indent=2))
    return 1 if any(item.get("failed") for item in results) else 0


if __name__ == "__main__":
    raise SystemExit(main())
