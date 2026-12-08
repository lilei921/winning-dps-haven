#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config, load_json
from dolphinscheduler_prune_odr_workflow import CATALOG_DIR, DEFAULT_WORKFLOW_NAME, task_payload, write_json
from dolphinscheduler_split_odr_workflow_by_profession import exact_workflow, update_workflow


ROOT = Path(__file__).resolve().parents[1]


def load_profession_workflow_names(prefix: str) -> list[str]:
    profession_index = load_json(CATALOG_DIR / "odr_dws_ads_catalog.profession_index.json")
    return [f"{prefix}_{profession_name}" for profession_name in profession_index.keys()]


def fetch_workflow_detail(client: DolphinSchedulerClient, project_code: str, workflow_name: str) -> tuple[str, dict[str, Any]]:
    workflow = exact_workflow(client, project_code, workflow_name)
    if not workflow:
        raise SystemExit(f"workflow not found: {workflow_name}")
    process_code = str(workflow.get("code") or workflow.get("id"))
    detail_path = client.endpoint("process_definition").format(
        project_code=project_code,
        process_definition_code=process_code,
    )
    return process_code, client.payload_data(client.request_json(detail_path, method="GET"))


def relation_payload_from_existing(relation: dict[str, Any]) -> dict[str, Any]:
    return {
        "name": relation.get("name") or "",
        "preTaskCode": relation.get("preTaskCode", 0),
        "preTaskVersion": relation.get("preTaskVersion", 0),
        "postTaskCode": relation.get("postTaskCode"),
        "postTaskVersion": relation.get("postTaskVersion", 1),
        "conditionType": relation.get("conditionType") or "NONE",
        "conditionParams": relation.get("conditionParams") or {},
    }


def ordered_task_names(tasks: list[dict[str, Any]], relations: list[dict[str, Any]]) -> tuple[list[str], list[str], list[str]]:
    by_code = {int(task["code"]): str(task["name"]) for task in tasks}
    dws_names = sorted(name for name in by_code.values() if name.lower().startswith("dws_"))
    ads_names = sorted(name for name in by_code.values() if name.lower().startswith("ads_"))
    other_names = sorted(name for name in by_code.values() if not name.lower().startswith(("dws_", "ads_")))

    dws_by_ads_order: list[str] = []
    for ads_name in ads_names:
        ads_codes = {code for code, name in by_code.items() if name == ads_name}
        for relation in relations:
            if int(relation.get("postTaskCode") or -1) not in ads_codes:
                continue
            pre_name = by_code.get(int(relation.get("preTaskCode") or -1), "")
            if pre_name.lower().startswith("dws_") and pre_name not in dws_by_ads_order:
                dws_by_ads_order.append(pre_name)
    dws_names = [*dws_by_ads_order, *[name for name in dws_names if name not in dws_by_ads_order]]
    return dws_names, ads_names, other_names


def collision_free_y(items: list[tuple[str, float]], spacing: int) -> dict[str, int]:
    result: dict[str, int] = {}
    current = 0
    for name, proposed in sorted(items, key=lambda item: (item[1], item[0])):
        y = max(int(round(proposed / spacing) * spacing), current)
        result[name] = y
        current = y + spacing
    return result


def build_locations(tasks: list[dict[str, Any]], relations: list[dict[str, Any]]) -> list[dict[str, Any]]:
    spacing = 130
    x_other = 120
    x_dws = 360
    x_ads = 860

    by_name = {str(task["name"]): task for task in tasks}
    by_code = {int(task["code"]): str(task["name"]) for task in tasks}
    dws_names, ads_names, other_names = ordered_task_names(tasks, relations)

    dws_y = {name: index * spacing for index, name in enumerate(dws_names)}
    ads_proposals: list[tuple[str, float]] = []
    for index, ads_name in enumerate(ads_names):
        ads_code = int(by_name[ads_name]["code"])
        dependency_ys: list[int] = []
        for relation in relations:
            if int(relation.get("postTaskCode") or -1) != ads_code:
                continue
            pre_name = by_code.get(int(relation.get("preTaskCode") or -1), "")
            if pre_name in dws_y:
                dependency_ys.append(dws_y[pre_name])
        proposed = sum(dependency_ys) / len(dependency_ys) if dependency_ys else index * spacing
        ads_proposals.append((ads_name, proposed))
    ads_y = collision_free_y(ads_proposals, spacing)
    other_y = {name: index * spacing for index, name in enumerate(other_names)}

    locations: list[dict[str, Any]] = []
    for name in other_names:
        locations.append({"taskCode": int(by_name[name]["code"]), "x": x_other, "y": other_y[name]})
    for name in dws_names:
        locations.append({"taskCode": int(by_name[name]["code"]), "x": x_dws, "y": dws_y[name]})
    for name in ads_names:
        locations.append({"taskCode": int(by_name[name]["code"]), "x": x_ads, "y": ads_y[name]})
    return sorted(locations, key=lambda item: (item["y"], item["x"], item["taskCode"]))


def build_update_payload(detail: dict[str, Any], locations: list[dict[str, Any]]) -> dict[str, Any]:
    process = detail["processDefinition"]
    tasks = detail["taskDefinitionList"]
    relations = detail["processTaskRelationList"]
    return {
        "name": process["name"],
        "description": process.get("description") or "",
        "globalParams": process.get("globalParams") or "[]",
        "locations": json.dumps(locations, ensure_ascii=False, separators=(",", ":")),
        "timeout": process.get("timeout", 0) or 0,
        "tenantCode": process.get("tenantCode") or "default",
        "executionType": process.get("executionType") or "PARALLEL",
        "taskRelationJson": json.dumps([relation_payload_from_existing(item) for item in relations], ensure_ascii=False, separators=(",", ":")),
        "taskDefinitionJson": json.dumps([task_payload(task) for task in tasks], ensure_ascii=False, separators=(",", ":")),
    }


def summarize_layout(detail: dict[str, Any], locations: list[dict[str, Any]]) -> dict[str, Any]:
    tasks = detail["taskDefinitionList"]
    code_to_name = {int(task["code"]): str(task["name"]) for task in tasks}
    dws = [item for item in locations if code_to_name.get(int(item["taskCode"]), "").lower().startswith("dws_")]
    ads = [item for item in locations if code_to_name.get(int(item["taskCode"]), "").lower().startswith("ads_")]
    return {
        "workflowName": detail["processDefinition"]["name"],
        "workflowCode": str(detail["processDefinition"]["code"]),
        "taskCount": len(tasks),
        "relationCount": len(detail["processTaskRelationList"]),
        "dwsCount": len(dws),
        "adsCount": len(ads),
        "dwsX": sorted({item["x"] for item in dws}),
        "adsX": sorted({item["x"] for item in ads}),
        "minY": min((item["y"] for item in locations), default=0),
        "maxY": max((item["y"] for item in locations), default=0),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Relayout split DolphinScheduler ODR workflows for readable DWS/ADS columns")
    parser.add_argument("--workflow-prefix", default=DEFAULT_WORKFLOW_NAME)
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_relayout_split_workflows_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code = client.ensure_project_code()

    workflow_names = load_profession_workflow_names(args.workflow_prefix)
    summaries: list[dict[str, Any]] = []
    results: list[dict[str, Any]] = []
    for workflow_name in workflow_names:
        process_code, detail = fetch_workflow_detail(client, project_code, workflow_name)
        locations = build_locations(detail["taskDefinitionList"], detail["processTaskRelationList"])
        payload = build_update_payload(detail, locations)
        safe_name = workflow_name.replace("/", "_").replace("\\", "_")
        write_json(out_dir / "backups" / f"{safe_name}.json", detail)
        write_json(out_dir / "payloads" / f"{safe_name}.json", payload)
        summaries.append(summarize_layout(detail, locations))
        if args.execute:
            response = update_workflow(client, project_code, process_code, payload)
            failed = bool(isinstance(response, dict) and response.get("code") not in (0, "0", None))
            results.append({"workflowName": workflow_name, "workflowCode": process_code, "failed": failed, "response": response})

    write_json(out_dir / "layout_plan.json", {
        "dryRun": not args.execute,
        "workflowPrefix": args.workflow_prefix,
        "workflowCount": len(workflow_names),
        "summaries": summaries,
    })
    if args.execute:
        write_json(out_dir / "execute_results.json", results)

    print(json.dumps({
        "dryRun": not args.execute,
        "outDir": str(out_dir),
        "workflowCount": len(workflow_names),
        "updatedCount": len(results),
        "failedCount": sum(1 for item in results if item.get("failed")),
    }, ensure_ascii=False, indent=2))
    return 1 if any(item.get("failed") for item in results) else 0


if __name__ == "__main__":
    raise SystemExit(main())
