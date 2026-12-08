#!/usr/bin/env python3
"""Overwrite DataFactory ETL v2 task SQL from local exported ``<taskName>.sql`` files.

Safety model (same spirit as ``df_update_transform_sql.py``):

1. Always export the *current* task SQL and raw task JSON into
   ``runs/<jobName>_sql_backup_<stamp>/`` before anything else.
2. Default is dry-run: write ``update_plan.json`` and the exact payloads into
   ``runs/<jobName>_sql_update_<stamp>/`` and stop.
3. ``--execute`` calls ``/dataintegration/api/v1/task/saveTaskDf`` per task, then
   re-reads every task and compares ``stepList[i].sqlScript`` with the local file.
4. An empty local ``.sql`` is only written when ``--allow-empty`` is passed.
"""

from __future__ import annotations

import argparse
from datetime import datetime
import json
from pathlib import Path
from typing import Any

import df_etl_v2_client as v2
import df_job_client
from df_export_transform_sql import normalize_sql_newlines, safe_filename
from df_sql_encoding_guard import validate_sql_text_not_garbled


DEFAULT_RUNS_ROOT = Path(__file__).resolve().parents[1] / "runs"
ENCODINGS = ("utf-8-sig", "utf-8", "gb18030")


def read_sql_file(path: Path) -> str:
    for encoding in ENCODINGS:
        try:
            return path.read_text(encoding=encoding)
        except UnicodeDecodeError:
            continue
    raise SystemExit(f"cannot decode SQL file with utf-8/gb18030: {path}")


def resolve_source_file(source_dir: Path, entry: dict[str, Any]) -> Path:
    name = str(entry.get("transformName") or entry.get("taskName") or entry.get("taskId"))
    candidate = source_dir / f"{safe_filename(name)}.sql"
    if candidate.exists():
        return candidate
    recorded = entry.get("file")
    if recorded:
        recorded_path = Path(str(recorded))
        if recorded_path.exists():
            return recorded_path
    raise SystemExit(f"local SQL file not found for task {name}: {candidate}")


def make_stamp(value: str | None) -> str:
    return safe_filename(value) if value else datetime.now().strftime("%Y%m%d_%H%M%S")


def load_manifest(source_dir: Path) -> dict[str, Any]:
    manifest_path = source_dir / "manifest.json"
    if not manifest_path.exists():
        raise SystemExit(f"manifest.json not found in {source_dir}")
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    if manifest.get("apiStyle") != "etl-v2":
        raise SystemExit(
            f"{manifest_path} is not an etl-v2 export; run df_export_etl_v2_sql.py first"
        )
    return manifest


def select_entries(
    manifest: dict[str, Any], names: list[str] | None
) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    entries = manifest.get("transforms") or []
    if not names:
        return list(entries), []
    wanted = set(names)
    selected = [entry for entry in entries if str(entry.get("transformName")) in wanted]
    known = {str(entry.get("transformName")) for entry in entries}
    missing = sorted(wanted - known)
    skipped = [
        {"transformName": name, "reason": "not present in manifest.json"} for name in missing
    ]
    return selected, skipped


def backup_current(
    session: v2.V2Session,
    entries: list[dict[str, Any]],
    backup_dir: Path,
) -> dict[str, Any]:
    backup_dir.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, Any]] = []
    for entry in entries:
        task_id = str(entry.get("taskId") or entry.get("transformId"))
        name = str(entry.get("transformName"))
        detail = v2.get_task(session, task_id)
        current = normalize_sql_newlines(v2.script_text_for_steps(detail))
        (backup_dir / f"{safe_filename(name)}.sql").write_text(current, encoding="utf-8", newline="\n")
        (backup_dir / f"{safe_filename(name)}.task.json").write_text(
            json.dumps(detail, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        rows.append(
            {
                "transformName": name,
                "taskId": task_id,
                "chars": len(current),
                "empty": len(current) == 0,
                "updateTime": detail.get("updateTime"),
            }
        )
    return {
        "backupDir": str(backup_dir),
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "tasks": rows,
    }


def build_plan(
    session: v2.V2Session,
    entries: list[dict[str, Any]],
    source_dir: Path,
    *,
    allow_empty: bool,
) -> tuple[dict[str, Any], list[tuple[dict[str, Any], dict[str, Any], str]]]:
    planned: list[dict[str, Any]] = []
    writable: list[tuple[dict[str, Any], dict[str, Any], str]] = []
    for entry in entries:
        name = str(entry.get("transformName"))
        task_id = str(entry.get("taskId") or entry.get("transformId"))
        local_path = resolve_source_file(source_dir, entry)
        local_text = normalize_sql_newlines(read_sql_file(local_path))
        validate_sql_text_not_garbled(local_text, context=f"local SQL {local_path.name}")
        detail = v2.get_task(session, task_id)
        current_text = normalize_sql_newlines(v2.script_text_for_steps(detail))
        status = "changed" if current_text != local_text else "unchanged"
        row = {
            "transformName": name,
            "taskId": task_id,
            "file": str(local_path),
            "status": status,
            "currentChars": len(current_text),
            "localChars": len(local_text),
            "newEmpty": len(local_text) == 0,
        }
        if row["newEmpty"] and not allow_empty:
            row["status"] = "skipped-empty"
            row["reason"] = "local SQL is empty; pass --allow-empty to overwrite with an empty script"
            planned.append(row)
            continue
        if len(v2.execute_script_steps(detail)) != 1:
            row["status"] = "skipped"
            row["reason"] = "task must have exactly one ExecuteScript step"
            planned.append(row)
            continue
        planned.append(row)
        if status == "changed":
            payload = v2.apply_sql_to_task(detail, local_text)
            validate_sql_text_not_garbled(
                str(payload["stepList"][0].get("sqlScript") or ""),
                context=f"payload SQL {name}",
            )
            writable.append((entry, payload, local_text))
    return {
        "planned": len(planned),
        "changed": sum(1 for row in planned if row["status"] == "changed"),
        "unchanged": sum(1 for row in planned if row["status"] == "unchanged"),
        "skipped": [row for row in planned if row["status"].startswith("skipped")],
        "tasks": planned,
    }, writable


def verify_tasks(
    session: v2.V2Session,
    written: list[tuple[dict[str, Any], dict[str, Any], str]],
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for entry, _payload, local_text in written:
        task_id = str(entry.get("taskId") or entry.get("transformId"))
        detail = v2.get_task(session, task_id)
        remote = normalize_sql_newlines(v2.script_text_for_steps(detail))
        rows.append(
            {
                "transformName": entry.get("transformName"),
                "taskId": task_id,
                "expectedChars": len(local_text),
                "actualChars": len(remote),
                "matched": remote == local_text,
                "updateTime": detail.get("updateTime"),
            }
        )
    mismatched = [row for row in rows if not row["matched"]]
    return {"matched": len(rows) - len(mismatched), "mismatched": mismatched, "tasks": rows}


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Overwrite DataFactory ETL v2 task SQL from a local export directory"
    )
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--source-dir", required=True, help="export directory containing manifest.json")
    parser.add_argument("--runs-dir", help="root for backup/update artifacts; defaults to ./runs")
    parser.add_argument("--job-id", help="override/verify the parent job id from manifest.json")
    parser.add_argument("--job-name", help="override/verify the parent job name from manifest.json")
    parser.add_argument(
        "--task-name",
        "--transform-name",
        action="append",
        dest="task_names",
        help="only update this task; repeatable",
    )
    parser.add_argument("--stamp", help="directory suffix used for backup/update artifacts")
    parser.add_argument(
        "--allow-empty",
        action="store_true",
        help="allow an empty local .sql to overwrite the remote script",
    )
    parser.add_argument("--execute", action="store_true", help="actually call saveTaskDf (real write)")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    source_dir = Path(args.source_dir)
    manifest = load_manifest(source_dir)
    parent = manifest.get("parent") or {}
    if args.job_id and str(args.job_id) != str(parent.get("id")):
        raise SystemExit(
            f"--job-id {args.job_id} does not match manifest parent id {parent.get('id')}"
        )
    if args.job_name and args.job_name != parent.get("jobName"):
        raise SystemExit(
            f"--job-name {args.job_name} does not match manifest parent name {parent.get('jobName')}"
        )

    session = v2.build_session(args)
    job = v2.find_job(session, job_id=parent.get("id"))
    if str(job.get("id")) != str(parent.get("id")):
        raise SystemExit(f"resolved job {job.get('id')} does not match manifest parent {parent.get('id')}")

    entries, skipped_entries = select_entries(manifest, args.task_names)
    if not entries:
        raise SystemExit("no tasks selected from manifest.json")

    stamp = make_stamp(args.stamp)
    runs_root = Path(args.runs_dir) if args.runs_dir else DEFAULT_RUNS_ROOT
    job_slug = safe_filename(str(job.get("jobName") or parent.get("id")))
    backup_dir = runs_root / f"{job_slug}_sql_backup_{stamp}"
    update_dir = runs_root / f"{job_slug}_sql_update_{stamp}"

    backup = backup_current(session, entries, backup_dir)
    plan, writable = build_plan(session, entries, source_dir, allow_empty=args.allow_empty)

    update_dir.mkdir(parents=True, exist_ok=True)
    payload_dir = update_dir / "payloads"
    payload_dir.mkdir(exist_ok=True)
    for entry, payload, _local in writable:
        name = safe_filename(str(entry.get("transformName")))
        (payload_dir / f"{name}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8"
        )

    plan_doc = {
        "apiStyle": "etl-v2",
        "baseUrl": session.base_url,
        "orgId": session.org_id,
        "parent": {
            "id": job.get("id"),
            "jobName": job.get("jobName"),
            "etlType": job.get("etlType"),
            "releaseState": job.get("releaseState"),
        },
        "sourceDir": str(source_dir),
        "backupDir": backup["backupDir"],
        "updateDir": str(update_dir),
        "execute": bool(args.execute),
        "planned": plan["planned"],
        "changed": plan["changed"],
        "unchanged": plan["unchanged"],
        "emptyScripts": [row["transformName"] for row in plan["tasks"] if row["newEmpty"]],
        "skipped": plan["skipped"] + skipped_entries,
        "tasks": plan["tasks"],
        "backup": backup,
    }
    (update_dir / "update_plan.json").write_text(
        json.dumps(plan_doc, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    result: dict[str, Any] = {
        "dryRun": not args.execute,
        "backupDir": backup["backupDir"],
        "updateDir": str(update_dir),
        "planned": plan["planned"],
        "changed": plan["changed"],
        "unchanged": plan["unchanged"],
        "emptyScripts": plan_doc["emptyScripts"],
        "skipped": plan_doc["skipped"],
    }

    if args.execute:
        saved: list[dict[str, Any]] = []
        for entry, payload, _local in writable:
            response = v2.save_task_df(session, payload)
            saved.append(
                {
                    "transformName": entry.get("transformName"),
                    "taskId": entry.get("taskId") or entry.get("transformId"),
                    "response": response,
                }
            )
        (update_dir / "save_result.json").write_text(
            json.dumps({"saved": saved}, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        verify = verify_tasks(session, writable)
        (update_dir / "verify_result.json").write_text(
            json.dumps(verify, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        result.update(
            {
                "saved": len(saved),
                "verified": verify["matched"],
                "mismatched": verify["mismatched"],
                "updatePlan": str(update_dir / "update_plan.json"),
            }
        )
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0 if not verify["mismatched"] else 2

    result["updatePlan"] = str(update_dir / "update_plan.json")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
