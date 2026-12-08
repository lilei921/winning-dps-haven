from __future__ import annotations

import json
import os
import re
from dataclasses import dataclass
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"


@dataclass(frozen=True)
class ValidationKey:
    table: str
    flags: tuple[str, ...]


def load_connection():
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    name = config.get("default_connection", "hdw")
    c = config["connections"][name]
    password = os.getenv(c.get("password_env", "")) or c.get("password")
    if not password:
        raise SystemExit("database password is not configured")
    return psycopg2.connect(
        host=c["host"],
        port=c["port"],
        dbname=c["database"],
        user=c["user"],
        password=password,
        connect_timeout=c.get("connect_timeout", 10),
    )


def split_lines(value: str | None) -> list[str]:
    return [item.strip() for item in re.split(r"[\n,;；、]+", str(value or "")) if item.strip()]


def normalize_table(value: str) -> str:
    value = value.strip().lower()
    if "." in value:
        value = value.rsplit(".", 1)[-1]
    return value


def normalize_flag(value: str) -> str:
    return value.strip().lower()


def load_workbook_rows(path: Path) -> dict:
    # Delegate XLSX reading to the JS artifact-tool helper so workbook handling stays consistent.
    import subprocess

    script = ROOT / "tools" / "xlsx_to_json_rows.mjs"
    node = os.getenv(
        "CODEX_NODE",
        r"C:\Users\Administrator\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\bin\node.exe",
    )
    env = dict(os.environ)
    env["NODE_PATH"] = env.get(
        "NODE_PATH",
        r"C:\Users\Administrator\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\node_modules",
    )
    output = subprocess.check_output(
        [node, str(script), str(path), "校验结果标准输出"],
        cwd=str(ROOT),
        env=env,
        text=True,
        encoding="utf-8",
    )
    return json.loads(output)


def table_columns(cur: RealDictCursor, table: str) -> set[str] | None:
    cur.execute(
        """
        select column_name
        from information_schema.columns
        where table_schema = 'public'
          and table_name = %s
        """,
        (table,),
    )
    rows = cur.fetchall()
    if not rows:
        return None
    return {str(row["column_name"]).lower() for row in rows}


def validate_key(cur: RealDictCursor, key: ValidationKey) -> dict:
    columns = table_columns(cur, key.table)
    if columns is None:
        return {
            "status": "无法校验",
            "reason": f"HDW结果表 public.{key.table} 不存在",
            "total_rows": None,
            "valid_rows": None,
            "hit_rows": None,
        }

    missing = [flag for flag in key.flags if flag not in columns]
    if missing:
        return {
            "status": "无法校验",
            "reason": "HDW字段不存在：" + "、".join(missing),
            "total_rows": None,
            "valid_rows": None,
            "hit_rows": None,
        }

    is_del_filter = "coalesce(is_del, 0) = 0" if "is_del" in columns else "true"
    hit_expr = " and ".join([f"coalesce({flag}::text, '') = '98175'" for flag in key.flags])
    sql = f"""
        select
          count(*)::bigint as total_rows,
          count(*) filter (where {is_del_filter})::bigint as valid_rows,
          count(*) filter (where {is_del_filter} and {hit_expr})::bigint as hit_rows
        from public.{key.table}
    """
    cur.execute(sql)
    row = dict(cur.fetchone() or {})
    total = int(row.get("total_rows") or 0)
    valid = int(row.get("valid_rows") or 0)
    hit = int(row.get("hit_rows") or 0)
    if hit > 0:
        status = "已出数"
        reason = f"HDW复核命中 {hit} 行，按 {'+'.join(key.flags)} 均为98175 判断。"
    elif valid > 0:
        status = "未出数"
        reason = f"HDW有效数据 {valid} 行，但 {'+'.join(key.flags)} 未形成98175组合命中。"
    else:
        status = "未出数"
        reason = "HDW结果表存在，但有效数据为0行。"
    return {
        "status": status,
        "reason": reason,
        "total_rows": total,
        "valid_rows": valid,
        "hit_rows": hit,
    }


def main() -> None:
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--workbook", required=True)
    parser.add_argument("--out", required=True)
    args = parser.parse_args()

    workbook = load_workbook_rows(Path(args.workbook))
    headers = workbook["headers"]
    rows = workbook["rows"]
    hidx = {header: idx for idx, header in enumerate(headers)}

    keys: set[ValidationKey] = set()
    row_keys: list[ValidationKey | None] = []
    for row in rows:
        tables = split_lines(row[hidx["HDW表"]])
        flags = [normalize_flag(item) for item in split_lines(row[hidx["HDW_FLAG字段"]])]
        if len(tables) == 1 and flags:
            key = ValidationKey(normalize_table(tables[0]), tuple(sorted(set(flags))))
            keys.add(key)
            row_keys.append(key)
        else:
            row_keys.append(None)

    conn = load_connection()
    conn.set_session(readonly=True, autocommit=True)
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        results = {f"{key.table}|{'|'.join(key.flags)}": validate_key(cur, key) for key in sorted(keys, key=lambda x: (x.table, x.flags))}
        cur.execute(
            """
            select count(*)::int as c
            from information_schema.tables
            where table_type='BASE TABLE'
              and (lower(table_name) like 'dws\\_%' escape '\\' or lower(table_name) like 'ads\\_%' escape '\\')
            """
        )
        dws_ads_count = int(cur.fetchone()["c"])
    conn.close()

    output_rows = []
    status_counts: dict[str, int] = {}
    for row, key in zip(rows, row_keys):
        item = dict(zip(headers, row))
        if key is None:
            status = "无法校验"
            reason = "缺少HDW表或HDW_FLAG字段映射，无法直接按结果表复核。"
            hdw_result = "无法校验"
        else:
            result = results[f"{key.table}|{'|'.join(key.flags)}"]
            status = result["status"]
            reason = result["reason"]
            hdw_result = (
                f"98175组合命中={result['hit_rows']}；有效行={result['valid_rows']}；全表行={result['total_rows']}"
            )
        item["是否出数"] = status
        item["HDW结果"] = hdw_result
        if dws_ads_count == 0:
            item["ADS结果"] = "无法校验：当前HDW连接库未发现ADS表"
            item["DWS结果"] = "无法校验：当前HDW连接库未发现DWS表"
        item["校验修复结果"] = reason
        if "修复状态说明" in item:
            item["修复状态说明"] = reason
        status_counts[status] = status_counts.get(status, 0) + 1
        output_rows.append(item)

    payload = {
        "headers": headers,
        "rows": output_rows,
        "validationResults": results,
        "statusCounts": status_counts,
        "dwsAdsTablesFound": dws_ads_count,
    }
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"out": str(out), "rows": len(output_rows), "statusCounts": status_counts, "dwsAdsTablesFound": dws_ads_count}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
