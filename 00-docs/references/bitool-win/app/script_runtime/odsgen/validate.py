"""Static validation for generated ODS SQL."""

from __future__ import annotations

import re

import sqlglot


def validate_sql(sql: str, max_lines: int = 500) -> list[str]:
    errors: list[str] = []
    if not str(sql or "").strip():
        return ["SQL 为空"]
    try:
        sqlglot.parse_one(sql, read="postgres")
    except Exception as exc:  # noqa: BLE001
        errors.append(f"SQL 无法解析: {exc}")
    if "ODS_VALUE" not in sql:
        errors.append("缺少 ODS_VALUE 输出列")
    if re.search(r"(?i)\bSELECT\s+\*", sql):
        errors.append("禁止 SELECT *")
    if len(sql.splitlines()) > max_lines:
        errors.append(f"SQL 行数 {len(sql.splitlines())} 超过上限 {max_lines}")
    return errors
