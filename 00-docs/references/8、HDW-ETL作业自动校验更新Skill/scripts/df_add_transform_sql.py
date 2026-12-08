#!/usr/bin/env python3
"""Add a local SQL file as a new DataFactory ExecuteScript transform."""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
import copy
import json
from pathlib import Path
from typing import Any
from uuid import uuid4

import df_export_transform_sql
import df_job_client
import df_update_transform_sql


DEFAULT_RUNS_DIR = Path(__file__).resolve().parents[1] / "runs"


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def timestamped_dir(root: Path, parent_name: str, suffix: str, stamp: str | None = None) -> Path:
    actual_stamp = stamp or datetime.now().strftime("%Y%m%d_%H%M%S")
    return root / f"{df_export_transform_sql.safe_filename(parent_name)}_{suffix}_{actual_stamp}"


def fresh_ports() -> list[dict[str, str]]:
    return [{"group": group, "id": str(uuid4())} for group in ["top", "right", "bottom", "left"]]


def port_id(node: dict[str, Any], group: str) -> str:
    return next(item["id"] for item in node["ports"]["items"] if item["group"] == group)


def utc_code(prefix: str) -> str:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"
    return f"{prefix}_winningAdmin_{now}"


def only_execute_script_node(detail: dict[str, Any]) -> dict[str, Any]:
    nodes = [step for step in detail.get("steps", []) if (step.get("data") or {}).get("type") == "ExecuteScript"]
    if len(nodes) != 1:
        raise ValueError(f"expected exactly one ExecuteScript step, got {len(nodes)}")
    return nodes[0]


def build_execute_script_payload(
    template_job: dict[str, Any],
    parent_job: dict[str, Any],
    *,
    transform_name: str,
    sql_text: str,
) -> dict[str, Any]:
    df_update_transform_sql.validate_sql_text_not_garbled(sql_text, context=f"new transform {transform_name}")
    detail = copy.deepcopy(json.loads(template_job["jsonDetail"]))
    node = only_execute_script_node(detail)
    node["id"] = str(uuid4())
    node["ports"]["items"] = fresh_ports()
    node["data"].update(
        {
            "id": node["id"],
            "name": transform_name,
            "code": utc_code("ExecuteScript"),
            "type": "ExecuteScript",
            "script": sql_text,
        }
    )
    detail["hops"] = []
    detail.setdefault("meta", [])
    return df_job_client.build_job_payload(
        job_name=transform_name,
        job_group_id=parent_job["jobGroupId"],
        job_type="transform",
        parent_id=str(parent_job["id"]),
        json_detail=json.dumps(detail, ensure_ascii=False, separators=(",", ":")),
    )


def edge_between(source: dict[str, Any], source_group: str, target: dict[str, Any], target_group: str) -> dict[str, Any]:
    return {
        "shape": "edge",
        "attrs": {
            "line": {
                "stroke": "#A2B1C3",
                "targetMarker": {"name": "block", "width": 12, "height": 8},
            }
        },
        "id": str(uuid4()),
        "zIndex": 0,
        "source": {"cell": source["id"], "port": port_id(source, source_group)},
        "target": {"cell": target["id"], "port": port_id(target, target_group)},
    }


def build_parent_payload_with_child(parent_job: dict[str, Any], *, child_id: str, child_name: str) -> dict[str, Any]:
    detail = copy.deepcopy(json.loads(parent_job["jsonDetail"]))
    sub_nodes = [step for step in detail["steps"] if (step.get("data") or {}).get("type") == "SubTransform"]
    if not sub_nodes:
        raise ValueError("parent detail has no SubTransform template node")
    existing_names = {str((step.get("data") or {}).get("jobName") or (step.get("data") or {}).get("name")) for step in sub_nodes}
    existing_ids = {str((step.get("data") or {}).get("jobId")) for step in sub_nodes if (step.get("data") or {}).get("jobId")}
    if child_name in existing_names or str(child_id) in existing_ids:
        raise ValueError(f"parent already contains child transform: {child_name} {child_id}")

    start_node = next(step for step in detail["steps"] if (step.get("data") or {}).get("type") == "Start")
    end_node = next(step for step in detail["steps"] if (step.get("data") or {}).get("type") == "End")
    template = copy.deepcopy(sub_nodes[-1])
    max_y = max(step.get("position", {}).get("y", 240) for step in sub_nodes)
    node = copy.deepcopy(template)
    node["id"] = str(uuid4())
    node["label"] = child_name
    node["position"] = {
        "x": template.get("position", {}).get("x", 390),
        "y": max_y + 60,
    }
    node["ports"]["items"] = fresh_ports()
    node["data"].update(
        {
            "id": node["id"],
            "name": child_name,
            "code": utc_code("SubTransform"),
            "jobId": str(child_id),
            "srefId": f"new_{int(datetime.now().timestamp() * 1000)}",
            "jobName": child_name,
            "jobType": "transform",
        }
    )
    detail["steps"].append(node)
    detail["hops"].extend(
        [
            edge_between(start_node, "right", node, "left"),
            edge_between(node, "right", end_node, "left"),
        ]
    )
    payload = dict(parent_job)
    payload["jsonDetail"] = json.dumps(detail, ensure_ascii=False, separators=(",", ":"))
    payload["jobExtra"] = payload.get("jobExtra") or "{}"
    return payload


def transform_name_from_sql(sql_file: Path, transform_name: str | None) -> str:
    return transform_name or sql_file.stem


def find_template_transform(
    session: df_export_transform_sql.AuthSession,
    manifest: dict[str, Any],
    *,
    template_transform_id: str | None,
    template_transform_name: str | None,
) -> dict[str, Any]:
    if template_transform_id:
        return df_export_transform_sql.get_job(session, template_transform_id)
    transforms = manifest.get("transforms") or []
    if template_transform_name:
        for item in transforms:
            if item.get("transformName") == template_transform_name or item.get("actualJobName") == template_transform_name:
                return df_export_transform_sql.get_job(session, str(item["transformId"]))
        raise SystemExit(f"template transform not found in manifest: {template_transform_name}")
    if not transforms:
        raise SystemExit("manifest has no transforms to use as ExecuteScript template")
    return df_export_transform_sql.get_job(session, str(transforms[-1]["transformId"]))


def exact_job_name_exists(session: df_export_transform_sql.AuthSession, transform_name: str) -> list[dict[str, Any]]:
    response = df_export_transform_sql.request_json(
        session,
        "POST",
        "/dataIntegration/api/v1/dfDiJob/list",
        {
            "pageNum": 1,
            "pageSize": 100,
            "queryParams": {
                "F_isDel_eq": 0,
                "F_jobName_like": transform_name,
                "ORDER_createTime_desc": "0",
            },
        },
    )
    return [
        row
        for row in response.get("data") or []
        if row.get("jobName") == transform_name and row.get("jobType") == "transform"
    ]


def create_add_plan(
    session: df_export_transform_sql.AuthSession,
    *,
    source_dir: Path,
    sql_file: Path,
    runs_dir: Path,
    job_id: str | None,
    job_name: str | None,
    transform_name: str | None = None,
    template_transform_id: str | None = None,
    template_transform_name: str | None = None,
    stamp: str | None = None,
) -> dict[str, Any]:
    manifest = df_update_transform_sql.load_source_manifest(source_dir)
    parent = df_update_transform_sql.resolve_parent_from_manifest(session, manifest, job_id=job_id, job_name=job_name)
    child_name = transform_name_from_sql(sql_file, transform_name)
    if exact_job_name_exists(session, child_name):
        raise SystemExit(f"transform job already exists: {child_name}")

    backup_dir = timestamped_dir(runs_dir, parent["jobName"], "sql_add_backup", stamp)
    add_dir = timestamped_dir(runs_dir, parent["jobName"], "sql_add", stamp)
    backup_manifest = df_export_transform_sql.export_transform_sql(session, parent, backup_dir)
    write_json(backup_dir / "df_job_json" / "parent.json", {"success": True, "data": parent})

    template = find_template_transform(
        session,
        backup_manifest,
        template_transform_id=template_transform_id,
        template_transform_name=template_transform_name,
    )
    write_json(backup_dir / "df_job_json" / f"template_{df_export_transform_sql.safe_filename(template['jobName'])}.json", {"success": True, "data": template})
    sql_text = df_update_transform_sql.read_sql_text(sql_file)
    child_payload = build_execute_script_payload(template, parent, transform_name=child_name, sql_text=sql_text)
    child_payload_path = add_dir / "payloads" / f"child_{df_export_transform_sql.safe_filename(child_name)}.json"
    write_json(child_payload_path, child_payload)
    plan = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "sourceDir": str(source_dir),
        "sqlFile": str(sql_file),
        "backupDir": str(backup_dir),
        "addDir": str(add_dir),
        "parent": {
            "id": parent.get("id"),
            "jobName": parent.get("jobName"),
            "jobType": parent.get("jobType"),
            "jobGroupId": parent.get("jobGroupId"),
        },
        "backupManifest": str(Path(backup_manifest["outDir"]) / "manifest.json"),
        "template": {
            "id": template.get("id"),
            "jobName": template.get("jobName"),
        },
        "child": {
            "transformName": child_name,
            "sqlChars": len(sql_text),
            "sqlBytesUtf8": len(sql_text.encode("utf-8")),
            "payload": str(child_payload_path),
        },
        "parentPayload": None,
    }
    write_json(add_dir / "add_plan.json", plan)
    return plan


def execute_add_plan(session: df_export_transform_sql.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    add_dir = Path(plan["addDir"])
    child_payload = read_json(Path(plan["child"]["payload"]))
    child_response = df_export_transform_sql.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJob/save", child_payload)
    write_json(add_dir / "responses" / "save_child.json", child_response)
    if not child_response.get("success") or not isinstance(child_response.get("data"), dict) or not child_response["data"].get("id"):
        raise SystemExit(f"child save failed: {add_dir / 'responses' / 'save_child.json'}")

    child_id = str(child_response["data"]["id"])
    parent = df_export_transform_sql.get_job(session, str(plan["parent"]["id"]))
    parent_payload = build_parent_payload_with_child(parent, child_id=child_id, child_name=plan["child"]["transformName"])
    parent_payload_path = add_dir / "payloads" / "parent_with_new_child.json"
    write_json(parent_payload_path, parent_payload)
    parent_response = df_export_transform_sql.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJob/save", parent_payload)
    write_json(add_dir / "responses" / "save_parent.json", parent_response)
    if not parent_response.get("success"):
        raise SystemExit(f"parent save failed: {add_dir / 'responses' / 'save_parent.json'}")

    plan["child"]["transformId"] = child_id
    plan["parentPayload"] = str(parent_payload_path)
    write_json(add_dir / "add_plan.json", plan)
    result = {
        "child": {
            "transformName": plan["child"]["transformName"],
            "transformId": child_id,
            "success": child_response.get("success"),
        },
        "parent": {
            "parentId": plan["parent"]["id"],
            "success": parent_response.get("success"),
        },
    }
    write_json(add_dir / "save_result.json", result)
    return result


def verify_add_plan(session: df_export_transform_sql.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    add_dir = Path(plan["addDir"])
    child_id = str(plan["child"]["transformId"])
    child = df_export_transform_sql.get_job(session, child_id)
    child_detail = json.loads(child["jsonDetail"])
    scripts = df_export_transform_sql.extract_execute_scripts(child_detail)
    actual_script = scripts[0]["script"] if len(scripts) == 1 else None
    expected_script = df_update_transform_sql.read_sql_text(Path(plan["sqlFile"]))
    df_update_transform_sql.validate_sql_text_not_garbled(
        expected_script,
        context=f"local SQL {plan['child']['transformName']}",
    )
    if actual_script is not None:
        df_update_transform_sql.validate_sql_text_not_garbled(
            actual_script,
            context=f"DF SQL {plan['child']['transformName']}",
        )
    parent = df_export_transform_sql.get_job(session, str(plan["parent"]["id"]))
    parent_detail = json.loads(parent["jsonDetail"])
    parent_matches = [
        step
        for step in parent_detail.get("steps", [])
        if (step.get("data") or {}).get("type") == "SubTransform"
        and str((step.get("data") or {}).get("jobId")) == child_id
        and ((step.get("data") or {}).get("jobName") or (step.get("data") or {}).get("name")) == plan["child"]["transformName"]
    ]
    result = {
        "child": {
            "transformName": plan["child"]["transformName"],
            "transformId": child_id,
            "expectedChars": len(expected_script),
            "actualChars": len(actual_script or ""),
            "scriptMatched": actual_script == expected_script,
        },
        "parent": {
            "parentId": plan["parent"]["id"],
            "referenceCount": len(parent_matches),
            "referenced": len(parent_matches) == 1,
        },
    }
    write_json(add_dir / "verify_result.json", result)
    if not result["child"]["scriptMatched"] or not result["parent"]["referenced"]:
        raise SystemExit(f"verify failed: {add_dir / 'verify_result.json'}")
    return result


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Add one local SQL file as a new DataFactory ExecuteScript transform")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--source-dir", required=True, help="directory containing manifest.json and the SQL file")
    parser.add_argument("--sql-file", required=True, help="SQL file path, relative to source-dir or absolute")
    parser.add_argument("--runs-dir", default=str(DEFAULT_RUNS_DIR))
    parser.add_argument("--job-id", help="override parent job id from manifest")
    parser.add_argument("--job-name", help="override parent job name from manifest")
    parser.add_argument("--transform-name", help="new transform job name; defaults to SQL file stem")
    parser.add_argument("--template-transform-id", help="existing ExecuteScript transform id to copy node settings from")
    parser.add_argument("--template-transform-name", help="existing manifest transform name to copy node settings from")
    parser.add_argument("--stamp", help="timestamp suffix for backup/add directories; normally auto-generated")
    parser.add_argument("--execute", action="store_true", help="actually save the new child and updated parent to DataFactory")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    source_dir = Path(args.source_dir)
    sql_file = Path(args.sql_file)
    if not sql_file.is_absolute():
        sql_file = source_dir / sql_file
    if not sql_file.exists():
        raise SystemExit(f"SQL file not found: {sql_file}")
    session = df_export_transform_sql.build_login_session(args)
    plan = create_add_plan(
        session,
        source_dir=source_dir,
        sql_file=sql_file,
        runs_dir=Path(args.runs_dir),
        job_id=args.job_id,
        job_name=args.job_name,
        transform_name=args.transform_name,
        template_transform_id=args.template_transform_id,
        template_transform_name=args.template_transform_name,
        stamp=args.stamp,
    )
    output = {
        "dryRun": not args.execute,
        "parentJobName": plan["parent"]["jobName"],
        "backupDir": plan["backupDir"],
        "addDir": plan["addDir"],
        "transformName": plan["child"]["transformName"],
        "sqlChars": plan["child"]["sqlChars"],
        "planFile": str(Path(plan["addDir"]) / "add_plan.json"),
    }
    if args.execute:
        save_result = execute_add_plan(session, plan)
        verify_result = verify_add_plan(session, plan)
        output.update(
            {
                "savedChildId": save_result["child"]["transformId"],
                "parentSaved": save_result["parent"]["success"],
                "verifiedScript": verify_result["child"]["scriptMatched"],
                "verifiedParentReference": verify_result["parent"]["referenced"],
                "saveResult": str(Path(plan["addDir"]) / "save_result.json"),
                "verifyResult": str(Path(plan["addDir"]) / "verify_result.json"),
            }
        )
    print(json.dumps(output, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
