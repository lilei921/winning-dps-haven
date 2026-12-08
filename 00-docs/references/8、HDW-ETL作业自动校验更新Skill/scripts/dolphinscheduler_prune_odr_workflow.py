#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config, load_json


ROOT = Path(__file__).resolve().parents[1]
CATALOG_DIR = ROOT / "references" / "odr-dws-ads-catalog"
DEFAULT_WORKFLOW_NAME = "质量指标_口径前置"


def unique(values: list[str]) -> list[str]:
    result: list[str] = []
    for value in values:
        if value and value not in result:
            result.append(value)
    return result


def write_json(path: Path, data: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")


def load_task_catalog() -> tuple[dict[str, Any], dict[str, list[str]]]:
    task_index = load_json(CATALOG_DIR / "odr_dws_ads_catalog.task_index.json")
    ads_dependencies = load_json(CATALOG_DIR / "odr_dws_ads_catalog.ads_dependency_index.json")
    return {str(k).lower(): v for k, v in task_index.items()}, {
        str(k).lower(): [str(item).lower() for item in v]
        for k, v in ads_dependencies.items()
    }


def fetch_workflow(client: DolphinSchedulerClient, workflow_name: str) -> tuple[str, str, dict[str, Any]]:
    config = dict(client.config)
    config.pop("process_definition_code", None)
    config.pop("process_definition_name", None)
    client.config = config
    client.workflow_name_pattern = workflow_name
    project_code = client.ensure_project_code()
    path = client.endpoint("process_definitions").format(project_code=project_code)
    response = client.request_json(
        path,
        data={"pageNo": 1, "pageSize": 100, "searchVal": workflow_name},
        method="GET",
    )
    data = client.payload_data(response)
    definitions = data.get("totalList") or data.get("list") or data if isinstance(data, dict) else data
    matches: list[dict[str, Any]] = []
    for definition in definitions or []:
        item = definition.get("processDefinition") if isinstance(definition, dict) else None
        if isinstance(item, dict):
            definition = item
        name = str(definition.get("name") or definition.get("processDefinitionName") or "")
        if name == workflow_name:
            matches.append(definition)
    if len(matches) != 1:
        raise SystemExit(f"workflow match count must be 1 for {workflow_name}: {len(matches)}")
    process_code = str(matches[0].get("code") or matches[0].get("id"))
    detail_path = client.endpoint("process_definition").format(
        project_code=project_code,
        process_definition_code=process_code,
    )
    return project_code, process_code, client.payload_data(client.request_json(detail_path, method="GET"))


def task_payload(task: dict[str, Any]) -> dict[str, Any]:
    keys = [
        "code",
        "name",
        "version",
        "description",
        "delayTime",
        "taskType",
        "taskParams",
        "flag",
        "taskPriority",
        "workerGroup",
        "environmentCode",
        "failRetryTimes",
        "failRetryInterval",
        "timeoutFlag",
        "timeoutNotifyStrategy",
        "timeout",
        "taskGroupId",
        "taskGroupPriority",
        "cpuQuota",
        "memoryMax",
    ]
    result = {key: task.get(key) for key in keys if key in task}
    result.setdefault("version", 1)
    result.setdefault("description", "")
    result.setdefault("flag", "YES")
    result.setdefault("taskPriority", "MEDIUM")
    result.setdefault("workerGroup", "default")
    result.setdefault("environmentCode", -1)
    result.setdefault("failRetryTimes", 0)
    result.setdefault("failRetryInterval", 1)
    result.setdefault("timeoutFlag", "CLOSE")
    result.setdefault("timeout", 0)
    result.setdefault("delayTime", 0)
    result.setdefault("taskGroupId", 0)
    result.setdefault("taskGroupPriority", 0)
    result.setdefault("cpuQuota", -1)
    result.setdefault("memoryMax", -1)
    return result


def relation_payload(pre_task: dict[str, Any] | None, post_task: dict[str, Any]) -> dict[str, Any]:
    return {
        "name": "",
        "preTaskCode": 0 if pre_task is None else pre_task["code"],
        "preTaskVersion": 0 if pre_task is None else pre_task.get("version", 1),
        "postTaskCode": post_task["code"],
        "postTaskVersion": post_task.get("version", 1),
        "conditionType": "NONE",
        "conditionParams": {},
    }


def build_pruned_definition(detail: dict[str, Any]) -> dict[str, Any]:
    task_index, ads_dependencies = load_task_catalog()
    process = detail["processDefinition"]
    tasks = detail["taskDefinitionList"]
    locations = json.loads(process.get("locations") or "[]")

    current_by_name = {str(task.get("name", "")).lower(): task for task in tasks}
    keep_names = [name for name in current_by_name if name in task_index]
    remove_names = [str(task.get("name", "")) for task in tasks if str(task.get("name", "")).lower() not in task_index]
    missing_names = sorted(name for name in task_index if name not in current_by_name)

    kept_tasks = [current_by_name[name] for name in keep_names]
    kept_by_name = {str(task["name"]).lower(): task for task in kept_tasks}
    kept_codes = {int(task["code"]) for task in kept_tasks}
    kept_locations = [item for item in locations if int(item.get("taskCode", -1)) in kept_codes]

    relations: list[dict[str, Any]] = []
    has_predecessor: set[str] = set()
    missing_dependency_edges: list[dict[str, str]] = []
    for name, task in kept_by_name.items():
        if not name.startswith("ads_"):
            continue
        dependencies = ads_dependencies.get(name) or task_index.get(name, {}).get("depends_on_dws") or []
        for dependency in dependencies:
            dependency = str(dependency).lower()
            pre_task = kept_by_name.get(dependency)
            if not pre_task:
                missing_dependency_edges.append({"ads": name, "missing_dws": dependency})
                continue
            relations.append(relation_payload(pre_task, task))
            has_predecessor.add(name)

    for name, task in kept_by_name.items():
        if name not in has_predecessor:
            relations.append(relation_payload(None, task))

    payload = {
        "name": process["name"],
        "description": process.get("description") or "",
        "globalParams": process.get("globalParams") or "[]",
        "locations": json.dumps(kept_locations, ensure_ascii=False, separators=(",", ":")),
        "timeout": process.get("timeout", 0) or 0,
        "tenantCode": process.get("tenantCode") or "default",
        "executionType": process.get("executionType") or "PARALLEL",
        "taskRelationJson": json.dumps(relations, ensure_ascii=False, separators=(",", ":")),
        "taskDefinitionJson": json.dumps([task_payload(task) for task in kept_tasks], ensure_ascii=False, separators=(",", ":")),
    }

    return {
        "process": process,
        "payload": payload,
        "summary": {
            "workflowName": process["name"],
            "workflowCode": str(process["code"]),
            "releaseState": process.get("releaseState"),
            "originalTaskCount": len(tasks),
            "catalogTaskCount": len(task_index),
            "keptTaskCount": len(kept_tasks),
            "removedTaskCount": len(remove_names),
            "missingCatalogTaskCount": len(missing_names),
            "newRelationCount": len(relations),
            "missingDependencyEdgeCount": len(missing_dependency_edges),
        },
        "keptTasks": [task["name"] for task in kept_tasks],
        "removedTasks": remove_names,
        "missingCatalogTasks": missing_names,
        "missingDependencyEdges": missing_dependency_edges,
        "relations": relations,
    }


def update_workflow(client: DolphinSchedulerClient, project_code: str, process_code: str, payload: dict[str, Any]) -> Any:
    endpoint = client.config.get("endpoints", {}).get(
        "update_process_definition",
        "/projects/{project_code}/process-definition/{process_definition_code}",
    )
    path = endpoint.format(project_code=project_code, process_definition_code=process_code)
    return client.request_json(path, data=payload, method="PUT", form=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Prune DolphinScheduler ODR workflow to DWS/ADS tasks used by local KB")
    parser.add_argument("--workflow-name", default=DEFAULT_WORKFLOW_NAME)
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_prune_odr_workflow_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code, process_code, detail = fetch_workflow(client, args.workflow_name)
    result = build_pruned_definition(detail)

    write_json(out_dir / "workflow_backup.json", detail)
    write_json(out_dir / "prune_plan.json", {k: result[k] for k in ["summary", "keptTasks", "removedTasks", "missingCatalogTasks", "missingDependencyEdges"]})
    write_json(out_dir / "update_payload.json", result["payload"])

    response = None
    if args.execute:
        response = update_workflow(client, project_code, process_code, result["payload"])
        write_json(out_dir / "update_response.json", response)

    print(json.dumps({"dryRun": not args.execute, "outDir": str(out_dir), **result["summary"], "response": response}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
