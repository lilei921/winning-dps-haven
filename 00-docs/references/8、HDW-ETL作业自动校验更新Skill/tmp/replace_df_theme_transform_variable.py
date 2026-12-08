#!/usr/bin/env python3
"""Replace one literal variable token in visible DF theme transform scripts.

The script backs up current visible transform SQL, then updates only
ExecuteScript.data.script values containing the old token.
"""

from __future__ import annotations

import argparse
from datetime import datetime
import json
from pathlib import Path
import sys
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
SCRIPTS_DIR = ROOT / "scripts"
sys.path.insert(0, str(SCRIPTS_DIR))

import df_export_theme_visible_transform_sql as theme_export  # noqa: E402
import df_export_transform_sql as df_export  # noqa: E402
import df_job_client  # noqa: E402
from df_sql_encoding_guard import validate_sql_text_not_garbled  # noqa: E402


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def write_text(path: Path, value: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value, encoding="utf-8")


def execute_scripts(detail: dict[str, Any]) -> list[dict[str, Any]]:
    scripts: list[dict[str, Any]] = []
    for index, step in enumerate(detail.get("steps", [])):
        data = step.get("data") or {}
        if data.get("type") != "ExecuteScript":
            continue
        scripts.append(
            {
                "stepIndex": index,
                "stepName": data.get("name") or step.get("label"),
                "scriptPath": f"jsonDetail.steps[{index}].data.script",
                "script": data.get("script") or "",
                "data": data,
            }
        )
    return scripts


def script_text_for_audit(scripts: list[dict[str, Any]]) -> str:
    clean = [
        {
            "stepIndex": item["stepIndex"],
            "stepName": item.get("stepName"),
            "scriptPath": item["scriptPath"],
            "script": item["script"],
        }
        for item in scripts
    ]
    return df_export.script_text_for_file(clean)


def build_payload(job: dict[str, Any], old_token: str, new_token: str) -> tuple[dict[str, Any] | None, dict[str, Any]]:
    detail = json.loads(job["jsonDetail"])
    scripts = execute_scripts(detail)
    old_text = script_text_for_audit(scripts)
    old_count = old_text.count(old_token)
    summary = {
        "executeScriptCount": len(scripts),
        "oldTokenCount": old_count,
        "oldChars": len(old_text),
        "newChars": len(old_text),
        "scriptPaths": [item["scriptPath"] for item in scripts],
    }
    if old_count == 0:
        return None, summary

    for item in scripts:
        item["data"]["script"] = str(item["script"]).replace(old_token, new_token)

    new_scripts = execute_scripts(detail)
    new_text = script_text_for_audit(new_scripts)
    validate_sql_text_not_garbled(new_text, context=f"updated transform {job.get('jobName') or job.get('id')}")
    if old_token in new_text:
        raise RuntimeError(f"old token still present after replacement in transform {job.get('jobName') or job.get('id')}")

    payload = dict(job)
    payload["jsonDetail"] = json.dumps(detail, ensure_ascii=False, separators=(",", ":"))
    payload["jobExtra"] = payload.get("jobExtra") or "{}"
    summary.update(
        {
            "newTokenCount": new_text.count(new_token),
            "newChars": len(new_text),
        }
    )
    return payload, summary


def relative_output_path(base: Path, path_text: str) -> Path:
    path = Path(path_text)
    try:
        return path.relative_to(base)
    except ValueError:
        return Path(df_export.safe_filename(path.name))


def create_plan(
    session: df_export.AuthSession,
    *,
    theme_name: str,
    out_dir: Path,
    old_token: str,
    new_token: str,
) -> dict[str, Any]:
    export_dir = out_dir / "backup_visible_transform_sql"
    manifest = theme_export.export_visible_theme_sql(session, theme_name=theme_name, out_dir=export_dir)

    plan: dict[str, Any] = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "themeName": theme_name,
        "oldToken": old_token,
        "newToken": new_token,
        "outDir": str(out_dir),
        "exportDir": str(export_dir),
        "exportManifest": str(export_dir / "manifest.json"),
        "parentJobCount": manifest["parentJobCount"],
        "transformCount": manifest["transformCount"],
        "changed": [],
        "unchanged": [],
        "skipped": manifest.get("skippedVisibleTransforms", []),
        "skippedVisibleChildJobCount": len(manifest.get("skippedVisibleChildJobs", [])),
    }

    for row in manifest.get("transforms", []):
        transform_id = str(row["transformId"])
        transform_name = str(row.get("transformName") or transform_id)
        job = df_export.get_job(session, transform_id)
        raw_path = out_dir / "backup_df_job_json" / f"{df_export.safe_filename(transform_name)}_{transform_id}.json"
        write_json(raw_path, {"success": True, "data": job})

        payload, summary = build_payload(job, old_token, new_token)
        item = {
            "parentId": row.get("parentId"),
            "parentJobName": row.get("parentJobName"),
            "jobGroupName": row.get("jobGroupName"),
            "transformId": transform_id,
            "transformName": transform_name,
            "actualJobName": job.get("jobName"),
            "sourceFile": row.get("file"),
            "rawJobBackup": str(raw_path),
            **summary,
        }
        if payload is None:
            plan["unchanged"].append(item)
            continue

        rel = relative_output_path(export_dir, str(row.get("file") or f"{transform_name}.sql"))
        old_scripts = execute_scripts(json.loads(job["jsonDetail"]))
        old_text = script_text_for_audit(old_scripts)
        new_detail = json.loads(payload["jsonDetail"])
        new_text = script_text_for_audit(execute_scripts(new_detail))
        old_sql_path = out_dir / "changed_backup_sql" / rel
        new_sql_path = out_dir / "changed_updated_sql" / rel
        payload_path = out_dir / "payloads" / f"{df_export.safe_filename(transform_name)}_{transform_id}.json"
        write_text(old_sql_path, old_text)
        write_text(new_sql_path, new_text)
        write_json(payload_path, payload)
        item.update(
            {
                "oldSqlBackup": str(old_sql_path),
                "newSqlFile": str(new_sql_path),
                "payload": str(payload_path),
            }
        )
        plan["changed"].append(item)

    write_json(out_dir / "replace_plan.json", plan)
    return plan


def execute_plan(session: df_export.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    out_dir = Path(plan["outDir"])
    saved = []
    failed = []
    for item in plan["changed"]:
        payload = json.loads(Path(item["payload"]).read_text(encoding="utf-8"))
        response = df_export.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJob/save", payload)
        response_path = out_dir / "responses" / f"{df_export.safe_filename(item['transformName'])}_{item['transformId']}.json"
        write_json(response_path, response)
        result_row = {
            "transformId": item["transformId"],
            "transformName": item["transformName"],
            "oldTokenCount": item["oldTokenCount"],
            "success": response.get("success"),
            "response": str(response_path),
        }
        if response.get("success"):
            saved.append(result_row)
        else:
            failed.append(result_row)
    result = {"saved": saved, "failed": failed}
    write_json(out_dir / "save_result.json", result)
    if failed:
        raise SystemExit(f"save failed: {out_dir / 'save_result.json'}")
    return result


def verify_plan(session: df_export.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    out_dir = Path(plan["outDir"])
    verified = []
    mismatched = []
    for item in plan["changed"]:
        expected_payload = json.loads(Path(item["payload"]).read_text(encoding="utf-8"))
        expected_scripts = [
            script["script"]
            for script in execute_scripts(json.loads(expected_payload["jsonDetail"]))
        ]
        job = df_export.get_job(session, item["transformId"])
        actual_scripts = [
            script["script"]
            for script in execute_scripts(json.loads(job["jsonDetail"]))
        ]
        actual_text = script_text_for_audit(execute_scripts(json.loads(job["jsonDetail"])))
        validate_sql_text_not_garbled(actual_text, context=f"verified transform {item['transformName']}")
        matched = actual_scripts == expected_scripts and plan["oldToken"] not in actual_text
        row = {
            "transformId": item["transformId"],
            "transformName": item["transformName"],
            "matched": matched,
            "oldTokenRemaining": actual_text.count(plan["oldToken"]),
            "newTokenCount": actual_text.count(plan["newToken"]),
        }
        if matched:
            verified.append(row)
        else:
            mismatched.append(row)
    result = {"verified": verified, "mismatched": mismatched}
    write_json(out_dir / "verify_result.json", result)
    if mismatched:
        raise SystemExit(f"verify mismatched: {out_dir / 'verify_result.json'}")
    return result


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Replace a literal variable token in visible DF theme transforms")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--theme-name", required=True)
    parser.add_argument("--old-token", required=True)
    parser.add_argument("--new-token", required=True)
    parser.add_argument("--out-dir", required=True)
    parser.add_argument("--execute", action="store_true")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    session = df_export.build_login_session(args)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    plan = create_plan(
        session,
        theme_name=args.theme_name,
        out_dir=out_dir,
        old_token=args.old_token,
        new_token=args.new_token,
    )
    output = {
        "dryRun": not args.execute,
        "themeName": plan["themeName"],
        "parentJobCount": plan["parentJobCount"],
        "transformCount": plan["transformCount"],
        "changedTransformCount": len(plan["changed"]),
        "unchangedTransformCount": len(plan["unchanged"]),
        "totalReplacements": sum(row["oldTokenCount"] for row in plan["changed"]),
        "skippedVisibleTransformCount": len(plan.get("skipped", [])),
        "skippedVisibleChildJobCount": plan.get("skippedVisibleChildJobCount", 0),
        "outDir": plan["outDir"],
        "planFile": str(Path(plan["outDir"]) / "replace_plan.json"),
    }
    if args.execute:
        save_result = execute_plan(session, plan)
        verify_result = verify_plan(session, plan)
        output.update(
            {
                "saved": len(save_result["saved"]),
                "verified": len(verify_result["verified"]),
                "saveResult": str(Path(plan["outDir"]) / "save_result.json"),
                "verifyResult": str(Path(plan["outDir"]) / "verify_result.json"),
            }
        )
    print(json.dumps(output, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
