#!/usr/bin/env python3
"""Export ExecuteScript SQL from a DataFactory ETL v2 job (job/task model).

Read-only: uses ``job/pageEtlJob``, ``job/getJobDetail`` and
``task/getTaskDetail`` only. It never calls a save endpoint.

The output keeps the layout consumed by the rest of this skill:

    <out-dir>/
      <taskName>.sql
      manifest.json   # parent + transforms[] + apiStyle=etl-v2
"""

from __future__ import annotations

import argparse
from datetime import datetime
import json
from pathlib import Path
from typing import Any

import df_etl_v2_client as v2
import df_job_client
from df_export_transform_sql import normalize_sql_newlines, safe_filename, write_sql_text
from df_sql_encoding_guard import validate_sql_text_not_garbled


DEFAULT_OUT_ROOT = Path(__file__).resolve().parents[1] / "runs"


def select_tasks(tasks: list[dict[str, Any]], wanted: list[str] | None) -> list[dict[str, Any]]:
    if not wanted:
        return tasks
    by_name = {str(task.get("taskName")): task for task in tasks}
    missing = [name for name in wanted if name not in by_name]
    if missing:
        raise SystemExit(f"task name(s) not found under the job: {', '.join(missing)}")
    return [by_name[name] for name in wanted]


def export_job_sql(
    session: v2.V2Session,
    job: dict[str, Any],
    out_dir: Path,
    *,
    task_names: list[str] | None = None,
    allow_garbled: bool = False,
) -> dict[str, Any]:
    tasks = select_tasks(v2.job_tasks(job), task_names)
    out_dir.mkdir(parents=True, exist_ok=True)
    manifest: dict[str, Any] = {
        "apiStyle": "etl-v2",
        "exportedAt": datetime.now().isoformat(timespec="seconds"),
        "baseUrl": session.base_url,
        "orgId": session.org_id,
        "parent": {
            "id": job.get("id"),
            "jobName": job.get("jobName"),
            "jobType": "job",
            "jobGroupId": job.get("topicId"),
            "topicId": job.get("topicId"),
            "etlType": job.get("etlType"),
            "releaseState": job.get("releaseState"),
        },
        "outDir": str(out_dir),
        "transforms": [],
        "skipped": [],
        "encodingWarnings": [],
    }
    used_names: dict[str, int] = {}
    for order, task in enumerate(tasks, start=1):
        task_id = str(task.get("id"))
        task_name = str(task.get("taskName") or task_id)
        entry: dict[str, Any] = {
            "order": order,
            "transformName": task_name,
            "transformId": task_id,
            "taskId": task_id,
            "taskType": task.get("taskType"),
            "tableName": task.get("tableName"),
            "releaseState": task.get("releaseState"),
        }
        try:
            detail = v2.get_task(session, task_id)
        except (v2.EtlV2Error, SystemExit) as exc:
            manifest["skipped"].append({**entry, "reason": f"task detail failed: {exc}"})
            continue
        steps = v2.execute_script_steps(detail)
        if not steps:
            manifest["skipped"].append({**entry, "reason": "no ExecuteScript step in task"})
            continue
        script_text = normalize_sql_newlines(v2.script_text_for_steps(detail))
        try:
            validate_sql_text_not_garbled(script_text, context=f"export task {task_name}")
        except Exception as exc:  # noqa: BLE001 - backup path must still be written
            if not allow_garbled:
                raise
            manifest["encodingWarnings"].append(
                {"transformName": task_name, "taskId": task_id, "warning": str(exc)}
            )
        base_name = safe_filename(task_name)
        count = used_names.get(base_name, 0) + 1
        used_names[base_name] = count
        stem = base_name if count == 1 else f"{base_name}_{count}"
        sql_path = out_dir / f"{stem}.sql"
        write_sql_text(sql_path, script_text)
        entry.update(
            {
                "stepId": steps[0].get("id"),
                "scriptPaths": [v2.step_script_path(detail, step) for step in steps],
                "executeScriptCount": len(steps),
                "file": str(sql_path),
                "bytes": len(script_text.encode("utf-8")),
                "chars": len(script_text),
                "empty": len(script_text) == 0,
            }
        )
        manifest["transforms"].append(entry)
    (out_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    return manifest


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Export DataFactory ETL v2 job task SQL (read-only)"
    )
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--job-id", help="job id; safest when terminal encoding may break Chinese names")
    parser.add_argument("--job-name", help="exact job name, for example 肿瘤专业_60")
    parser.add_argument("--out-dir", help="defaults to runs/<jobName>_sql_export")
    parser.add_argument(
        "--task-name",
        action="append",
        dest="task_names",
        help="limit the export to this task name; repeatable",
    )
    parser.add_argument(
        "--allow-garbled",
        action="store_true",
        help="record garbled SQL as a warning instead of stopping (backup only)",
    )
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    session = v2.build_session(args)
    job = v2.find_job(session, job_id=args.job_id, job_name=args.job_name)
    out_dir = (
        Path(args.out_dir)
        if args.out_dir
        else DEFAULT_OUT_ROOT / f"{safe_filename(str(job.get('jobName')))}_sql_export"
    )
    manifest = export_job_sql(
        session,
        job,
        out_dir,
        task_names=args.task_names,
        allow_garbled=args.allow_garbled,
    )
    print(
        json.dumps(
            {
                "apiStyle": manifest["apiStyle"],
                "baseUrl": manifest["baseUrl"],
                "orgId": manifest["orgId"],
                "jobId": manifest["parent"]["id"],
                "jobName": manifest["parent"]["jobName"],
                "outDir": manifest["outDir"],
                "taskCount": len(manifest["transforms"]),
                "emptyScripts": [row["transformName"] for row in manifest["transforms"] if row["empty"]],
                "skipped": manifest["skipped"],
                "encodingWarnings": manifest["encodingWarnings"],
                "manifest": str(Path(manifest["outDir"]) / "manifest.json"),
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
