#!/usr/bin/env python3
"""Update DataFactory ExecuteScript SQL from local files with mandatory backup."""

from __future__ import annotations

import argparse
from datetime import datetime
import json
from pathlib import Path
from typing import Any

import df_export_transform_sql
import df_job_client
from df_sql_encoding_guard import MOJIBAKE_PATTERNS, ScriptEncodingError, validate_sql_text_not_garbled


DEFAULT_RUNS_DIR = Path(__file__).resolve().parents[1] / "runs"


def timestamped_dir(root: Path, parent_name: str, suffix: str, stamp: str | None = None) -> Path:
    actual_stamp = stamp or datetime.now().strftime("%Y%m%d_%H%M%S")
    return root / f"{df_export_transform_sql.safe_filename(parent_name)}_{suffix}_{actual_stamp}"


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def read_sql_text(path: Path) -> str:
    raw = path.read_bytes()
    try:
        text = raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        text = raw.decode("gb18030")
    return df_export_transform_sql.normalize_sql_newlines(text)


def local_sql_files(source_dir: Path) -> dict[str, Path]:
    return {path.stem: path for path in sorted(source_dir.glob("*.sql"))}


def match_sql_files(manifest: dict[str, Any], sql_files: dict[str, Path]) -> list[dict[str, Any]]:
    matched = []
    missing = []
    for item in manifest.get("transforms", []):
        transform_name = item["transformName"]
        sql_path = sql_files.get(transform_name)
        if not sql_path and item.get("actualJobName"):
            sql_path = sql_files.get(str(item["actualJobName"]))
        if not sql_path:
            missing.append(transform_name)
            continue
        matched.append(
            {
                "transformName": transform_name,
                "transformId": str(item["transformId"]),
                "sqlFile": sql_path,
            }
        )
    if missing:
        raise ValueError(f"sql file not found for transform(s): {', '.join(missing)}")
    return matched


def filter_manifest_transforms(manifest: dict[str, Any], transform_names: list[str] | None) -> dict[str, Any]:
    if not transform_names:
        return manifest
    requested = set(transform_names)
    filtered = [item for item in manifest.get("transforms", []) if item.get("transformName") in requested]
    found = {item.get("transformName") for item in filtered}
    missing = sorted(requested - found)
    if missing:
        raise ValueError(f"transform name not found in manifest: {', '.join(missing)}")
    result = dict(manifest)
    result["transforms"] = filtered
    return result


def build_transform_payload(job: dict[str, Any], new_script: str) -> tuple[dict[str, Any], dict[str, Any]]:
    validate_sql_text_not_garbled(new_script, context=f"transform {job.get('jobName') or job.get('id')}")
    detail = json.loads(job["jsonDetail"])
    execute_steps = []
    for index, step in enumerate(detail.get("steps", [])):
        data = step.get("data") or {}
        if data.get("type") == "ExecuteScript":
            execute_steps.append((index, data))
    if len(execute_steps) != 1:
        raise ValueError(f"expected exactly one ExecuteScript step, got {len(execute_steps)}")
    step_index, data = execute_steps[0]
    old_script = data.get("script") or ""
    data["script"] = new_script
    payload = dict(job)
    payload["jsonDetail"] = json.dumps(detail, ensure_ascii=False, separators=(",", ":"))
    payload["jobExtra"] = payload.get("jobExtra") or "{}"
    summary = {
        "scriptPath": f"jsonDetail.steps[{step_index}].data.script",
        "oldChars": len(old_script),
        "newChars": len(new_script),
        "changed": old_script != new_script,
        "newEmpty": len(new_script) == 0,
    }
    return payload, summary


def load_source_manifest(source_dir: Path) -> dict[str, Any]:
    manifest_path = source_dir / "manifest.json"
    if not manifest_path.exists():
        raise SystemExit(f"manifest not found: {manifest_path}")
    return read_json(manifest_path)


def resolve_parent_from_manifest(
    session: df_export_transform_sql.AuthSession,
    manifest: dict[str, Any],
    *,
    job_id: str | None,
    job_name: str | None,
) -> dict[str, Any]:
    parent = manifest.get("parent") or {}
    target_id = job_id or parent.get("id")
    target_name = job_name or parent.get("jobName")
    return df_export_transform_sql.resolve_parent_job(session, job_id=target_id, job_name=target_name)


def create_update_plan(
    session: df_export_transform_sql.AuthSession,
    *,
    source_dir: Path,
    runs_dir: Path,
    job_id: str | None = None,
    job_name: str | None = None,
    transform_names: list[str] | None = None,
    stamp: str | None = None,
) -> dict[str, Any]:
    manifest = filter_manifest_transforms(load_source_manifest(source_dir), transform_names)
    parent = resolve_parent_from_manifest(session, manifest, job_id=job_id, job_name=job_name)
    backup_dir = timestamped_dir(runs_dir, parent["jobName"], "sql_backup", stamp)
    update_dir = timestamped_dir(runs_dir, parent["jobName"], "sql_update", stamp)
    payload_dir = update_dir / "payloads"
    raw_dir = backup_dir / "df_job_json"

    backup_manifest = df_export_transform_sql.export_transform_sql(
        session,
        parent,
        backup_dir,
        validate_encoding=False,
    )
    matched = match_sql_files(manifest, local_sql_files(source_dir))
    planned = []
    skipped = []
    for item in matched:
        transform_name = item["transformName"]
        transform_id = item["transformId"]
        sql_path = item["sqlFile"]
        job = df_export_transform_sql.get_job(session, transform_id)
        write_json(raw_dir / f"{df_export_transform_sql.safe_filename(transform_name)}.json", {"success": True, "data": job})
        try:
            payload, summary = build_transform_payload(job, read_sql_text(sql_path))
        except ValueError as exc:
            skipped.append({"transformName": transform_name, "transformId": transform_id, "reason": str(exc)})
            continue
        payload_path = payload_dir / f"{df_export_transform_sql.safe_filename(transform_name)}.json"
        write_json(payload_path, payload)
        planned.append(
            {
                "transformName": transform_name,
                "transformId": transform_id,
                "actualJobName": job.get("jobName"),
                "sqlFile": str(sql_path),
                "payload": str(payload_path),
                **summary,
            }
        )

    plan = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "sourceDir": str(source_dir),
        "backupDir": str(backup_dir),
        "updateDir": str(update_dir),
        "parent": {
            "id": parent.get("id"),
            "jobName": parent.get("jobName"),
            "jobType": parent.get("jobType"),
            "jobGroupId": parent.get("jobGroupId"),
        },
        "backupManifest": str(Path(backup_manifest["outDir"]) / "manifest.json"),
        "planned": planned,
        "skipped": skipped,
    }
    write_json(update_dir / "update_plan.json", plan)
    return plan


def execute_update_plan(session: df_export_transform_sql.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    update_dir = Path(plan["updateDir"])
    response_dir = update_dir / "responses"
    saved = []
    failed = []
    for item in plan["planned"]:
        payload = read_json(Path(item["payload"]))
        response = df_export_transform_sql.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJob/save", payload)
        response_path = response_dir / f"{df_export_transform_sql.safe_filename(item['transformName'])}.json"
        write_json(response_path, response)
        row = {
            "transformName": item["transformName"],
            "transformId": item["transformId"],
            "changed": item["changed"],
            "newEmpty": item["newEmpty"],
            "success": response.get("success"),
            "savedId": response.get("data", {}).get("id") if isinstance(response.get("data"), dict) else None,
            "updateTime": response.get("data", {}).get("updateTime") if isinstance(response.get("data"), dict) else None,
            "response": str(response_path),
        }
        if response.get("success"):
            saved.append(row)
        else:
            failed.append(row)
    result = {"saved": saved, "failed": failed}
    write_json(update_dir / "save_result.json", result)
    if failed:
        raise SystemExit(f"save failed: {update_dir / 'save_result.json'}")
    return result


def verify_update_plan(session: df_export_transform_sql.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    update_dir = Path(plan["updateDir"])
    verified = []
    mismatched = []
    for item in plan["planned"]:
        job = df_export_transform_sql.get_job(session, item["transformId"])
        detail = json.loads(job["jsonDetail"])
        actual = ""
        for step in detail.get("steps", []):
            data = step.get("data") or {}
            if data.get("type") == "ExecuteScript":
                actual = data.get("script") or ""
                break
        expected = read_sql_text(Path(item["sqlFile"]))
        validate_sql_text_not_garbled(expected, context=f"local SQL {item['transformName']}")
        validate_sql_text_not_garbled(actual, context=f"DF SQL {item['transformName']}")
        row = {
            "transformName": item["transformName"],
            "transformId": item["transformId"],
            "expectedChars": len(expected),
            "actualChars": len(actual),
            "matched": actual == expected,
        }
        if row["matched"]:
            verified.append(row)
        else:
            mismatched.append(row)
    result = {"verified": verified, "mismatched": mismatched}
    write_json(update_dir / "verify_result.json", result)
    if mismatched:
        raise SystemExit(f"verify mismatched: {update_dir / 'verify_result.json'}")
    return result


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Update DataFactory ExecuteScript SQL from local exported .sql files")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--source-dir", required=True, help="directory containing manifest.json and <transform>.sql files")
    parser.add_argument("--runs-dir", default=str(DEFAULT_RUNS_DIR))
    parser.add_argument("--job-id", help="override parent job id from manifest")
    parser.add_argument("--job-name", help="override parent job name from manifest")
    parser.add_argument(
        "--transform-name",
        action="append",
        dest="transform_names",
        help="only update the named transform; repeat to update multiple selected transforms",
    )
    parser.add_argument("--stamp", help="timestamp suffix for backup/update directories; normally auto-generated")
    parser.add_argument("--execute", action="store_true", help="actually save changes to DataFactory after backup and plan")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    session = df_export_transform_sql.build_login_session(args)
    plan = create_update_plan(
        session,
        source_dir=Path(args.source_dir),
        runs_dir=Path(args.runs_dir),
        job_id=args.job_id,
        job_name=args.job_name,
        transform_names=args.transform_names,
        stamp=args.stamp,
    )
    output = {
        "dryRun": not args.execute,
        "parentJobName": plan["parent"]["jobName"],
        "sourceDir": plan["sourceDir"],
        "backupDir": plan["backupDir"],
        "updateDir": plan["updateDir"],
        "planned": len(plan["planned"]),
        "changed": sum(1 for row in plan["planned"] if row["changed"]),
        "unchanged": sum(1 for row in plan["planned"] if not row["changed"]),
        "emptyScripts": [row["transformName"] for row in plan["planned"] if row["newEmpty"]],
        "skipped": plan["skipped"],
        "planFile": str(Path(plan["updateDir"]) / "update_plan.json"),
    }
    if args.execute:
        save_result = execute_update_plan(session, plan)
        verify_result = verify_update_plan(session, plan)
        output.update(
            {
                "saved": len(save_result["saved"]),
                "verified": len(verify_result["verified"]),
                "saveResult": str(Path(plan["updateDir"]) / "save_result.json"),
                "verifyResult": str(Path(plan["updateDir"]) / "verify_result.json"),
            }
        )
    print(json.dumps(output, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
