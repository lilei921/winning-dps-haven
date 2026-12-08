#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config, load_json
from dolphinscheduler_prune_odr_workflow import (
    CATALOG_DIR,
    DEFAULT_WORKFLOW_NAME,
    fetch_workflow,
    relation_payload,
    task_payload,
    write_json,
)


ROOT = Path(__file__).resolve().parents[1]


def unique(values: list[str]) -> list[str]:
    result: list[str] = []
    for value in values:
        text = str(value).lower()
        if text and text not in result:
            result.append(text)
    return result


def load_catalogs() -> tuple[dict[str, Any], dict[str, Any], dict[str, list[str]]]:
    profession_index = load_json(CATALOG_DIR / "odr_dws_ads_catalog.profession_index.json")
    task_index = load_json(CATALOG_DIR / "odr_dws_ads_catalog.task_index.json")
    ads_dependencies = load_json(CATALOG_DIR / "odr_dws_ads_catalog.ads_dependency_index.json")
    return profession_index, {str(k).lower(): v for k, v in task_index.items()}, {
        str(k).lower(): [str(item).lower() for item in v]
        for k, v in ads_dependencies.items()
    }


def exact_workflow(client: DolphinSchedulerClient, project_code: str, workflow_name: str) -> dict[str, Any] | None:
    path = client.endpoint("process_definitions").format(project_code=project_code)
    response = client.request_json(
        path,
        data={"pageNo": 1, "pageSize": 100, "searchVal": workflow_name},
        method="GET",
    )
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


def build_profession_task_names(
    profession_item: dict[str, Any],
    ads_dependencies: dict[str, list[str]],
) -> list[str]:
    dws_names = unique([*profession_item.get("dws_tables", [])])
    ads_names = unique([*profession_item.get("ads_tables", [])])
    for ads_name in ads_names:
        dws_names = unique([*dws_names, *ads_dependencies.get(ads_name, [])])
    return unique([*dws_names, *ads_names])


def build_profession_definition(
    *,
    source_detail: dict[str, Any],
    workflow_prefix: str,
    profession_name: str,
    profession_item: dict[str, Any],
    ads_dependencies: dict[str, list[str]],
) -> dict[str, Any]:
    source_process = source_detail["processDefinition"]
    source_tasks = source_detail["taskDefinitionList"]
    source_locations = json.loads(source_process.get("locations") or "[]")
    source_by_name = {str(task.get("name", "")).lower(): task for task in source_tasks}
    location_by_code = {int(item.get("taskCode")): item for item in source_locations if item.get("taskCode") is not None}

    selected_names = build_profession_task_names(profession_item, ads_dependencies)
    present_names = [name for name in selected_names if name in source_by_name]
    missing_names = [name for name in selected_names if name not in source_by_name]
    selected_tasks = [source_by_name[name] for name in present_names]
    selected_by_name = {str(task["name"]).lower(): task for task in selected_tasks}

    relations: list[dict[str, Any]] = []
    has_predecessor: set[str] = set()
    missing_dependency_edges: list[dict[str, str]] = []
    ads_names = unique([*profession_item.get("ads_tables", [])])
    for ads_name in ads_names:
        if ads_name not in selected_by_name:
            continue
        post_task = selected_by_name[ads_name]
        for dependency in ads_dependencies.get(ads_name, []):
            if dependency not in selected_names:
                continue
            pre_task = selected_by_name.get(dependency)
            if not pre_task:
                missing_dependency_edges.append({"ads": ads_name, "missing_dws": dependency})
                continue
            relations.append(relation_payload(pre_task, post_task))
            has_predecessor.add(ads_name)

    for name, task in selected_by_name.items():
        if name not in has_predecessor:
            relations.append(relation_payload(None, task))

    locations = [
        location_by_code[int(task["code"])]
        for task in selected_tasks
        if int(task["code"]) in location_by_code
    ]
    workflow_name = f"{workflow_prefix}_{profession_name}"
    payload = {
        "name": workflow_name,
        "description": f"{source_process.get('description') or ''}；按专业拆分：{profession_name}",
        "globalParams": source_process.get("globalParams") or "[]",
        "locations": json.dumps(locations, ensure_ascii=False, separators=(",", ":")),
        "timeout": source_process.get("timeout", 0) or 0,
        "tenantCode": source_process.get("tenantCode") or "default",
        "executionType": source_process.get("executionType") or "PARALLEL",
        "taskRelationJson": json.dumps(relations, ensure_ascii=False, separators=(",", ":")),
        "taskDefinitionJson": json.dumps([task_payload(task) for task in selected_tasks], ensure_ascii=False, separators=(",", ":")),
    }
    return {
        "workflowName": workflow_name,
        "profession": profession_name,
        "payload": payload,
        "taskNames": [task["name"] for task in selected_tasks],
        "missingTasks": missing_names,
        "missingDependencyEdges": missing_dependency_edges,
        "taskCount": len(selected_tasks),
        "relationCount": len(relations),
        "dwsCount": sum(1 for task in selected_tasks if str(task["name"]).lower().startswith("dws_")),
        "adsCount": sum(1 for task in selected_tasks if str(task["name"]).lower().startswith("ads_")),
    }


def create_workflow(client: DolphinSchedulerClient, project_code: str, payload: dict[str, Any]) -> Any:
    path = client.endpoint("process_definitions").format(project_code=project_code)
    return client.request_json(path, data=payload, method="POST", form=True)


def update_workflow(client: DolphinSchedulerClient, project_code: str, process_code: str, payload: dict[str, Any]) -> Any:
    endpoint = client.config.get("endpoints", {}).get(
        "update_process_definition",
        "/projects/{project_code}/process-definition/{process_definition_code}",
    )
    path = endpoint.format(project_code=project_code, process_definition_code=process_code)
    return client.request_json(path, data=payload, method="PUT", form=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Split an ODR DolphinScheduler workflow into one workflow per profession")
    parser.add_argument("--source-workflow-name", default=DEFAULT_WORKFLOW_NAME)
    parser.add_argument("--workflow-prefix", default=DEFAULT_WORKFLOW_NAME)
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    parser.add_argument("--update-existing", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_split_odr_workflow_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code, source_code, source_detail = fetch_workflow(client, args.source_workflow_name)
    profession_index, _task_index, ads_dependencies = load_catalogs()

    definitions: list[dict[str, Any]] = []
    for profession_name, profession_item in profession_index.items():
        definitions.append(
            build_profession_definition(
                source_detail=source_detail,
                workflow_prefix=args.workflow_prefix,
                profession_name=profession_name,
                profession_item=profession_item,
                ads_dependencies=ads_dependencies,
            )
        )

    summary_rows = [
        {
            "profession": item["profession"],
            "workflowName": item["workflowName"],
            "taskCount": item["taskCount"],
            "dwsCount": item["dwsCount"],
            "adsCount": item["adsCount"],
            "relationCount": item["relationCount"],
            "missingTaskCount": len(item["missingTasks"]),
            "missingTasks": item["missingTasks"],
            "missingDependencyEdgeCount": len(item["missingDependencyEdges"]),
        }
        for item in definitions
    ]
    write_json(out_dir / "source_workflow_backup.json", source_detail)
    write_json(out_dir / "split_plan.json", {
        "dryRun": not args.execute,
        "sourceWorkflowName": args.source_workflow_name,
        "sourceWorkflowCode": source_code,
        "workflowPrefix": args.workflow_prefix,
        "professionCount": len(definitions),
        "totalTaskReferences": sum(item["taskCount"] for item in definitions),
        "summary": summary_rows,
    })
    payload_dir = out_dir / "payloads"
    for item in definitions:
        safe_name = item["workflowName"].replace("/", "_").replace("\\", "_")
        write_json(payload_dir / f"{safe_name}.json", item["payload"])

    results: list[dict[str, Any]] = []
    if args.execute:
        for item in definitions:
            existing = exact_workflow(client, project_code, item["workflowName"])
            if existing and not args.update_existing:
                results.append({
                    "workflowName": item["workflowName"],
                    "action": "skipped_existing",
                    "code": str(existing.get("code") or existing.get("id")),
                })
                continue
            if existing:
                code = str(existing.get("code") or existing.get("id"))
                response = update_workflow(client, project_code, code, item["payload"])
                action = "updated"
            else:
                response = create_workflow(client, project_code, item["payload"])
                action = "created"
            failed = bool(isinstance(response, dict) and response.get("code") not in (0, "0", None))
            results.append({
                "workflowName": item["workflowName"],
                "profession": item["profession"],
                "action": action,
                "failed": failed,
                "response": response,
            })
        write_json(out_dir / "execute_results.json", results)

    failed_count = sum(1 for item in results if item.get("failed"))
    print(json.dumps({
        "dryRun": not args.execute,
        "outDir": str(out_dir),
        "sourceWorkflowName": args.source_workflow_name,
        "sourceWorkflowCode": source_code,
        "professionCount": len(definitions),
        "createdOrUpdated": sum(1 for item in results if item.get("action") in {"created", "updated"}),
        "skippedExisting": sum(1 for item in results if item.get("action") == "skipped_existing"),
        "failedCount": failed_count,
        "totalMissingTaskCount": sum(len(item["missingTasks"]) for item in definitions),
    }, ensure_ascii=False, indent=2))
    return 1 if failed_count else 0


if __name__ == "__main__":
    raise SystemExit(main())
