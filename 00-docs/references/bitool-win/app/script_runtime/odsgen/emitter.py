"""Render an OdsPlan into a compact ODS SQL script."""

from __future__ import annotations

import textwrap

from .planner import OdsPlan


def _indent(sql: str, spaces: int = 4) -> str:
    cleaned = str(sql or "").strip().rstrip(";")
    return textwrap.indent(cleaned, " " * spaces)


def render_plan(plan: OdsPlan, indicator: dict) -> str:
    code = str(indicator.get("caliber_code") or indicator.get("原子指标代码") or "").strip()
    name = str(indicator.get("indicator_name") or indicator.get("原子指标名称") or "").strip()
    source = plan.source
    flag_cte = "FLAG"
    join_sql = "\n    AND ".join(plan.join_conditions)
    where_sql = "\n  AND ".join(plan.where_conditions)
    pre_ctes = "".join(
        f"{name} AS (\n{_indent(cte_sql)}\n),\n" for name, cte_sql in source.pre_ctes
    )
    if source.dedup_keys:
        keys = ", ".join(f"b.{key}" for key in source.dedup_keys)
        if source.dedup_order:
            order = ", ".join(f"b.{item}" for item in source.dedup_order)
        else:
            order = keys
        select_list = ",\n        ".join(["b." + key for key in source.dedup_keys])
        if source.dedup_order:
            select_list += ",\n        " + ",\n        ".join(
                "b." + item.split()[0] for item in source.dedup_order
            )
        flag_columns = [column for column, _value in source.flag_conditions] or [source.flag_column]
        select_list += "".join(
            f",\n        {source.flag_alias}.{column}" for column in flag_columns
        )
        return (
            "-- ===== ODS 层计算 SQL =====\n"
            f"-- 指标：{code} ({name})\n"
            "-- 数据来源：HDW 指标表达式 + ODS 源表映射\n"
            "-- 生成方式：odsgen v2（T1 flag 计数，最小血缘）\n"
            "\n"
            f"WITH {pre_ctes}{flag_cte} AS (\n"
            f"{_indent(source.flag_cte_sql)}\n"
            ")\n"
            f"SELECT {plan.measure_sql} AS ODS_VALUE\n"
            "FROM (\n"
            "    SELECT\n"
            f"        {select_list},\n"
            f"        ROW_NUMBER() OVER (PARTITION BY {keys} ORDER BY {order}) AS rn\n"
            f"    FROM {source.base_table} {source.base_alias}\n"
            f"    {source.join_type} JOIN {flag_cte} {source.flag_alias}\n"
            f"        ON {join_sql}\n"
            f"    WHERE {where_sql}\n"
            ") t\n"
            "WHERE t.rn = 1;\n"
        )
    return (
        "-- ===== ODS 层计算 SQL =====\n"
        f"-- 指标：{code} ({name})\n"
        "-- 数据来源：HDW 指标表达式 + ODS 源表映射\n"
        "-- 生成方式：odsgen v2（T1 flag 计数，最小血缘）\n"
        "\n"
        f"WITH {pre_ctes}{flag_cte} AS (\n"
        f"{_indent(source.flag_cte_sql)}\n"
        ")\n"
        f"SELECT {plan.measure_sql} AS ODS_VALUE\n"
        f"FROM {source.base_table} {source.base_alias}\n"
        f"{source.join_type} JOIN {flag_cte} {source.flag_alias}\n"
        f"    ON {join_sql}\n"
        f"WHERE {where_sql};\n"
    )
