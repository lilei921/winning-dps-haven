#!/usr/bin/env python3
"""Orchestrate HDW-ETL SQL debug, repair validation, and optional DF update.

The tool is intentionally conservative:

- DataFactory export is read-only.
- SQL update is dry-run unless --execute-update is passed.
- Designer debug execution is disabled unless --execute-df-debug is passed.
- Runtime database errors are recorded as incomplete unless --require-runtime-check
  is passed.
"""

from __future__ import annotations

import argparse
from datetime import datetime
import json
import shutil
import time
from pathlib import Path
from typing import Any

import check_sql_runtime_rollback
import df_export_transform_sql
import df_job_client
import df_update_transform_sql
from df_sql_encoding_guard import validate_sql_text_not_garbled
import validate_hdw_sql_against_kb


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_RUNS_DIR = ROOT / "runs"
DEFAULT_DB_CONFIG_PATH = ROOT / "config" / "postgresql_connections.json"


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def now_stamp() -> str:
    return datetime.now().strftime("%Y%m%d_%H%M%S")


def manifest_path(sql_dir: Path) -> Path:
    return sql_dir / "manifest.json"


def manifest_sql_path(source_dir: Path, item: dict[str, Any]) -> Path:
    recorded = Path(str(item.get("file") or ""))
    candidates = []
    if recorded.is_absolute():
        candidates.append(recorded)
    elif recorded != Path("."):
        candidates.append(source_dir / recorded)
        candidates.append(source_dir / recorded.name)
    candidates.append(source_dir / f"{df_export_transform_sql.safe_filename(str(item['transformName']))}.sql")
    if item.get("actualJobName"):
        candidates.append(source_dir / f"{df_export_transform_sql.safe_filename(str(item['actualJobName']))}.sql")
    for candidate in candidates:
        if candidate.exists():
            return candidate
    raise FileNotFoundError(f"SQL file not found for transform {item.get('transformName')}: {source_dir}")


def materialize_selected_sql_dir(
    source_dir: Path,
    target_dir: Path,
    transform_names: list[str] | None,
) -> dict[str, Any]:
    """Copy a full or selected exported SQL set into a timestamped work dir."""
    source_manifest = read_json(manifest_path(source_dir))
    selected_manifest = df_update_transform_sql.filter_manifest_transforms(source_manifest, transform_names)
    target_dir.mkdir(parents=True, exist_ok=True)
    materialized = dict(selected_manifest)
    materialized["outDir"] = str(target_dir)
    materialized["sourceOutDir"] = str(source_dir)
    materialized["transforms"] = []

    for item in selected_manifest.get("transforms", []):
        source_sql = manifest_sql_path(source_dir, item)
        dest_sql = target_dir / source_sql.name
        shutil.copy2(source_sql, dest_sql)
        new_item = dict(item)
        new_item["file"] = str(dest_sql)
        materialized["transforms"].append(new_item)

    write_json(target_dir / "manifest.json", materialized)
    return materialized


def copy_sql_workspace(source_dir: Path, target_dir: Path) -> None:
    target_dir.mkdir(parents=True, exist_ok=True)
    for path in sorted(source_dir.glob("*.sql")):
        shutil.copy2(path, target_dir / path.name)
    if manifest_path(source_dir).exists():
        manifest = read_json(manifest_path(source_dir))
        copied = dict(manifest)
        copied["outDir"] = str(target_dir)
        copied["sourceOutDir"] = str(source_dir)
        copied["transforms"] = []
        for item in manifest.get("transforms", []):
            new_item = dict(item)
            new_item["file"] = str(target_dir / Path(str(item.get("file") or "")).name)
            copied["transforms"].append(new_item)
        write_json(target_dir / "manifest.json", copied)


def run_encoding_check(sql_dir: Path, out_dir: Path) -> dict[str, Any]:
    results = []
    for path in sorted(sql_dir.glob("*.sql")):
        sql_text = df_update_transform_sql.read_sql_text(path)
        try:
            validate_sql_text_not_garbled(sql_text, context=str(path))
            results.append({"file": str(path), "status": "ok", "error": None})
        except Exception as exc:  # noqa: BLE001 - report every file-level encoding issue.
            results.append({"file": str(path), "status": "error", "error": str(exc)})
    report = {
        "sqlDir": str(sql_dir),
        "checkedFiles": len(results),
        "errorCount": sum(1 for row in results if row["status"] != "ok"),
        "results": results,
    }
    write_json(out_dir / "encoding_check.json", report)
    return report


def run_static_kb_validation(sql_dir: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    hdw_rows = validate_hdw_sql_against_kb.load_jsonl(validate_hdw_sql_against_kb.HDW_FIELDS)
    indicator_rows = validate_hdw_sql_against_kb.load_jsonl(validate_hdw_sql_against_kb.INDICATOR_RECORDS)
    hdw_by_table = validate_hdw_sql_against_kb.metadata_by_table(hdw_rows)
    indicators = validate_hdw_sql_against_kb.indicator_by_code(indicator_rows)
    table_schema_index = validate_hdw_sql_against_kb.load_table_schema_index(
        validate_hdw_sql_against_kb.ODS_TABLE_SCHEMA_INDEX
    )
    results = [
        validate_hdw_sql_against_kb.validate_file(path, hdw_by_table, indicators, table_schema_index)
        for path in sorted(sql_dir.glob("*.sql"))
    ]
    report = {"sql_dir": str(sql_dir), "validated_files": len(results), "results": results}
    write_json(out_dir / "validation_report.json", report)
    (out_dir / "validation_report.md").write_text(
        validate_hdw_sql_against_kb.markdown_report(results),
        encoding="utf-8",
    )
    return report


def runtime_namespace(args: argparse.Namespace, sql_dir: Path, out_dir: Path) -> argparse.Namespace:
    return argparse.Namespace(
        sql_dir=str(sql_dir),
        sql_file=None,
        out_dir=str(out_dir),
        timestamp=args.timestamp,
        db_config=args.db_config,
        db_connection=args.db_connection,
        host=args.host,
        port=args.port,
        database=args.database,
        user=args.user,
        password=args.password,
        password_env=args.db_password_env,
        connect_timeout=args.connect_timeout,
        statement_timeout_seconds=args.statement_timeout_seconds,
    )


def run_runtime_rollback_check(
    args: argparse.Namespace,
    sql_dir: Path,
    out_dir: Path,
) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    ns = check_sql_runtime_rollback.apply_database_config(runtime_namespace(args, sql_dir, out_dir))
    report = check_sql_runtime_rollback.check_files(ns)
    write_json(out_dir / "runtime_rollback_check_report.json", report)
    return report


def validation_gate(
    encoding_report: dict[str, Any],
    static_report: dict[str, Any] | None,
    runtime_report: dict[str, Any] | None,
) -> dict[str, Any]:
    static_risks = []
    if static_report:
        for result in static_report.get("results", []):
            if result.get("forbidden_patterns"):
                static_risks.append(
                    {
                        "file": result.get("file"),
                        "target_table": result.get("target_table"),
                        "risks": result.get("forbidden_patterns"),
                    }
                )
    return {
        "encodingPassed": encoding_report.get("errorCount", 0) == 0,
        "staticRiskCount": len(static_risks),
        "staticRisks": static_risks,
        "runtimeChecked": runtime_report is not None,
        "runtimePassed": runtime_report is not None and runtime_report.get("error_count", 0) == 0,
        "runtimeErrorCount": runtime_report.get("error_count") if runtime_report else None,
    }


def markdown_summary(report: dict[str, Any]) -> str:
    lines = [
        "# HDW-ETL 调试修复流水线报告",
        "",
        "## 基本信息",
        "",
        f"- 专业: {report.get('profession') or '未指定'}",
        f"- 指标编码: {', '.join(report.get('indicatorCodes') or []) or '未指定'}",
        f"- 父作业: {report.get('parentJob') or '未指定'}",
        f"- 子转换: {', '.join(report.get('transformNames') or []) or '全部'}",
        f"- 工作目录: {report['workDir']}",
        "",
        "## 流水线结果",
        "",
    ]
    for step in report.get("steps", []):
        status = step.get("status")
        lines.append(f"- {step['name']}: {status}")
        if step.get("artifact"):
            lines.append(f"  - artifact: {step['artifact']}")
        if step.get("message"):
            lines.append(f"  - message: {step['message']}")
    gate = report.get("gate") or {}
    lines.extend(
        [
            "",
            "## 门禁结论",
            "",
            f"- 乱码校验通过: {gate.get('encodingPassed')}",
            f"- 静态风险数量: {gate.get('staticRiskCount')}",
            f"- 运行回滚校验已执行: {gate.get('runtimeChecked')}",
            f"- 运行回滚校验通过: {gate.get('runtimePassed')}",
            "",
            "## 后续动作",
            "",
        ]
    )
    if report.get("repairSqlDir"):
        lines.append(f"- 在修复 SQL 目录继续调整脚本: {report['repairSqlDir']}")
    else:
        lines.append("- 传入 --repair-dir 后可对修复脚本执行同一套门禁校验和 DF dry-run 回写。")
    if report.get("updatePlan"):
        lines.append(f"- DF 回写计划: {report['updatePlan']}")
    if report.get("dfDebugReport"):
        lines.append(f"- DF 设计器调试结果: {report['dfDebugReport']}")
    return "\n".join(lines) + "\n"


def build_debug_payload(job: dict[str, Any], sql_text: str | None) -> dict[str, Any]:
    if sql_text is not None:
        payload, _summary = df_update_transform_sql.build_transform_payload(job, sql_text)
        json_detail = payload["jsonDetail"]
    else:
        json_detail = job["jsonDetail"]
    return {"id": str(job["id"]), "jobType": "transform", "jsonDetail": json_detail}


def extract_test_id(response: Any) -> str | None:
    if not isinstance(response, dict):
        return None
    data = response.get("data")
    if isinstance(data, dict):
        for key in ("testId", "id", "jobExecutionId"):
            if data.get(key):
                return str(data[key])
    if isinstance(data, (str, int)):
        return str(data)
    for key in ("testId", "id"):
        if response.get(key):
            return str(response[key])
    return None


def poll_test_result(
    session: df_export_transform_sql.AuthSession,
    test_id: str,
    *,
    interval_seconds: float,
    max_polls: int,
) -> dict[str, Any]:
    last_response: Any = None
    for poll_index in range(1, max_polls + 1):
        last_response = df_export_transform_sql.request_json(
            session,
            "GET",
            f"/dataIntegration/api/v1/jobExecution/testJobResult/{test_id}",
        )
        data = last_response.get("data") if isinstance(last_response, dict) else None
        status = data.get("status") if isinstance(data, dict) else None
        if status and status != "RUNNING":
            return {"polls": poll_index, "response": last_response}
        time.sleep(interval_seconds)
    return {"polls": max_polls, "response": last_response, "timeout": True}


def execute_df_debug(
    session: df_export_transform_sql.AuthSession,
    manifest: dict[str, Any],
    sql_dir: Path,
    out_dir: Path,
    *,
    interval_seconds: float,
    max_polls: int,
) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    results = []
    for item in manifest.get("transforms", []):
        transform_name = str(item["transformName"])
        job = df_export_transform_sql.get_job(session, str(item["transformId"]))
        local_sql = df_update_transform_sql.read_sql_text(manifest_sql_path(sql_dir, item))
        payload = build_debug_payload(job, local_sql)
        submit_response = df_export_transform_sql.request_json(
            session,
            "POST",
            "/dataIntegration/api/v1/jobExecution/testJob",
            payload,
        )
        test_id = extract_test_id(submit_response)
        result: dict[str, Any] = {
            "transformName": transform_name,
            "transformId": str(item["transformId"]),
            "submitted": test_id is not None,
            "testId": test_id,
            "submitResponse": submit_response,
        }
        if test_id:
            result["pollResult"] = poll_test_result(
                session,
                test_id,
                interval_seconds=interval_seconds,
                max_polls=max_polls,
            )
        results.append(result)
    report = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "executed": True,
        "results": results,
    }
    write_json(out_dir / "df_designer_debug_report.json", report)
    return report


def resolve_initial_sql_dir(
    args: argparse.Namespace,
    session: df_export_transform_sql.AuthSession | None,
    work_dir: Path,
) -> tuple[Path, dict[str, Any], list[dict[str, Any]]]:
    steps = []
    if args.sql_dir:
        export_dir = Path(args.sql_dir)
        if not manifest_path(export_dir).exists():
            raise SystemExit(f"manifest not found in --sql-dir: {export_dir}")
        steps.append({"name": "使用本地 SQL 导出目录", "status": "ok", "artifact": str(export_dir)})
    else:
        if session is None:
            raise SystemExit("internal error: session is required when --sql-dir is not provided")
        parent = df_export_transform_sql.resolve_parent_job(
            session,
            job_id=args.job_id,
            job_name=args.job_name,
        )
        export_dir = work_dir / "df_export"
        manifest = df_export_transform_sql.export_transform_sql(session, parent, export_dir)
        steps.append(
            {
                "name": "导出 DataFactory 线上 SQL",
                "status": "ok",
                "artifact": str(export_dir / "manifest.json"),
                "message": f"transforms={len(manifest.get('transforms', []))}",
            }
        )
    selected_dir = work_dir / "current_sql"
    selected_manifest = materialize_selected_sql_dir(export_dir, selected_dir, args.transform_names)
    steps.append(
        {
            "name": "准备待调试 SQL 工作区",
            "status": "ok",
            "artifact": str(selected_dir),
            "message": f"selected={len(selected_manifest.get('transforms', []))}",
        }
    )
    return selected_dir, selected_manifest, steps


def validate_sql_set(
    args: argparse.Namespace,
    sql_dir: Path,
    out_dir: Path,
    *,
    label: str,
) -> tuple[dict[str, Any], list[dict[str, Any]]]:
    steps = []
    encoding_report = run_encoding_check(sql_dir, out_dir / "encoding")
    steps.append(
        {
            "name": f"{label}乱码校验",
            "status": "ok" if encoding_report["errorCount"] == 0 else "error",
            "artifact": str(out_dir / "encoding" / "encoding_check.json"),
        }
    )
    static_report = None
    if not args.skip_static_validation:
        static_report = run_static_kb_validation(sql_dir, out_dir / "static_kb")
        static_risk_count = sum(1 for row in static_report.get("results", []) if row.get("forbidden_patterns"))
        steps.append(
            {
                "name": f"{label}知识库静态校验",
                "status": "ok" if static_risk_count == 0 else "warn",
                "artifact": str(out_dir / "static_kb" / "validation_report.md"),
                "message": f"validated={static_report['validated_files']}, risks={static_risk_count}",
            }
        )
    runtime_report = None
    if not args.skip_runtime_check:
        try:
            runtime_report = run_runtime_rollback_check(args, sql_dir, out_dir / "runtime_rollback")
            steps.append(
                {
                    "name": f"{label}数据库回滚校验",
                    "status": "ok" if runtime_report["error_count"] == 0 else "error",
                    "artifact": str(out_dir / "runtime_rollback" / "runtime_rollback_check_report.json"),
                    "message": f"checked={runtime_report['checked_files']}, errors={runtime_report['error_count']}",
                }
            )
        except Exception as exc:  # noqa: BLE001 - keep the full orchestration report usable.
            if args.require_runtime_check:
                raise
            steps.append(
                {
                    "name": f"{label}数据库回滚校验",
                    "status": "incomplete",
                    "artifact": None,
                    "message": str(exc),
                }
            )
    gate = validation_gate(encoding_report, static_report, runtime_report)
    return gate, steps


def run_update_plan(
    args: argparse.Namespace,
    session: df_export_transform_sql.AuthSession,
    source_dir: Path,
    work_dir: Path,
) -> tuple[dict[str, Any], list[dict[str, Any]]]:
    steps = []
    plan = df_update_transform_sql.create_update_plan(
        session,
        source_dir=source_dir,
        runs_dir=work_dir,
        job_id=args.job_id,
        job_name=args.job_name,
        transform_names=args.transform_names,
        stamp=args.stamp,
    )
    steps.append(
        {
            "name": "生成 DF 回写计划",
            "status": "ok",
            "artifact": str(Path(plan["updateDir"]) / "update_plan.json"),
            "message": f"planned={len(plan['planned'])}, skipped={len(plan['skipped'])}",
        }
    )
    if args.execute_update:
        save_result = df_update_transform_sql.execute_update_plan(session, plan)
        verify_result = df_update_transform_sql.verify_update_plan(session, plan)
        steps.append(
            {
                "name": "执行 DF 回写并回读校验",
                "status": "ok",
                "artifact": str(Path(plan["updateDir"]) / "verify_result.json"),
                "message": f"saved={len(save_result['saved'])}, verified={len(verify_result['verified'])}",
            }
        )
    else:
        steps.append(
            {
                "name": "执行 DF 回写并回读校验",
                "status": "skipped",
                "artifact": None,
                "message": "未传 --execute-update，仅生成 dry-run 计划",
            }
        )
    return plan, steps


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="HDW-ETL DF export, evidence validation, repair workspace, and optional update pipeline"
    )
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH), help="DF login config")
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--job-id", help="DataFactory parent job id")
    parser.add_argument("--job-name", help="DataFactory parent job name")
    parser.add_argument("--transform-name", action="append", dest="transform_names", help="selected child transform")
    parser.add_argument("--profession", help="profession name for report context")
    parser.add_argument("--indicator-code", action="append", dest="indicator_codes", help="indicator code for report context")
    parser.add_argument("--sql-dir", help="use an existing exported SQL dir instead of exporting from DF")
    parser.add_argument("--repair-dir", help="directory containing repaired SQL files to validate and optionally update")
    parser.add_argument("--runs-dir", default=str(DEFAULT_RUNS_DIR))
    parser.add_argument("--stamp", help="timestamp suffix; auto-generated by default")
    parser.add_argument("--skip-static-validation", action="store_true")
    parser.add_argument("--skip-runtime-check", action="store_true")
    parser.add_argument("--require-runtime-check", action="store_true")
    parser.add_argument("--timestamp", default="1970-01-01 00:00:00", help="timestamp used for rollback SQL placeholders")
    parser.add_argument("--db-config", default=str(DEFAULT_DB_CONFIG_PATH))
    parser.add_argument("--db-connection")
    parser.add_argument("--host")
    parser.add_argument("--port", type=int)
    parser.add_argument("--database")
    parser.add_argument("--user")
    parser.add_argument("--password")
    parser.add_argument("--db-password-env", dest="db_password_env")
    parser.add_argument("--connect-timeout", type=int)
    parser.add_argument("--statement-timeout-seconds", type=int)
    parser.add_argument("--execute-update", action="store_true", help="actually save repaired SQL back to DF")
    parser.add_argument(
        "--execute-df-debug",
        action="store_true",
        help="call DF designer testJob for selected local SQL; this may execute SQL in the target system",
    )
    parser.add_argument("--df-debug-poll-interval", type=float, default=2.0)
    parser.add_argument("--df-debug-max-polls", type=int, default=60)
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    if not args.sql_dir and not (args.job_id or args.job_name):
        raise SystemExit("either --sql-dir or --job-id/--job-name is required")
    if args.execute_update and not args.repair_dir:
        raise SystemExit("--execute-update requires --repair-dir")

    stamp = args.stamp or now_stamp()
    args.stamp = stamp
    work_root = Path(args.runs_dir) / f"hdw_etl_debug_repair_{stamp}"
    work_root.mkdir(parents=True, exist_ok=True)
    session = None
    if not args.sql_dir or args.repair_dir or args.execute_df_debug:
        session = df_export_transform_sql.build_login_session(args)

    current_sql_dir, current_manifest, steps = resolve_initial_sql_dir(args, session, work_root)
    current_gate, validation_steps = validate_sql_set(args, current_sql_dir, work_root / "current_validation", label="当前 SQL")
    steps.extend(validation_steps)

    repair_sql_dir = None
    repair_gate = None
    update_plan = None
    if args.repair_dir:
        repair_sql_dir = work_root / "repair_sql"
        materialize_selected_sql_dir(Path(args.repair_dir), repair_sql_dir, args.transform_names)
        repair_gate, repair_steps = validate_sql_set(args, repair_sql_dir, work_root / "repair_validation", label="修复 SQL")
        steps.extend(repair_steps)
        if repair_gate["encodingPassed"] and repair_gate["runtimePassed"]:
            if session is None:
                raise SystemExit("internal error: session is required for update plan")
            update_plan, update_steps = run_update_plan(args, session, repair_sql_dir, work_root)
            steps.extend(update_steps)
        else:
            steps.append(
                {
                    "name": "生成 DF 回写计划",
                    "status": "blocked",
                    "artifact": None,
                    "message": "修复 SQL 未通过乱码或运行回滚门禁，未生成 DF 回写计划",
                }
            )
    else:
        repair_sql_dir = work_root / "repair_sql"
        copy_sql_workspace(current_sql_dir, repair_sql_dir)
        steps.append(
            {
                "name": "生成修复 SQL 工作区",
                "status": "ok",
                "artifact": str(repair_sql_dir),
                "message": "已复制当前 SQL，后续在此目录修改后用 --repair-dir 复跑",
            }
        )

    df_debug_report = None
    if args.execute_df_debug:
        if session is None:
            raise SystemExit("internal error: session is required for DF debug")
        debug_sql_dir = repair_sql_dir if args.repair_dir else current_sql_dir
        debug_manifest = read_json(manifest_path(debug_sql_dir))
        df_debug_report = execute_df_debug(
            session,
            debug_manifest,
            debug_sql_dir,
            work_root / "df_debug",
            interval_seconds=args.df_debug_poll_interval,
            max_polls=args.df_debug_max_polls,
        )
        steps.append(
            {
                "name": "执行 DF 设计器调试",
                "status": "ok",
                "artifact": str(work_root / "df_debug" / "df_designer_debug_report.json"),
            }
        )
    else:
        steps.append(
            {
                "name": "执行 DF 设计器调试",
                "status": "skipped",
                "artifact": None,
                "message": "未传 --execute-df-debug",
            }
        )

    summary = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "profession": args.profession,
        "indicatorCodes": args.indicator_codes or [],
        "parentJob": args.job_id or args.job_name,
        "transformNames": args.transform_names or [],
        "workDir": str(work_root),
        "currentSqlDir": str(current_sql_dir),
        "repairSqlDir": str(repair_sql_dir) if repair_sql_dir else None,
        "currentManifest": str(current_sql_dir / "manifest.json"),
        "currentGate": current_gate,
        "repairGate": repair_gate,
        "gate": repair_gate or current_gate,
        "updatePlan": str(Path(update_plan["updateDir"]) / "update_plan.json") if update_plan else None,
        "dfDebugReport": str(work_root / "df_debug" / "df_designer_debug_report.json") if df_debug_report else None,
        "steps": steps,
    }
    write_json(work_root / "pipeline_report.json", summary)
    (work_root / "pipeline_report.md").write_text(markdown_summary(summary), encoding="utf-8")
    print(
        json.dumps(
            {
                "workDir": str(work_root),
                "currentSqlDir": str(current_sql_dir),
                "repairSqlDir": str(repair_sql_dir) if repair_sql_dir else None,
                "pipelineReport": str(work_root / "pipeline_report.json"),
                "markdownReport": str(work_root / "pipeline_report.md"),
                "gate": summary["gate"],
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
