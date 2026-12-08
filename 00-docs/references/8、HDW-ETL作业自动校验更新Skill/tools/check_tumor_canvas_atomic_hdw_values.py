from __future__ import annotations

import argparse
import json
import os
import re
from collections import Counter
from datetime import datetime
from decimal import Decimal
from pathlib import Path

import openpyxl
import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"
DEFAULT_EXEC_XLSX = Path(
    r"C:\Users\Administrator\Desktop\新版skill\BI-skills\output\goal_sql_generation_logs\execution_validation_ads_dws_hdw_after_token_refresh\肿瘤专业医疗质量控制指标15_2025版_skills_ADS_DWS_HDW_execution_validation.xlsx"
)

TABLE_CN = {
    "onc_qctag_inp_bc": "肿瘤专业-乳腺癌住院质控标签表",
    "onc_qctag_inp_lc": "肿瘤专业-肺癌住院质控标签表",
    "onc_qctag_inp_hcc": "肿瘤专业-肝癌住院质控标签表",
    "onc_qctag_inp_cc": "肿瘤专业-宫颈癌住院质控标签表",
    "onc_qctag_inp_gc": "肿瘤专业-胃癌住院质控标签表",
    "onc_qctag_inp_crc": "肿瘤专业-结直肠癌住院质控标签表",
    "onc_qctag_inp_ec": "肿瘤专业-食管癌住院质控标签表",
    "onc_qctag_inp_tc": "肿瘤专业-甲状腺癌住院质控标签表",
    "onc_qctag_inp_pc": "肿瘤专业-前列腺癌住院质控标签表",
    "onc_qctag_inp_rc": "肿瘤专业-肾癌住院质控标签表",
}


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


def read_hdw_sql_rows(path: Path) -> list[dict]:
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb.active
    headers = [str(ws.cell(1, c).value or "").strip() for c in range(1, ws.max_column + 1)]
    idx = {h: i + 1 for i, h in enumerate(headers)}
    required = ["指标口径代码", "指标口径名称", "层级", "状态", "错误信息", "执行SQL"]
    missing = [h for h in required if h not in idx]
    if missing:
        raise SystemExit("execution workbook missing columns: " + ", ".join(missing))
    rows = []
    for r in range(2, ws.max_row + 1):
        if str(ws.cell(r, idx["层级"]).value or "").strip().upper() != "HDW":
            continue
        rows.append(
            {
                "indicator_code": str(ws.cell(r, idx["指标口径代码"]).value or "").strip(),
                "indicator_name": str(ws.cell(r, idx["指标口径名称"]).value or "").strip(),
                "execution_status": str(ws.cell(r, idx["状态"]).value or "").strip(),
                "execution_error": str(ws.cell(r, idx["错误信息"]).value or "").strip(),
                "sql": str(ws.cell(r, idx["执行SQL"]).value or "").strip(),
            }
        )
    return rows


def strip_comments(sql: str) -> str:
    lines = []
    for line in sql.replace("\r\n", "\n").split("\n"):
        if line.strip().startswith("--"):
            continue
        lines.append(line)
    return "\n".join(lines).strip().rstrip(";")


def classify(value) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, Decimal):
        return "0" if value == 0 else "正常有值"
    try:
        return "0" if Decimal(str(value)) == 0 else "正常有值"
    except Exception:
        return "无法分类"


def extract_tables(sql: str) -> list[str]:
    tables = []
    for match in re.finditer(r"\b(?:from|join)\s+([a-zA-Z_][\w\.]*)", sql, flags=re.IGNORECASE):
        table = match.group(1).strip().split(".")[-1].lower()
        if table not in tables:
            tables.append(table)
    return tables


def extract_flag_fields(sql: str) -> list[str]:
    fields = []
    for match in re.finditer(r"\.([A-Z][A-Z0-9_]*FLAG)\b", sql):
        field = match.group(1)
        if field not in fields:
            fields.append(field)
    return fields


def extract_period(sql: str) -> str:
    match = re.search(r"between\s+'(\d{4}-\d{2}-\d{2})'\s+and\s+'(\d{4}-\d{2}-\d{2})'", sql, re.IGNORECASE)
    if not match:
        return "统计期间未在SQL中显式给出"
    return f"{match.group(1)}至{match.group(2)}"


def run_value_query(cur: RealDictCursor, sql: str):
    executable = strip_comments(sql)
    cur.execute("set search_path to public")
    cur.execute(executable)
    row = cur.fetchone()
    if row is None:
        return None
    if isinstance(row, dict):
        return next(iter(row.values()), None)
    return row[0]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--execution-xlsx", default=str(DEFAULT_EXEC_XLSX))
    parser.add_argument("--out", default="")
    args = parser.parse_args()

    source = Path(args.execution_xlsx)
    rows = read_hdw_sql_rows(source)
    conn = psycopg2.connect(**load_connection_config())
    conn.set_session(readonly=True, autocommit=True)
    output_rows = []
    counters = Counter()
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        for row in rows:
            sql = row["sql"]
            tables = extract_tables(sql)
            flags = extract_flag_fields(sql)
            period = extract_period(sql)
            try:
                value = run_value_query(cur, sql)
                state = classify(value)
                reason = ""
            except Exception as exc:
                cur.connection.rollback()
                value = None
                state = "无法校验"
                reason = f"HDW层SQL执行失败：{type(exc).__name__}: {exc}"
            counters[state] += 1
            output_rows.append(
                {
                    **row,
                    "output_state": state,
                    "aggregate_value": str(value) if value is not None else None,
                    "hdw_tables": tables,
                    "hdw_table_cn": [TABLE_CN.get(t, t) for t in tables],
                    "hdw_flag_fields": flags,
                    "period": period,
                    "reason": reason,
                }
            )
    conn.close()

    payload = {
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "profession": "肿瘤专业",
        "source_execution_xlsx": str(source),
        "validation_layer": "HDW",
        "total": len(output_rows),
        "summary": dict(counters),
        "rows": output_rows,
    }
    out = Path(args.out) if args.out else ROOT / "runs" / f"tumor_canvas_atomic_hdw_values_{datetime.now():%Y%m%d_%H%M%S}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"out": str(out), "total": len(output_rows), "summary": dict(counters)}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
