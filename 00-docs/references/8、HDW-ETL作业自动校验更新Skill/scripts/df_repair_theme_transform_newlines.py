#!/usr/bin/env python3
"""Safely remove redundant blank lines from matching DF theme transforms."""

from __future__ import annotations

import argparse
from datetime import datetime
import fnmatch
import json
from pathlib import Path
from typing import Any

import df_export_theme_visible_transform_sql as theme_export
import df_export_transform_sql as df_export
import df_job_client
from df_sql_encoding_guard import validate_sql_text_not_garbled


DEFAULT_RUNS_DIR = Path(__file__).resolve().parents[1] / "runs"


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8", newline="\n")


def nonblank_lines(value: str) -> list[str]:
    return [line for line in df_export.normalize_sql_newlines(value).split("\n") if line.strip()]


def matching_parents(parents: list[dict[str, Any]], pattern: str) -> list[dict[str, Any]]:
    return [row for row in parents if fnmatch.fnmatchcase(str(row.get("jobName") or ""), pattern)]


def prepare_transform_payload(
    job: dict[str, Any],
    *,
    mode: str = "remove-blank-lines",
) -> tuple[dict[str, Any] | None, dict[str, Any]]:
    detail = json.loads(job["jsonDetail"])
    execute_steps: list[dict[str, Any]] = []
    total_removed = 0
    total_inserted = 0
    old_chars = 0
    new_chars = 0
    for index, step in enumerate(detail.get("steps", [])):
        data = step.get("data") or {}
        if data.get("type") != "ExecuteScript":
            continue
        original = str(data.get("script") or "")
        if mode == "statement-spacing":
            cleaned, stats = df_export.format_sql_statement_spacing(original)
        else:
            cleaned, stats = df_export.remove_blank_lines_outside_sql_literals(original)
        validate_sql_text_not_garbled(cleaned, context=f"transform {job.get('jobName') or job.get('id')} step {index}")
        if stats["finalLexicalState"] != "normal":
            raise ValueError(
                f"ExecuteScript step {index} ends in lexical state {stats['finalLexicalState']}; refusing automatic repair"
            )
        if int(stats.get("embeddedStatementCount", 0)):
            raise ValueError(
                f"ExecuteScript step {index} contains a semicolon followed by SQL on the same line; refusing automatic split"
            )
        if nonblank_lines(original) != nonblank_lines(cleaned):
            raise ValueError(f"ExecuteScript step {index} nonblank content changed")
        data["script"] = cleaned
        total_removed += int(stats["removedBlankLines"])
        total_inserted += int(stats.get("insertedBlankLines", 0))
        old_chars += len(original)
        new_chars += len(cleaned)
        execute_steps.append({"stepIndex": index, **stats, "oldChars": len(original), "newChars": len(cleaned)})

    if not execute_steps:
        raise ValueError("no ExecuteScript step")
    summary = {
        "executeScriptCount": len(execute_steps),
        "removedBlankLines": total_removed,
        "insertedBlankLines": total_inserted,
        "oldChars": old_chars,
        "newChars": new_chars,
        "changed": any(row["oldChars"] != row["newChars"] for row in execute_steps),
        "steps": execute_steps,
    }
    if not summary["changed"]:
        return None, summary
    payload = dict(job)
    payload["jsonDetail"] = json.dumps(detail, ensure_ascii=False, separators=(",", ":"))
    payload["jobExtra"] = payload.get("jobExtra") or "{}"
    return payload, summary


def create_plan(
    session: df_export.AuthSession,
    *,
    theme_name: str,
    parent_pattern: str,
    mode: str,
    runs_dir: Path,
    stamp: str,
) -> dict[str, Any]:
    run_dir = runs_dir / f"df_theme_newline_repair_{stamp}"
    backup_dir = run_dir / "backup"
    payload_dir = run_dir / "payloads"
    parents = matching_parents(
        theme_export.list_frontend_parent_jobs(session, theme_name=theme_name),
        parent_pattern,
    )
    planned: list[dict[str, Any]] = []
    unchanged: list[dict[str, Any]] = []
    skipped: list[dict[str, Any]] = []
    parent_rows: list[dict[str, Any]] = []
    seen_transform_ids: set[str] = set()

    for parent in parents:
        parent_id = str(parent["id"])
        children = theme_export.list_visible_child_jobs(session, parent_id, job_type="transform")
        parent_rows.append(
            {
                "parentId": parent_id,
                "parentJobName": parent.get("jobName"),
                "jobGroupName": parent.get("jobGroupName"),
                "visibleTransformCount": len(children),
            }
        )
        for child in children:
            transform_id = str(child["id"])
            base_row = {
                "parentId": parent_id,
                "parentJobName": parent.get("jobName"),
                "jobGroupName": parent.get("jobGroupName"),
                "transformId": transform_id,
                "transformName": child.get("jobName"),
            }
            if transform_id in seen_transform_ids:
                skipped.append({**base_row, "reason": "duplicate transform id in matched parent scope"})
                continue
            seen_transform_ids.add(transform_id)
            try:
                job = df_export.get_job(session, transform_id)
                raw_path = backup_dir / "job_json" / f"{transform_id}_{df_export.safe_filename(str(job.get('jobName') or 'transform'))}.json"
                write_json(raw_path, {"success": True, "data": job})
                detail = json.loads(job["jsonDetail"])
                sql_dir = backup_dir / "sql" / df_export.safe_filename(str(parent.get("jobName") or parent_id))
                for index, item in enumerate(df_export.extract_execute_scripts(detail), start=1):
                    suffix = "" if len(df_export.extract_execute_scripts(detail)) == 1 else f"__step_{index}"
                    sql_path = sql_dir / f"{df_export.safe_filename(str(job.get('jobName') or transform_id))}{suffix}.sql"
                    sql_path.parent.mkdir(parents=True, exist_ok=True)
                    sql_path.write_bytes(str(item["script"]).encode("utf-8"))
                payload, summary = prepare_transform_payload(job, mode=mode)
            except Exception as exc:  # noqa: BLE001 - record one unsafe transform without aborting the inventory.
                skipped.append({**base_row, "reason": str(exc)})
                continue
            row = {**base_row, "actualJobName": job.get("jobName"), "backup": str(raw_path), **summary}
            if payload is None:
                unchanged.append(row)
                continue
            payload_path = payload_dir / f"{transform_id}_{df_export.safe_filename(str(job.get('jobName') or 'transform'))}.json"
            write_json(payload_path, payload)
            planned.append({**row, "payload": str(payload_path)})

    plan = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "themeName": theme_name,
        "parentPattern": parent_pattern,
        "mode": mode,
        "runDir": str(run_dir),
        "matchedParentCount": len(parents),
        "matchedTransformCount": len(seen_transform_ids),
        "parents": parent_rows,
        "planned": planned,
        "unchanged": unchanged,
        "skipped": skipped,
    }
    write_json(run_dir / "repair_plan.json", plan)
    return plan


def execute_plan(session: df_export.AuthSession, plan: dict[str, Any]) -> dict[str, Any]:
    run_dir = Path(plan["runDir"])
    saved: list[dict[str, Any]] = []
    failed: list[dict[str, Any]] = []
    for item in plan["planned"]:
        payload = json.loads(Path(item["payload"]).read_text(encoding="utf-8-sig"))
        response = df_export.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJob/save", payload)
        response_path = run_dir / "responses" / f"{item['transformId']}.json"
        write_json(response_path, response)
        row = {
            "parentJobName": item["parentJobName"],
            "transformId": item["transformId"],
            "transformName": item["transformName"],
            "removedBlankLines": item["removedBlankLines"],
            "insertedBlankLines": item["insertedBlankLines"],
            "success": bool(response.get("success")),
            "response": str(response_path),
        }
        (saved if row["success"] else failed).append(row)

    verified: list[dict[str, Any]] = []
    mismatched: list[dict[str, Any]] = []
    for item in plan["planned"]:
        if not any(row["transformId"] == item["transformId"] for row in saved):
            continue
        expected_payload = json.loads(Path(item["payload"]).read_text(encoding="utf-8-sig"))
        expected_detail = json.loads(expected_payload["jsonDetail"])
        expected_scripts = [row["script"] for row in df_export.extract_execute_scripts(expected_detail)]
        actual_job = df_export.get_job(session, item["transformId"])
        actual_detail = json.loads(actual_job["jsonDetail"])
        actual_scripts = [row["script"] for row in df_export.extract_execute_scripts(actual_detail)]
        matched = actual_scripts == expected_scripts
        row = {
            "parentJobName": item["parentJobName"],
            "transformId": item["transformId"],
            "transformName": item["transformName"],
            "matched": matched,
        }
        (verified if matched else mismatched).append(row)

    result = {"saved": saved, "failed": failed, "verified": verified, "mismatched": mismatched}
    write_json(run_dir / "repair_result.json", result)
    if failed or mismatched:
        raise SystemExit(f"repair completed with failures: {run_dir / 'repair_result.json'}")
    return result


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Repair redundant blank lines in DF transforms under a theme")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--theme", default="专科质控")
    parser.add_argument("--parent-pattern", default="*_60*")
    parser.add_argument(
        "--mode",
        choices=("remove-blank-lines", "statement-spacing"),
        default="remove-blank-lines",
    )
    parser.add_argument("--runs-dir", default=str(DEFAULT_RUNS_DIR))
    parser.add_argument("--stamp")
    parser.add_argument("--execute", action="store_true")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    stamp = args.stamp or datetime.now().strftime("%Y%m%d_%H%M%S")
    session = df_export.build_login_session(args)
    plan = create_plan(
        session,
        theme_name=args.theme,
        parent_pattern=args.parent_pattern,
        mode=args.mode,
        runs_dir=Path(args.runs_dir),
        stamp=stamp,
    )
    output: dict[str, Any] = {
        "dryRun": not args.execute,
        "themeName": plan["themeName"],
        "parentPattern": plan["parentPattern"],
        "mode": plan["mode"],
        "runDir": plan["runDir"],
        "matchedParents": plan["matchedParentCount"],
        "matchedTransforms": plan["matchedTransformCount"],
        "planned": len(plan["planned"]),
        "unchanged": len(plan["unchanged"]),
        "skipped": len(plan["skipped"]),
        "removedBlankLines": sum(int(row["removedBlankLines"]) for row in plan["planned"]),
        "insertedBlankLines": sum(int(row["insertedBlankLines"]) for row in plan["planned"]),
    }
    if args.execute:
        result = execute_plan(session, plan)
        output.update(
            {
                "saved": len(result["saved"]),
                "failed": len(result["failed"]),
                "verified": len(result["verified"]),
                "mismatched": len(result["mismatched"]),
            }
        )
    print(json.dumps(output, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
