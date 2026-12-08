#!/usr/bin/env python3
"""Execute generated SQL inside rollback-only transactions to catch runtime errors."""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SQL_DIR = ROOT / "runs" / "hdw_sql_export"
DEFAULT_OUT_DIR = ROOT / "runs" / "hdw_sql_validation"
DEFAULT_DB_CONFIG_PATH = ROOT / "config" / "postgresql_connections.json"


def read_sql(path: Path) -> str:
    for encoding in ("utf-8-sig", "utf-8", "gb18030"):
        try:
            return path.read_text(encoding=encoding)
        except UnicodeDecodeError:
            continue
    return path.read_text(encoding="utf-8", errors="replace")


def normalize_sql(sql: str, timestamp: str) -> str:
    timestamp_literal = f"'{timestamp}'::timestamp"
    return (
        sql.replace("${TIMESTAMP}", timestamp_literal)
        .replace("${lowerbound}", timestamp_literal)
        .replace("${upperbound}", timestamp_literal)
    )


def sql_files(sql_dir: Path | None, sql_file: Path | None) -> list[Path]:
    if sql_file:
        return [sql_file]
    if not sql_dir:
        raise ValueError("Either --sql-file or --sql-dir is required")
    return sorted(sql_dir.glob("*.sql"))


def load_database_config(path: str | Path | None, connection_name: str | None) -> dict[str, Any]:
    if not path:
        return {}
    config_path = Path(path)
    if not config_path.exists():
        return {}
    config = json.loads(config_path.read_text(encoding="utf-8"))
    connections = config.get("connections") or {}
    selected_name = connection_name or config.get("default_connection")
    if not selected_name:
        return {}
    selected = connections.get(selected_name)
    if selected is None:
        raise SystemExit(f"Database connection '{selected_name}' not found in {config_path}")
    if not isinstance(selected, dict):
        raise SystemExit(f"Database connection '{selected_name}' in {config_path} must be an object")
    return selected


def apply_database_config(args: argparse.Namespace) -> argparse.Namespace:
    config = load_database_config(args.db_config, args.db_connection)
    args.host = args.host or os.getenv("HDW_DB_HOST") or config.get("host") or "172.16.252.238"
    args.port = int(args.port or os.getenv("HDW_DB_PORT") or config.get("port") or 6888)
    args.database = args.database or os.getenv("HDW_DB_NAME") or config.get("database") or "HOSPITAL_HDW"
    args.user = args.user or os.getenv("HDW_DB_USER") or config.get("user") or "dbadmin"
    args.password = args.password or config.get("password")
    args.password_env = args.password_env or config.get("password_env")
    args.connect_timeout = int(args.connect_timeout or config.get("connect_timeout") or 10)
    args.statement_timeout_seconds = int(
        args.statement_timeout_seconds or config.get("statement_timeout_seconds") or 60
    )
    return args


def check_files(args: argparse.Namespace) -> dict[str, Any]:
    import psycopg2

    password = args.password or (os.getenv(args.password_env) if args.password_env else None)
    if not password:
        raise SystemExit(
            "Database password is not configured. Add password to config/postgresql_connections.json "
            "or provide --password-env/--password."
        )

    files = sql_files(Path(args.sql_dir) if args.sql_dir else None, Path(args.sql_file) if args.sql_file else None)
    conn = psycopg2.connect(
        host=args.host,
        port=args.port,
        dbname=args.database,
        user=args.user,
        password=password,
        connect_timeout=args.connect_timeout,
    )
    results: list[dict[str, Any]] = []
    try:
        for path in files:
            cur = conn.cursor()
            cur.execute(f"SET statement_timeout = '{int(args.statement_timeout_seconds)}s'")
            sql = normalize_sql(read_sql(path), args.timestamp)
            try:
                cur.execute(sql)
                conn.rollback()
                results.append({"file": str(path), "status": "ok", "error": None})
            except Exception as exc:  # noqa: BLE001 - report DB/runtime error text.
                conn.rollback()
                results.append(
                    {
                        "file": str(path),
                        "status": "error",
                        "error_type": type(exc).__name__,
                        "error": str(exc).splitlines()[0] if str(exc) else repr(exc),
                    }
                )
            finally:
                cur.close()
    finally:
        conn.close()

    return {
        "sql_dir": str(args.sql_dir) if args.sql_dir else None,
        "sql_file": str(args.sql_file) if args.sql_file else None,
        "timestamp": args.timestamp,
        "checked_files": len(results),
        "error_count": sum(1 for row in results if row["status"] != "ok"),
        "results": results,
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Rollback-only runtime check for generated HDW SQL")
    parser.add_argument("--sql-dir", default=str(DEFAULT_SQL_DIR))
    parser.add_argument("--sql-file")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    parser.add_argument("--timestamp", default="1970-01-01 00:00:00")
    parser.add_argument("--db-config", default=str(DEFAULT_DB_CONFIG_PATH))
    parser.add_argument("--db-connection")
    parser.add_argument("--host")
    parser.add_argument("--port", type=int)
    parser.add_argument("--database")
    parser.add_argument("--user")
    parser.add_argument("--password")
    parser.add_argument("--password-env")
    parser.add_argument("--connect-timeout", type=int)
    parser.add_argument("--statement-timeout-seconds", type=int)
    return parser


def main() -> int:
    parser = build_parser()
    args = apply_database_config(parser.parse_args())
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    report = check_files(args)
    out_path = out_dir / "runtime_rollback_check_report.json"
    out_path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"checked_files": report["checked_files"], "error_count": report["error_count"], "json": str(out_path)}, ensure_ascii=False, indent=2))
    return 1 if report["error_count"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
