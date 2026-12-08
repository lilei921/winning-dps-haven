#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_deduplicate_shared_dws import candidate_workflow_names, fetch_detail, remove_dws_from_detail
from dolphinscheduler_move_common_dws_to_public import PUBLIC_WORKFLOW, normalize_relation, workflow_payload
from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config, load_json
from dolphinscheduler_prune_odr_workflow import CATALOG_DIR, DEFAULT_WORKFLOW_NAME, relation_payload, write_json
from dolphinscheduler_split_odr_workflow_by_profession import update_workflow


ROOT = Path(__file__).resolve().parents[1]
COMMON_ADS = ["ads_ae_main_d", "ads_outp_visit_d"]


def load_ads_dependencies() -> dict[str, list[str]]:
    data = load_json(CATALOG_DIR / "odr_dws_ads_catalog.ads_dependency_index.json")
    return {str(k).lower(): [str(item).lower() for item in v] for k, v in data.items()}


def remove_ads_from_detail(detail: dict[str, Any], remove_ads: set[str]) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[str]]:
    tasks = detail["taskDefinitionList"]
    remove_codes = {
        int(task["code"])
        for task in tasks
        if str(task.get("name", "")).lower() in remove_ads
    }
    removed_names = [
        str(task.get("name", ""))
        for task in tasks
        if int(task["code"]) in remove_codes
    ]
    kept_tasks = [task for task in tasks if int(task["code"]) not in remove_codes]
    kept_codes = {int(task["code"]) for task in kept_tasks}
    kept_by_code = {int(task["code"]): task for task in kept_tasks}
    relations = [
        normalize_relation(relation)
        for relation in detail["processTaskRelationList"]
        if int(relation.get("postTaskCode") or -1) not in remove_codes
        and int(relation.get("postTaskCode") or -1) in kept_codes
        and (int(relation.get("preTaskCode") or 0) == 0 or int(relation.get("preTaskCode") or -1) in kept_codes)
    ]
    incoming = {int(relation.get("postTaskCode") or -1) for relation in relations}
    for code, task in kept_by_code.items():
        if code not in incoming:
            relations.append(relation_payload(None, task))
    return kept_tasks, relations, removed_names


def add_ads_to_public(
    public_detail: dict[str, Any],
    source_tasks: dict[str, dict[str, Any]],
    ads_dependencies: dict[str, list[str]],
) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[str], list[dict[str, str]]]:
    tasks = list(public_detail["taskDefinitionList"])
    relations = [normalize_relation(item) for item in public_detail["processTaskRelationList"]]
    by_name = {str(task.get("name", "")).lower(): task for task in tasks}
    added: list[str] = []
    missing_edges: list[dict[str, str]] = []

    for ads in COMMON_ADS:
        if ads not in by_name:
            source_task = source_tasks.get(ads)
            if not source_task:
                missing_edges.append({"ads": ads, "missing_ads_task": ads})
                continue
            tasks.append(source_task)
            by_name[ads] = source_task
            added.append(ads)

        ads_task = by_name[ads]
        ads_code = int(ads_task["code"])
        relations = [item for item in relations if int(item.get("postTaskCode") or -1) != ads_code]
        has_dependency = False
        for dependency in ads_dependencies.get(ads, []):
            pre_task = by_name.get(dependency)
            if not pre_task:
                missing_edges.append({"ads": ads, "missing_dws": dependency})
                continue
            relations.append(relation_payload(pre_task, ads_task))
            has_dependency = True
        if not has_dependency:
            relations.append(relation_payload(None, ads_task))
    return tasks, relations, added, missing_edges


def main() -> int:
    parser = argparse.ArgumentParser(description="Move common ADS tasks to the public split workflow")
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_move_common_ads_to_public_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code = client.ensure_project_code()
    workflow_names = candidate_workflow_names(project_code, client, DEFAULT_WORKFLOW_NAME + "_")
    ads_dependencies = load_ads_dependencies()

    workflow_details: dict[str, tuple[str, dict[str, Any]]] = {}
    current_locations: dict[str, list[str]] = {ads: [] for ads in COMMON_ADS}
    source_tasks: dict[str, dict[str, Any]] = {}
    for workflow_name in workflow_names:
        process_code, detail = fetch_detail(client, project_code, workflow_name)
        workflow_details[workflow_name] = (process_code, detail)
        for task in detail["taskDefinitionList"]:
            task_name = str(task.get("name", "")).lower()
            if task_name not in COMMON_ADS:
                continue
            current_locations[task_name].append(workflow_name)
            source_tasks.setdefault(task_name, task)

    if PUBLIC_WORKFLOW not in workflow_details:
        raise SystemExit(f"public workflow not found: {PUBLIC_WORKFLOW}")

    updates: list[dict[str, Any]] = []
    public_code, public_detail = workflow_details[PUBLIC_WORKFLOW]
    public_tasks, public_relations, added_to_public, missing_edges = add_ads_to_public(public_detail, source_tasks, ads_dependencies)
    updates.append({
        "workflowName": PUBLIC_WORKFLOW,
        "workflowCode": public_code,
        "action": "add_to_public",
        "addedAds": added_to_public,
        "removedAds": [],
        "missingEdges": missing_edges,
        "payload": workflow_payload(public_detail, public_tasks, public_relations),
        "backup": public_detail,
        "beforeTaskCount": len(public_detail["taskDefinitionList"]),
        "afterTaskCount": len(public_tasks),
        "beforeRelationCount": len(public_detail["processTaskRelationList"]),
        "afterRelationCount": len(public_relations),
    })

    for workflow_name, (process_code, detail) in sorted(workflow_details.items()):
        if workflow_name == PUBLIC_WORKFLOW:
            continue
        task_names = {str(task.get("name", "")).lower() for task in detail["taskDefinitionList"]}
        remove_ads = set(COMMON_ADS) & task_names
        if not remove_ads:
            continue
        kept_tasks, relations, removed_names = remove_ads_from_detail(detail, remove_ads)
        updates.append({
            "workflowName": workflow_name,
            "workflowCode": process_code,
            "action": "remove_from_non_public",
            "addedAds": [],
            "removedAds": sorted(removed_names),
            "missingEdges": [],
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
            "addedAds",
            "removedAds",
            "missingEdges",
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
        "commonAds": COMMON_ADS,
        "adsDependencies": {ads: ads_dependencies.get(ads, []) for ads in COMMON_ADS},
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
        "removedFromNonPublic": sum(len(item["removedAds"]) for item in updates),
        "missingEdgeCount": sum(len(item["missingEdges"]) for item in updates),
        "updatedCount": len(results),
        "failedCount": sum(1 for item in results if item.get("failed")),
    }, ensure_ascii=False, indent=2))
    return 1 if any(item.get("failed") for item in results) else 0


if __name__ == "__main__":
    raise SystemExit(main())
