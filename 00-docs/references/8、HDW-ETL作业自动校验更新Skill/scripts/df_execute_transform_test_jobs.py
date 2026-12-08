#!/usr/bin/env python3
"""Execute DataFactory transform jobs through the designer testJob API."""

from __future__ import annotations

import argparse
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import time
from typing import Any

import df_export_transform_sql
import df_job_client


DEFAULT_RUNS_DIR = Path(__file__).resolve().parents[1] / "runs"


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def timestamped_dir(prefix: str) -> Path:
    return DEFAULT_RUNS_DIR / f"{prefix}_{datetime.now():%Y%m%d_%H%M%S}"


def load_transform_items(manifest_path: Path, names: list[str] | None) -> list[dict[str, str]]:
    manifest = read_json(manifest_path)
    rows = manifest.get("transforms") or []
    if names:
        requested = set(names)
        rows = [row for row in rows if row.get("transformName") in requested or row.get("actualJobName") in requested]
        found = {row.get("transformName") for row in rows} | {row.get("actualJobName") for row in rows}
        missing = sorted(requested - found)
        if missing:
            raise SystemExit(f"transform not found in manifest: {', '.join(missing)}")
    return [
        {
            "transformName": str(row["transformName"]),
            "transformId": str(row["transformId"]),
            "actualJobName": str(row.get("actualJobName") or row["transformName"]),
        }
        for row in rows
    ]


def step_state(result_data: dict[str, Any], job_id: str) -> str:
    step_map = result_data.get("stepMap") or {}
    direct = step_map.get(str(job_id)) or step_map.get(int(job_id)) if job_id.isdigit() else None
    if isinstance(direct, dict):
        return str(direct.get("state") or direct.get("status") or "")
    for value in step_map.values():
        if isinstance(value, dict) and str(value.get("id") or value.get("jobId") or "") == str(job_id):
            return str(value.get("state") or value.get("status") or "")
    if len(step_map) == 1:
        value = next(iter(step_map.values()))
        if isinstance(value, dict):
            return str(value.get("state") or value.get("status") or "")
    return ""


def execute_one(
    session: df_export_transform_sql.AuthSession,
    *,
    transform_id: str,
    transform_name: str,
    poll_interval: int,
    timeout_seconds: int,
) -> dict[str, Any]:
    child = df_export_transform_sql.get_job(session, transform_id)
    if child.get("jobType") != "transform":
        raise RuntimeError(f"{transform_name} is not a transform: {child.get('jobType')}")
    payload = {
        "id": str(child["id"]),
        "jobType": "transform",
        "jsonDetail": child["jsonDetail"],
    }
    response = df_export_transform_sql.request_json(
        session,
        "POST",
        "/dataIntegration/api/v1/jobExecution/testJob",
        payload,
    )
    data = response.get("data") if isinstance(response, dict) else None
    test_id = None
    if isinstance(data, dict):
        test_id = data.get("testId") or data.get("id")
    elif data is not None:
        test_id = data
    test_id = response.get("testId") if isinstance(response, dict) and not test_id else test_id
    if not test_id:
        return {
            "transformName": transform_name,
            "transformId": transform_id,
            "submitSuccess": False,
            "submitResponse": response,
            "status": "SUBMIT_FAILED",
            "stepState": "",
            "error": "testId not found in submit response",
        }

    started = time.time()
    last_response: Any = None
    while True:
        last_response = df_export_transform_sql.request_json(
            session,
            "GET",
            f"/dataIntegration/api/v1/jobExecution/testJobResult/{test_id}",
        )
        result_data = last_response.get("data") if isinstance(last_response, dict) else {}
        if not isinstance(result_data, dict):
            result_data = {}
        status = str(result_data.get("status") or "")
        state = step_state(result_data, transform_id)
        if status and status != "RUNNING":
            return {
                "transformName": transform_name,
                "transformId": transform_id,
                "testId": str(test_id),
                "submitSuccess": True,
                "status": status,
                "stepState": state,
                "finishedIds": result_data.get("finishedIds") or [],
                "failedIds": result_data.get("failedIds") or [],
                "pollSeconds": round(time.time() - started, 1),
                "result": result_data,
            }
        if time.time() - started > timeout_seconds:
            return {
                "transformName": transform_name,
                "transformId": transform_id,
                "testId": str(test_id),
                "submitSuccess": True,
                "status": status or "TIMEOUT",
                "stepState": state,
                "pollSeconds": round(time.time() - started, 1),
                "lastResponse": last_response,
                "error": f"timeout after {timeout_seconds}s",
            }
        time.sleep(poll_interval)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Execute DataFactory transforms through designer testJob API")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--manifest", required=True)
    parser.add_argument("--transform-name", action="append", dest="transform_names")
    parser.add_argument("--out-dir")
    parser.add_argument("--poll-interval", type=int, default=5)
    parser.add_argument("--timeout-seconds", type=int, default=1800)
    parser.add_argument("--stop-on-failure", action="store_true")
    parser.add_argument("--parallel", action="store_true", help="submit and poll all selected transforms concurrently")
    parser.add_argument("--max-workers", type=int, default=0, help="parallel workers; default is selected transform count")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    session = df_export_transform_sql.build_login_session(args)
    manifest_path = Path(args.manifest)
    items = load_transform_items(manifest_path, args.transform_names)
    out_dir = Path(args.out_dir) if args.out_dir else timestamped_dir("df_transform_test_jobs")
    out_dir.mkdir(parents=True, exist_ok=True)

    rows = []
    if args.parallel:
        max_workers = args.max_workers or len(items)
        with ThreadPoolExecutor(max_workers=max_workers) as executor:
            future_map = {
                executor.submit(
                    execute_one,
                    session,
                    transform_id=item["transformId"],
                    transform_name=item["transformName"],
                    poll_interval=args.poll_interval,
                    timeout_seconds=args.timeout_seconds,
                ): (index, item)
                for index, item in enumerate(items, start=1)
            }
            for future in as_completed(future_map):
                index, item = future_map[future]
                try:
                    row = future.result()
                except Exception as exc:
                    row = {
                        "transformName": item["transformName"],
                        "transformId": item["transformId"],
                        "status": "EXCEPTION",
                        "stepState": "",
                        "error": f"{type(exc).__name__}: {exc}",
                    }
                rows.append(row)
                write_json(out_dir / f"{index:02d}_{item['transformName']}.json", row)
    else:
        for index, item in enumerate(items, start=1):
            try:
                row = execute_one(
                    session,
                    transform_id=item["transformId"],
                    transform_name=item["transformName"],
                    poll_interval=args.poll_interval,
                    timeout_seconds=args.timeout_seconds,
                )
            except Exception as exc:
                row = {
                    "transformName": item["transformName"],
                    "transformId": item["transformId"],
                    "status": "EXCEPTION",
                    "stepState": "",
                    "error": f"{type(exc).__name__}: {exc}",
                }
            rows.append(row)
            write_json(out_dir / f"{index:02d}_{item['transformName']}.json", row)
            if args.stop_on_failure and not (row.get("status") == "FINISHED" and row.get("stepState") == "SUCCESS"):
                break

    order = {item["transformName"]: index for index, item in enumerate(items, start=1)}
    rows.sort(key=lambda row: order.get(str(row.get("transformName")), 9999))

    summary = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "manifest": str(manifest_path),
        "outDir": str(out_dir),
        "total": len(rows),
        "success": [
            row["transformName"]
            for row in rows
            if row.get("status") == "FINISHED" and row.get("stepState") == "SUCCESS"
        ],
        "failed": [
            {
                "transformName": row.get("transformName"),
                "transformId": row.get("transformId"),
                "testId": row.get("testId"),
                "status": row.get("status"),
                "stepState": row.get("stepState"),
                "error": row.get("error"),
            }
            for row in rows
            if not (row.get("status") == "FINISHED" and row.get("stepState") == "SUCCESS")
        ],
        "rows": rows,
    }
    write_json(out_dir / "summary.json", summary)
    print(json.dumps({k: summary[k] for k in ["outDir", "total", "success", "failed"]}, ensure_ascii=False, indent=2))
    return 1 if summary["failed"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
