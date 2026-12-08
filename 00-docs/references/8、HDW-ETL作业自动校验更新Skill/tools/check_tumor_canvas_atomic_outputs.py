from __future__ import annotations

import argparse
import csv
import json
import os
import re
from collections import Counter
from datetime import datetime
from decimal import Decimal
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CANVAS_JSON = Path(
    r"C:\Users\Administrator\Desktop\新版skill\BI-skills\canvas-indicator-statistics\output\肿瘤专业医疗质量控制指标15_2025版_skills\画布指标清单-原子指标.json"
)
DEFAULT_DEP_CSV = Path(
    r"C:\Users\Administrator\Desktop\新版skill\BI-skills\output\肿瘤专业医疗质量控制指标15_2025版_skills__原子指标四层依赖表清单.csv"
)
CONFIG = ROOT / "config" / "postgresql_connections.json"


def load_connection_config() -> dict:
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    name = config.get("default_connection", "hdw")
    conn = config["connections"][name]
    password = os.getenv(conn.get("password_env", "")) or conn.get("password")
    if not password:
        raise SystemExit("HDW password is not configured in env/config")
    return {
        "host": conn["host"],
        "port": conn["port"],
        "dbname": conn["database"],
        "user": conn["user"],
        "password": password,
        "connect_timeout": conn.get("connect_timeout", 10),
    }


def parse_canvas_sql(sql: str) -> tuple[str | None, str | None, str | None]:
    table_match = re.search(r"\bfrom\s+([a-zA-Z_][\w\.]*)\s+([a-zA-Z_][\w]*)?", sql, re.IGNORECASE)
    expr_match = re.search(r"\bsum\s*\((.*?)\)\s+molecule_value\b", sql, re.IGNORECASE | re.DOTALL)
    if not table_match or not expr_match:
        return None, None, None
    table = table_match.group(1).strip().lower()
    alias = (table_match.group(2) or "").strip()
    expr = re.sub(r"\s+", " ", expr_match.group(1).strip())
    if alias:
        expr = re.sub(rf"\b{re.escape(alias)}\.", "a.", expr, flags=re.IGNORECASE)
    return table, alias or "a", expr


def read_dependencies(path: Path) -> dict[str, dict]:
    result: dict[str, dict] = {}
    if not path.exists():
        return result
    with path.open("r", encoding="utf-8-sig", newline="") as f:
        for row in csv.DictReader(f):
            code = (row.get("指标id") or "").strip()
            if code:
                result[code] = row
    return result


def table_columns(cur: RealDictCursor, table: str) -> set[str] | None:
    cur.execute(
        """
        select lower(column_name) as column_name
        from information_schema.columns
        where table_schema = 'public'
          and lower(table_name) = lower(%s)
        """,
        (table,),
    )
    rows = cur.fetchall()
    if not rows:
        return None
    return {row["column_name"] for row in rows}


def extract_simple_column(expr: str) -> str | None:
    match = re.fullmatch(r"(?:a\.)?([a-zA-Z_][\w]*)", expr.strip())
    return match.group(1).lower() if match else None


def classify(value) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, Decimal):
        return "0" if value == 0 else "正常有值"
    try:
        return "0" if Decimal(str(value)) == 0 else "正常有值"
    except Exception:
        return "无法分类"


def query_metric(cur: RealDictCursor, table: str, expr: str) -> dict:
    columns = table_columns(cur, table)
    if columns is None:
        return {
            "status": "无法校验",
            "reason": f"ADS表 public.{table} 不存在",
            "aggregate_value": None,
            "total_rows": None,
            "valid_rows": None,
            "non_null_rows": None,
            "zero_rows": None,
            "non_zero_rows": None,
            "min_time_key": None,
            "max_time_key": None,
        }

    simple_col = extract_simple_column(expr)
    if simple_col and simple_col not in columns:
        return {
            "status": "无法校验",
            "reason": f"ADS字段 {simple_col} 不存在于 public.{table}",
            "aggregate_value": None,
            "total_rows": None,
            "valid_rows": None,
            "non_null_rows": None,
            "zero_rows": None,
            "non_zero_rows": None,
            "min_time_key": None,
            "max_time_key": None,
        }

    is_del_filter = "coalesce(a.is_del, 0) = 0" if "is_del" in columns else "true"
    time_select = (
        "min(a.time_key)::text as min_time_key, max(a.time_key)::text as max_time_key"
        if "time_key" in columns
        else "null::text as min_time_key, null::text as max_time_key"
    )
    value_expr = f"({expr})::numeric"
    sql = f"""
        select
          count(*)::bigint as total_rows,
          count(*) filter (where {is_del_filter})::bigint as valid_rows,
          count(*) filter (where {is_del_filter} and {value_expr} is not null)::bigint as non_null_rows,
          count(*) filter (where {is_del_filter} and {value_expr} = 0)::bigint as zero_rows,
          count(*) filter (where {is_del_filter} and {value_expr} <> 0)::bigint as non_zero_rows,
          sum({value_expr}) filter (where {is_del_filter}) as aggregate_value,
          {time_select}
        from public.{table} a
    """
    try:
        cur.execute(sql)
        row = dict(cur.fetchone() or {})
    except Exception as exc:
        cur.connection.rollback()
        return {
            "status": "无法校验",
            "reason": f"聚合SQL执行失败：{type(exc).__name__}: {exc}",
            "aggregate_value": None,
            "total_rows": None,
            "valid_rows": None,
            "non_null_rows": None,
            "zero_rows": None,
            "non_zero_rows": None,
            "min_time_key": None,
            "max_time_key": None,
        }
    state = classify(row.get("aggregate_value"))
    return {
        "status": state,
        "reason": "",
        "aggregate_value": str(row.get("aggregate_value")) if row.get("aggregate_value") is not None else None,
        "total_rows": int(row.get("total_rows") or 0),
        "valid_rows": int(row.get("valid_rows") or 0),
        "non_null_rows": int(row.get("non_null_rows") or 0),
        "zero_rows": int(row.get("zero_rows") or 0),
        "non_zero_rows": int(row.get("non_zero_rows") or 0),
        "min_time_key": row.get("min_time_key"),
        "max_time_key": row.get("max_time_key"),
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--canvas-json", default=str(DEFAULT_CANVAS_JSON))
    parser.add_argument("--dependency-csv", default=str(DEFAULT_DEP_CSV))
    parser.add_argument("--out", default="")
    args = parser.parse_args()

    canvas_path = Path(args.canvas_json)
    dep_path = Path(args.dependency_csv)
    data = json.loads(canvas_path.read_text(encoding="utf-8"))
    dependencies = read_dependencies(dep_path)

    conn = psycopg2.connect(**load_connection_config())
    conn.set_session(readonly=True, autocommit=True)
    rows = []
    counters = Counter()
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        for item in data["原子指标清单"]:
            code = (item.get("指标id（caliber_code）") or "").strip()
            name = (item.get("指标名称（caliber_name）") or "").strip()
            sql = item.get("指标计算sql（sql_middle）") or ""
            table, alias, expr = parse_canvas_sql(sql)
            if table and expr:
                result = query_metric(cur, table, expr)
            else:
                result = {
                    "status": "无法校验",
                    "reason": "无法解析画布SQL中的ADS表或sum表达式",
                    "aggregate_value": None,
                    "total_rows": None,
                    "valid_rows": None,
                    "non_null_rows": None,
                    "zero_rows": None,
                    "non_zero_rows": None,
                    "min_time_key": None,
                    "max_time_key": None,
                }
            dep = dependencies.get(code, {})
            counters[result["status"]] += 1
            rows.append(
                {
                    "indicator_code": code,
                    "indicator_name": name,
                    "output_state": result["status"],
                    "aggregate_value": result["aggregate_value"],
                    "ads_table": table,
                    "ads_expression": expr,
                    "ads_field": extract_simple_column(expr or "") or expr,
                    "total_rows": result["total_rows"],
                    "valid_rows": result["valid_rows"],
                    "non_null_rows": result["non_null_rows"],
                    "zero_rows": result["zero_rows"],
                    "non_zero_rows": result["non_zero_rows"],
                    "min_time_key": result["min_time_key"],
                    "max_time_key": result["max_time_key"],
                    "reason": result["reason"],
                    "dws_tables": dep.get("DWS表", ""),
                    "hdw_tables": dep.get("HDW表", ""),
                    "ods_tables": dep.get("ODS表", ""),
                    "canvas_sql": sql,
                }
            )
    conn.close()

    payload = {
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "profession": "肿瘤专业",
        "canvas_file": str(canvas_path),
        "dependency_file": str(dep_path),
        "summary": dict(counters),
        "total": len(rows),
        "rows": rows,
    }
    out = Path(args.out) if args.out else ROOT / "runs" / f"tumor_canvas_atomic_output_check_{datetime.now():%Y%m%d_%H%M%S}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"out": str(out), "total": len(rows), "summary": dict(counters)}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
