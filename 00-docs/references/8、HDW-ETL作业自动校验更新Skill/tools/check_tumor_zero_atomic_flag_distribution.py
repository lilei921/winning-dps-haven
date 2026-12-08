from __future__ import annotations

import argparse
import json
import os
import re
from collections import Counter
from datetime import datetime
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"
DEFAULT_INPUT = ROOT / "runs" / "tumor_canvas_atomic_hdw_values_latest.json"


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


def strip_comments(sql: str) -> str:
    lines = []
    for line in sql.replace("\r\n", "\n").split("\n"):
        if line.strip().startswith("--"):
            continue
        lines.append(line)
    return "\n".join(lines).strip().rstrip(";")


def split_select_from(sql: str) -> tuple[str, str]:
    executable = strip_comments(sql)
    match = re.search(r"\bfrom\b", executable, flags=re.IGNORECASE)
    if not match:
        return executable, ""
    return executable[: match.start()], executable[match.start() :]


def extract_flags(text: str) -> list[dict]:
    flags = []
    for match in re.finditer(r"\b([A-Z][A-Z0-9_]*)\.([A-Z][A-Z0-9_]*FLAG)\b", text):
        alias = match.group(1)
        field = match.group(2)
        item = {"alias": alias, "field": field, "qualified": f"{alias}.{field}"}
        if item not in flags:
            flags.append(item)
    return flags


def extract_tables(from_part: str) -> dict[str, str]:
    alias_to_table: dict[str, str] = {}
    pattern = re.compile(
        r"\b(?:from|join)\s+([A-Z_][A-Z0-9_\.]*)\s+([A-Z_][A-Z0-9_]*)",
        flags=re.IGNORECASE,
    )
    for match in pattern.finditer(from_part):
        table = match.group(1).split(".")[-1].lower()
        alias = match.group(2).upper()
        alias_to_table[alias] = table
    return alias_to_table


def field_comment_index() -> dict[tuple[str, str], str]:
    path = ROOT / "references" / "modifier-hdw-full-columns" / "modifier_hdw_full_columns.records.jsonl"
    result: dict[tuple[str, str], str] = {}
    if not path.exists():
        return result
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        item = json.loads(line)
        table = str(item.get("source_table_name") or item.get("hdw_table_name") or "").strip().lower()
        field = str(item.get("source_field_name") or item.get("target_field") or "").strip().upper()
        comment = str(
            item.get("source_field_description")
            or item.get("target_field_comment")
            or item.get("business_description")
            or ""
        ).strip()
        if table and field and comment and (table, field) not in result:
            result[(table, field)] = comment
    return result


def normalize_from_part(from_part: str) -> str:
    # The BI-skills SQL uses unqualified public table names. Keep public in search_path.
    return from_part


def count_flag(cur: RealDictCursor, from_part: str, qualified_flag: str) -> dict:
    query = f"""
        select
          count(*)::bigint as total_rows,
          count(*) filter (where {qualified_flag}::text = '98175')::bigint as rows_98175,
          count(*) filter (where {qualified_flag}::text = '98176')::bigint as rows_98176,
          count(*) filter (where {qualified_flag} is null)::bigint as rows_null,
          count(*) filter (
            where {qualified_flag} is not null
              and {qualified_flag}::text not in ('98175', '98176')
          )::bigint as rows_other,
          count(distinct {qualified_flag}::text)::bigint as distinct_value_count
        {normalize_from_part(from_part)}
    """
    cur.execute("set search_path to public")
    cur.execute(query)
    row = dict(cur.fetchone() or {})
    total = int(row.get("total_rows") or 0)
    rows_98175 = int(row.get("rows_98175") or 0)
    rows_98176 = int(row.get("rows_98176") or 0)
    rows_null = int(row.get("rows_null") or 0)
    rows_other = int(row.get("rows_other") or 0)
    equivalent_zero = total - rows_98175
    return {
        "total_rows": total,
        "rows_98175": rows_98175,
        "rows_98176": rows_98176,
        "rows_null": rows_null,
        "rows_other": rows_other,
        "equivalent_zero_rows": equivalent_zero,
        "all_equivalent_zero": total > 0 and rows_98175 == 0,
        "all_98176": total > 0 and rows_98175 == 0 and rows_98176 == total,
        "all_98176_or_null": total > 0 and rows_98175 == 0 and rows_other == 0 and rows_98176 + rows_null == total,
        "distinct_value_count": int(row.get("distinct_value_count") or 0),
    }


def classify_flag(stat: dict) -> str:
    if stat.get("total_rows", 0) == 0:
        return "无样本行"
    if stat.get("all_98176"):
        return "全部98176"
    if stat.get("all_98176_or_null"):
        return "全部等价0：98176或NULL"
    if stat.get("all_equivalent_zero"):
        return "全部等价0：无98175"
    if stat.get("rows_98175", 0) > 0:
        return "存在98175"
    return "无法分类"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", default=str(DEFAULT_INPUT))
    parser.add_argument("--out", default="")
    args = parser.parse_args()

    payload = json.loads(Path(args.input).read_text(encoding="utf-8"))
    comments = field_comment_index()
    zero_rows = [row for row in payload["rows"] if row.get("output_state") == "0"]

    output_rows = []
    conn = psycopg2.connect(**load_connection_config())
    conn.set_session(readonly=True, autocommit=True)
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        for row in zero_rows:
            select_part, from_part = split_select_from(row.get("sql") or "")
            alias_to_table = extract_tables(from_part)
            select_flags = extract_flags(select_part)
            where_flags = extract_flags(from_part)
            seen = set()
            flag_items = []
            for flag in select_flags:
                key = flag["qualified"]
                if key not in seen:
                    flag_items.append((flag, "聚合判定"))
                    seen.add(key)
            for flag in where_flags:
                key = flag["qualified"]
                if key not in seen:
                    flag_items.append((flag, "筛选条件"))
                    seen.add(key)

            for flag, position in flag_items:
                table = alias_to_table.get(flag["alias"], "")
                try:
                    stat = count_flag(cur, from_part, flag["qualified"])
                    error = ""
                except Exception as exc:
                    cur.connection.rollback()
                    stat = {
                        "total_rows": None,
                        "rows_98175": None,
                        "rows_98176": None,
                        "rows_null": None,
                        "rows_other": None,
                        "equivalent_zero_rows": None,
                        "all_equivalent_zero": False,
                        "all_98176": False,
                        "all_98176_or_null": False,
                        "distinct_value_count": None,
                    }
                    error = f"{type(exc).__name__}: {exc}"
                output_rows.append(
                    {
                        "indicator_code": row["indicator_code"],
                        "indicator_name": row["indicator_name"],
                        "indicator_value": row.get("aggregate_value"),
                        "period": row.get("period"),
                        "hdw_table": table.upper() if table else "",
                        "hdw_flag_field": flag["field"],
                        "qualified_flag": flag["qualified"],
                        "flag_position": position,
                        "field_comment": comments.get((table, flag["field"]), ""),
                        **stat,
                        "flag_classification": "无法统计" if error else classify_flag(stat),
                        "error": error,
                    }
                )
    conn.close()

    summary = Counter(row["flag_classification"] for row in output_rows)
    select_summary = Counter(
        row["flag_classification"] for row in output_rows if row["flag_position"] == "聚合判定"
    )
    out_payload = {
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "source": str(Path(args.input)),
        "profession": "肿瘤专业",
        "zero_indicator_count": len(zero_rows),
        "flag_row_count": len(output_rows),
        "summary": dict(summary),
        "select_flag_summary": dict(select_summary),
        "rows": output_rows,
    }
    out = Path(args.out) if args.out else ROOT / "runs" / f"tumor_zero_atomic_flag_distribution_{datetime.now():%Y%m%d_%H%M%S}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(out_payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "out": str(out),
        "zero_indicator_count": len(zero_rows),
        "flag_row_count": len(output_rows),
        "summary": dict(summary),
        "select_flag_summary": dict(select_summary),
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
