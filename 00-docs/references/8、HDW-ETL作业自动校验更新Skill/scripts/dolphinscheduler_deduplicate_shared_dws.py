#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config
from dolphinscheduler_prune_odr_workflow import DEFAULT_WORKFLOW_NAME, relation_payload, task_payload, write_json
from dolphinscheduler_relayout_split_workflows import build_locations
from dolphinscheduler_split_odr_workflow_by_profession import exact_workflow, update_workflow


ROOT = Path(__file__).resolve().parents[1]


# Keep each shared DWS only in the workflow whose specialty matches the table-name meaning.
KEEP_RULES = {
    "dws_bld_transfusion_d": "质量指标_口径前置_临床用血",
    "dws_crv_report_d": "质量指标_口径前置_医疗质量安全核心制度专业",
    "dws_drgs_main_type_d": "质量指标_口径前置_资源配置与运行",
    "dws_et_encounter_d": "质量指标_口径前置_急诊医学",
    "dws_et_resus_d": "质量指标_口径前置_急诊医学",
    "dws_icu_adm_d": "质量指标_口径前置_重症医学",
    "dws_icu_pat_d": "质量指标_口径前置_重症医学",
    "dws_inp_phm_d": "质量指标_口径前置_药事管理",
    "dws_mahp_main_d": "质量指标_口径前置_医疗服务能力与医院质量安全专业",
    "dws_medtech_lis_qc_sample_d": "质量指标_口径前置_临床检验",
    "dws_mr_manage_d": "质量指标_口径前置_医疗质量安全核心制度专业",
    "dws_oper_plst_d": "质量指标_口径前置_麻醉专业",
    "dws_thr_hdt_trt_d": "质量指标_口径前置_肾病专业",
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


def remove_dws_from_detail(detail: dict[str, Any], remove_dws: set[str]) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[str]]:
    tasks = detail["taskDefinitionList"]
    remove_codes = {
        int(task["code"])
        for task in tasks
        if str(task.get("name", "")).lower() in remove_dws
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
        if int(relation.get("postTaskCode") or -1) in kept_codes
        and int(relation.get("preTaskCode") or 0) not in remove_codes
    ]
    incoming = {int(relation.get("postTaskCode") or -1) for relation in relations}
    existing_root = {int(relation.get("postTaskCode") or -1) for relation in relations if int(relation.get("preTaskCode") or 0) == 0}
    for code, task in kept_by_code.items():
        if code not in incoming and code not in existing_root:
            relations.append(relation_payload(None, task))
    return kept_tasks, relations, removed_names


def main() -> int:
    parser = argparse.ArgumentParser(description="Keep duplicate shared DWS in only one split workflow by table-name meaning")
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_deduplicate_shared_dws_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code = client.ensure_project_code()

    workflow_remove_map: dict[str, set[str]] = {}
    current_locations: dict[str, list[str]] = {dws: [] for dws in KEEP_RULES}
    prefix = DEFAULT_WORKFLOW_NAME + "_"
    for dws, keep_workflow in KEEP_RULES.items():
        search = dws
        del search
        # Infer the two current workflows from the latest split payload convention in DolphinScheduler itself.
        for workflow_name in candidate_workflow_names(project_code, client, prefix):
            process_code, detail = fetch_detail(client, project_code, workflow_name)
            task_names = {str(task.get("name", "")).lower() for task in detail["taskDefinitionList"]}
            if dws not in task_names:
                continue
            current_locations[dws].append(workflow_name)
            if workflow_name != keep_workflow:
                workflow_remove_map.setdefault(workflow_name, set()).add(dws)

    summaries: list[dict[str, Any]] = []
    results: list[dict[str, Any]] = []
    for workflow_name, remove_dws in sorted(workflow_remove_map.items()):
        process_code, detail = fetch_detail(client, project_code, workflow_name)
        kept_tasks, relations, removed_names = remove_dws_from_detail(detail, remove_dws)
        payload = workflow_payload(detail, kept_tasks, relations)
        safe_name = workflow_name.replace("/", "_").replace("\\", "_")
        write_json(out_dir / "backups" / f"{safe_name}.json", detail)
        write_json(out_dir / "payloads" / f"{safe_name}.json", payload)
        summaries.append({
            "workflowName": workflow_name,
            "workflowCode": process_code,
            "removedDws": sorted(removed_names),
            "beforeTaskCount": len(detail["taskDefinitionList"]),
            "afterTaskCount": len(kept_tasks),
            "beforeRelationCount": len(detail["processTaskRelationList"]),
            "afterRelationCount": len(relations),
        })
        if args.execute:
            response = update_workflow(client, project_code, process_code, payload)
            failed = bool(isinstance(response, dict) and response.get("code") not in (0, "0", None))
            results.append({"workflowName": workflow_name, "failed": failed, "response": response})

    write_json(out_dir / "deduplicate_plan.json", {
        "dryRun": not args.execute,
        "keepRules": KEEP_RULES,
        "currentLocations": current_locations,
        "summary": summaries,
    })
    if args.execute:
        write_json(out_dir / "execute_results.json", results)

    print(json.dumps({
        "dryRun": not args.execute,
        "outDir": str(out_dir),
        "affectedWorkflowCount": len(summaries),
        "removedDwsReferences": sum(len(item["removedDws"]) for item in summaries),
        "updatedCount": len(results),
        "failedCount": sum(1 for item in results if item.get("failed")),
    }, ensure_ascii=False, indent=2))
    return 1 if any(item.get("failed") for item in results) else 0


def candidate_workflow_names(project_code: str, client: DolphinSchedulerClient, prefix: str) -> list[str]:
    path = client.endpoint("process_definitions").format(project_code=project_code)
    response = client.request_json(path, data={"pageNo": 1, "pageSize": 200, "searchVal": prefix}, method="GET")
    data = client.payload_data(response)
    definitions = data.get("totalList") or data.get("list") or [] if isinstance(data, dict) else data or []
    names: list[str] = []
    for definition in definitions:
        if isinstance(definition, dict) and isinstance(definition.get("processDefinition"), dict):
            definition = definition["processDefinition"]
        if not isinstance(definition, dict):
            continue
        name = str(definition.get("name") or definition.get("processDefinitionName") or "")
        if name.startswith(prefix):
            names.append(name)
    return sorted(set(names))


def fetch_detail(client: DolphinSchedulerClient, project_code: str, workflow_name: str) -> tuple[str, dict[str, Any]]:
    workflow = exact_workflow(client, project_code, workflow_name)
    if not workflow:
        raise SystemExit(f"workflow not found: {workflow_name}")
    process_code = str(workflow.get("code") or workflow.get("id"))
    path = client.endpoint("process_definition").format(project_code=project_code, process_definition_code=process_code)
    return process_code, client.payload_data(client.request_json(path, method="GET"))


def exact_workflow(client: DolphinSchedulerClient, project_code: str, workflow_name: str) -> dict[str, Any] | None:
    path = client.endpoint("process_definitions").format(project_code=project_code)
    response = client.request_json(path, data={"pageNo": 1, "pageSize": 100, "searchVal": workflow_name}, method="GET")
    data = client.payload_data(response)
    definitions = data.get("totalList") or data.get("list") or [] if isinstance(data, dict) else data or []
    for definition in definitions:
        if isinstance(definition, dict) and isinstance(definition.get("processDefinition"), dict):
            definition = definition["processDefinition"]
        if not isinstance(definition, dict):
            continue
        name = str(definition.get("name") or definition.get("processDefinitionName") or "")
        if name == workflow_name:
            return definition
    return None


if __name__ == "__main__":
    raise SystemExit(main())
