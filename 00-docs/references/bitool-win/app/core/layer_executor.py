from __future__ import annotations

import json
import csv
import re
from dataclasses import dataclass
from datetime import date, datetime, time
from decimal import Decimal
from pathlib import Path
from typing import Any, Callable

from ..engine.execution.guard import ensure_read_only
from .datasource_config import DataSourceConfig
from .sql_files import LayerSql, LAYER_NAMES


METRIC_COLUMNS = ("bi_value", "dws_value", "hdw_value", "ods_value", "molecule_value", "denominator_value", "fz", "fm")
METRIC_SCOPE_COLUMNS = {
    "dept_key",
    "hospital_key",
    "hospital_soid",
    "hosp_scope_soid",
    "sys_soid",
    "time_key",
}
LAYER_CONSISTENCY_BASENAME = "layer_consistency_results"
LAYER_CONSISTENCY_COLUMNS = [
    ("indicator_code", "指标代码"),
    ("is_consistent", "是否一致"),
    ("check_status", "校验状态"),
    ("reason", "不一致原因"),
    ("diagnosis_summary", "层级差异诊断"),
    ("ads_value", "ADS结果值"),
    ("dws_value", "DWS结果值"),
    ("hdw_value", "HDW结果值"),
    ("ods_value", "ODS结果值"),
    ("ads_status", "ADS状态"),
    ("dws_status", "DWS状态"),
    ("hdw_status", "HDW状态"),
    ("ods_status", "ODS状态"),
    ("ads_source", "ADS数据源"),
    ("dws_source", "DWS数据源"),
    ("hdw_source", "HDW数据源"),
    ("ods_source", "ODS数据源"),
    ("source_file", "源文件"),
]
DIFFERENCE_KEY_COLUMNS = ("ENCOUNTER_ID", "HOSP_SCOPE_SOID", "SYS_SOID")
DIFFERENCE_DETAIL_ROW_LIMIT = 5000
DIFFERENCE_EXAMPLE_LIMIT = 20
DIFFERENCE_LOOKUP_LIMIT = 50
DWS_DRILLDOWN_ROW_LIMIT = 1000
SQL_JOIN_KEYWORDS = {
    "INNER",
    "LEFT",
    "RIGHT",
    "FULL",
    "CROSS",
    "JOIN",
    "WHERE",
    "ON",
    "GROUP",
    "HAVING",
    "ORDER",
    "LIMIT",
    "UNION",
}
DWS_DRILLDOWN_KEY_COLUMNS = (
    "ENCOUNTER_ID",
    "PATIENT_ID",
    "VISIT_ID",
    "ORDER_ID",
    "APPLY_ID",
    "REPORT_ID",
    "OPER_ID",
    "OPERATION_ID",
    "SURG_ID",
    "ANES_ID",
    "EMPL_ID",
    "DOCTOR_ID",
    "NURSE_ID",
    "EXAM_ID",
    "CHECKUP_ID",
    "PE_ID",
    "PE_ENCOUNTER_ID",
)
DWS_DRILLDOWN_PATIENT_COLUMNS = (
    "PATIENT_ID",
    "PERSON_ID",
    "PATIENT_NO",
    "MEDICAL_RECORD_NO",
    "INP_NO",
    "OUTP_NO",
    "PATIENT_NAME",
    "FULL_NAME",
    "PERSON_NAME",
    "NAME",
    "SEX",
    "GENDER",
    "BIRTH_DATE",
    "AGE",
)
DWS_DRILLDOWN_ENCOUNTER_COLUMNS = (
    "ENCOUNTER_ID",
    "VISIT_ID",
    "ENCOUNTER_NO",
    "ADMISSION_NO",
    "ENCOUNTER_TYPE",
    "ENCOUNTER_TYPE_CODE",
    "VISIT_TYPE",
    "VISIT_TYPE_CODE",
    "ADMITTED_AT",
    "DISCHARGED_AT",
    "VISITED_AT",
    "REGISTERED_AT",
    "APPOINTED_AT",
    "COMPLETED_AT",
    "PE_REGISTERED_AT",
    "PE_APPOINTED_AT",
    "PE_COMPLETED_AT",
    "DEPT_NAME",
    "WARD_NAME",
    "BED_NO",
    "DOCTOR_NAME",
)
DWS_DRILLDOWN_BUSINESS_COLUMNS = (
    "DIAGNOSIS_CODE",
    "DIAGNOSIS_NAME",
    "MAIN_DIAGNOSIS_CODE",
    "MAIN_DIAGNOSIS_NAME",
    "OPER_CODE",
    "OPER_NAME",
    "OPERATION_CODE",
    "OPERATION_NAME",
    "ORDER_CODE",
    "ORDER_NAME",
    "ITEM_CODE",
    "ITEM_NAME",
    "EXAM_CODE",
    "EXAM_NAME",
    "REPORT_NO",
    "RESULT_VALUE",
    "RESULT_TEXT",
)
DWS_DRILLDOWN_TIME_COLUMNS = (
    "TIME_KEY",
    "UPDATED_AT",
    "VISITED_AT",
    "ADMITTED_AT",
    "REGISTERED_AT",
    "APPOINTED_AT",
    "COMPLETED_AT",
    "PE_REGISTERED_AT",
    "PE_APPOINTED_AT",
    "PE_COMPLETED_AT",
    "DISCHARGE_TIME",
    "DISCHARGE_AT",
    "REPORT_TIME",
    "REPORT_AT",
    "APPLY_TIME",
    "APPLY_AT",
    "ORDER_TIME",
    "ORDER_AT",
    "OPER_TIME",
    "OPER_AT",
    "START_TIME",
    "END_TIME",
    "REC_DATE",
    "WNBI_DATE",
)
DWS_DRILLDOWN_CONTEXT_COLUMNS = (
    "DEPT_NAME",
    "WARD_KEY",
    "WARD_ID",
    "WARD_NO",
    "WARD_NAME",
    "DOCTOR_KEY",
    "DOCTOR_ID",
    "DOCTOR_NAME",
)
DWS_DRILLDOWN_EXCLUDED_COLUMNS = {
    "HOSP_SCOPE_SOID",
    "SYS_SOID",
    "CREATED_AT",
    "HOSPITAL_KEY",
    "HOSPITAL_SOID",
    "DEPT_KEY",
    "DEPT_ID",
    "DEPT_NO",
}
DWS_DRILLDOWN_HOSPITAL_ALIAS = "DRILLDOWN_DIM_HOSPITAL"
DWS_DRILLDOWN_DEPT_ALIAS = "DRILLDOWN_DIM_DEPT"
DWS_DRILLDOWN_ENCOUNTER_TYPE_ALIAS = "DRILLDOWN_DIM_ENCOUNTER_TYPE"
DWS_DRILLDOWN_SQL_FUNCTIONS = {
    "ABS",
    "CAST",
    "COALESCE",
    "COUNT",
    "DATE",
    "DECIMAL",
    "DISTINCT",
    "ELSE",
    "END",
    "EXTRACT",
    "MAX",
    "MIN",
    "NULLIF",
    "ROUND",
    "SUM",
    "THEN",
    "WHEN",
}


def quote_string(value: Any) -> str:
    return "'" + str(value).replace("'", "''") + "'"


def end_of_day_if_date_only(value: Any) -> str:
    text = str(value or "").strip()
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", text):
        return f"{text} 23:59:59"
    return text


def normalize_list(value: Any, quote_items: bool = False) -> str:
    if isinstance(value, (list, tuple)):
        values = value
    else:
        values = [item.strip() for item in str(value).split(",") if item.strip()]
    if quote_items:
        return ",".join(quote_string(item) for item in values)
    return ",".join(str(item) for item in values)


def replace_schema_placeholder(sql: str, placeholder: str, schema: str) -> str:
    if schema:
        return sql.replace(f"{placeholder}.", f"{schema}.").replace(placeholder, schema)
    return sql.replace(f"{placeholder}.", "").replace(placeholder, "")


def substitute_params(sql: str, params: dict[str, Any], schema: str = "") -> str:
    end_time = params.get("end") or params.get("jssj") or ""
    replacements = {
        "@kssj": quote_string(params.get("start") or params.get("kssj") or ""),
        "@jssj": quote_string(end_of_day_if_date_only(end_time)),
        "@hospital_key": normalize_list(params.get("hospital_key", "-1"), quote_items=False),
        "@hospital_soid": normalize_list(params.get("hospital_soid", "-1"), quote_items=True),
        "@PC_HOSP_SCOPE_SOID": normalize_list(params.get("hospital_soid", "-1"), quote_items=True),
        "@HDW_SCHEMA": schema,
        "@ODS_SCHEMA": schema,
    }
    rendered = sql
    for key, value in replacements.items():
        rendered = replace_schema_placeholder(rendered, key, str(value)) if key.endswith("_SCHEMA") else rendered.replace(key, str(value))
    return rendered


def remaining_placeholders(sql: str) -> list[str]:
    return sorted(set(re.findall(r"@[A-Za-z_][A-Za-z0-9_]*", sql)))


def metric_column_index(description) -> int:
    columns = [desc[0] for desc in description]
    for idx, column in enumerate(columns):
        if str(column).lower() in METRIC_COLUMNS:
            return idx
    inferred_indexes = [
        idx
        for idx, column in enumerate(columns)
        if (
            str(column).strip().lower() not in METRIC_SCOPE_COLUMNS
            and not str(column).strip().lower().endswith("_key")
        )
    ]
    if len(inferred_indexes) == 1 and len(columns) > 1:
        return inferred_indexes[0]
    raise ValueError(f"未识别指标值列，实际返回列: {', '.join(map(str, columns))}")


def metric_value_from_rows(cursor, rows) -> Any:
    if not rows:
        return None
    metric_idx = metric_column_index(cursor.description)
    if len(rows) == 1:
        return rows[0][metric_idx]
    values = []
    for row in rows:
        value = row[metric_idx]
        if value is None:
            continue
        values.append(value)
    if not values:
        return None
    if all(isinstance(value, (int, float, Decimal)) for value in values):
        total = None
        for value in values:
            total = value if total is None else total + value
        return total
    if all(not isinstance(value, (int, float, Decimal)) for value in values):
        return len({str(value) for value in values})
    raise ValueError("多行结果的指标值列同时包含数值和非数值，无法确定汇总口径")


def metric_column_name(description, index: int) -> str:
    try:
        return str(description[index][0])
    except Exception:
        return ""


def decimal_value(value: Any) -> Decimal | None:
    if value is None:
        return None
    if isinstance(value, Decimal):
        return value
    text = str(value).strip()
    if not text:
        return None
    try:
        return Decimal(text)
    except Exception:
        return None


def is_zero_result_value(value: Any) -> bool:
    number = decimal_value(value)
    return number is not None and number == 0


def needs_empty_or_zero_diagnostics(value: Any) -> bool:
    return not str(value or "").strip() or is_zero_result_value(value)


def strip_sql_statement_semicolon(sql: str) -> str:
    return str(sql or "").strip().rstrip(";").strip()


def find_top_level_keyword(sql: str, start: int, keywords: tuple[str, ...]) -> tuple[int, str]:
    depth = 0
    quote = ""
    index = max(0, start)
    while index < len(sql):
        char = sql[index]
        if quote:
            if char == quote:
                if index + 1 < len(sql) and sql[index + 1] == quote:
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in ("'", '"'):
            quote = char
            index += 1
            continue
        if char == "(":
            depth += 1
            index += 1
            continue
        if char == ")":
            depth = max(0, depth - 1)
            index += 1
            continue
        if depth == 0:
            for keyword in keywords:
                match = re.match(rf"\b{keyword}\b", sql[index:], re.IGNORECASE)
                if match:
                    return index, keyword.upper()
        index += 1
    return -1, ""


def split_top_level_and_conditions(condition_sql: str) -> list[str]:
    text = str(condition_sql or "").strip()
    if not text:
        return []
    conditions: list[str] = []
    depth = 0
    quote = ""
    between_pending = 0
    start = 0
    index = 0
    while index < len(text):
        char = text[index]
        if quote:
            if char == quote:
                if index + 1 < len(text) and text[index + 1] == quote:
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in ("'", '"'):
            quote = char
            index += 1
            continue
        if char == "(":
            depth += 1
            index += 1
            continue
        if char == ")":
            depth = max(0, depth - 1)
            index += 1
            continue
        if depth == 0 and re.match(r"\bBETWEEN\b", text[index:], re.IGNORECASE):
            between_pending += 1
            index += len(re.match(r"\bBETWEEN\b", text[index:], re.IGNORECASE).group(0))
            continue
        if depth == 0 and re.match(r"\bAND\b", text[index:], re.IGNORECASE):
            if between_pending:
                between_pending -= 1
                index += len(re.match(r"\bAND\b", text[index:], re.IGNORECASE).group(0))
                continue
            part = text[start:index].strip()
            if part:
                conditions.append(part)
            index += len(re.match(r"\bAND\b", text[index:], re.IGNORECASE).group(0))
            start = index
            continue
        index += 1
    tail = text[start:].strip()
    if tail:
        conditions.append(tail)
    return conditions


def split_top_level_add_terms(text: str) -> list[str]:
    """按顶层 `+` / `-` 拆分表达式（括号、引号内的算符不拆）。

    用于把 `COUNT(DISTINCT CASE ... END) + COUNT(DISTINCT CASE ... END)`
    这类加法组合拆成单个度量项，避免把去重键切成错误片段。
    """
    value = str(text or "").strip()
    if not value:
        return []
    items: list[str] = []
    depth = 0
    quote = ""
    start = 0
    index = 0
    while index < len(value):
        char = value[index]
        if quote:
            if char == quote:
                if index + 1 < len(value) and value[index + 1] == quote:
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in ("'", '"'):
            quote = char
            index += 1
            continue
        if char == "(":
            depth += 1
        elif char == ")":
            depth = max(0, depth - 1)
        elif char in ("+", "-") and depth == 0:
            item = value[start:index].strip()
            if item:
                items.append(item)
            start = index + 1
        index += 1
    tail = value[start:].strip()
    if tail:
        items.append(tail)
    return items


def split_top_level_csv(text: str) -> list[str]:
    value = str(text or "").strip()
    if not value:
        return []
    items: list[str] = []
    depth = 0
    quote = ""
    start = 0
    index = 0
    while index < len(value):
        char = value[index]
        if quote:
            if char == quote:
                if index + 1 < len(value) and value[index + 1] == quote:
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in ("'", '"'):
            quote = char
            index += 1
            continue
        if char == "(":
            depth += 1
        elif char == ")":
            depth = max(0, depth - 1)
        elif char == "," and depth == 0:
            item = value[start:index].strip()
            if item:
                items.append(item)
            start = index + 1
        index += 1
    tail = value[start:].strip()
    if tail:
        items.append(tail)
    return items


def normalize_sql_inline(sql: str) -> str:
    return re.sub(r"\s+", " ", str(sql or "").strip()).strip()


def split_select_item_alias(item: str) -> tuple[str, str]:
    text = str(item or "").strip()
    match = re.match(r'(?is)^(.+?)\s+(?:AS\s+)?[`"]?([A-Z_][A-Z0-9_]*)[`"]?\s*$', text)
    if not match:
        return text, ""
    return match.group(1).strip(), match.group(2).lower()


def metric_select_expression(sql: str, metric_column: str) -> tuple[str, str]:
    statement = strip_sql_statement_semicolon(sql)
    select_index, _ = find_top_level_keyword(statement, 0, ("SELECT",))
    if select_index == -1:
        return "", ""
    from_index, _ = find_top_level_keyword(statement, select_index, ("FROM",))
    if from_index == -1:
        return "", ""
    select_clause = statement[select_index + len("SELECT") : from_index].strip()
    metric_column = str(metric_column or "").strip().lower()
    fallback_expression = ""
    fallback_item = ""
    for item in split_top_level_csv(select_clause):
        expression, alias = split_select_item_alias(item)
        if not fallback_expression:
            fallback_expression = expression
            fallback_item = item
        if metric_column and alias == metric_column:
            return normalize_sql_inline(expression), normalize_sql_inline(item)
    if len(split_top_level_csv(select_clause)) == 1:
        return normalize_sql_inline(fallback_expression), normalize_sql_inline(fallback_item)
    return "", ""


def count_sql_scope(sql: str) -> dict[str, Any] | None:
    statement = strip_sql_statement_semicolon(sql)
    select_index, _ = find_top_level_keyword(statement, 0, ("SELECT",))
    if select_index == -1:
        return None
    from_index, _ = find_top_level_keyword(statement, select_index, ("FROM",))
    if from_index == -1:
        return None
    where_index, _ = find_top_level_keyword(statement, from_index, ("WHERE",))
    tail_keywords = ("GROUP\\s+BY", "HAVING", "ORDER\\s+BY", "LIMIT", "UNION")
    if where_index == -1:
        from_end, _ = find_top_level_keyword(statement, from_index + len("FROM"), tail_keywords)
        where_clause = ""
    else:
        from_end = where_index
        where_end, _ = find_top_level_keyword(statement, where_index + len("WHERE"), tail_keywords)
        where_clause = statement[where_index + len("WHERE") : where_end if where_end != -1 else len(statement)].strip()
    if from_end == -1:
        from_end = len(statement)
    prefix = statement[:select_index].strip()
    from_clause = statement[from_index:from_end].strip()
    if not from_clause:
        return None
    return {
        "prefix": f"{prefix}\n" if prefix else "",
        "from_clause": from_clause,
        "where_clause": where_clause,
        "conditions": split_top_level_and_conditions(where_clause),
    }


def build_count_sql(scope: dict[str, Any], conditions: list[str] | None = None) -> str:
    sql = f"{scope.get('prefix', '')}SELECT COUNT(*) AS bi_value\n{scope['from_clause']}"
    if conditions:
        sql += "\nWHERE " + "\n  AND ".join(conditions)
    return sql


def fetch_count_value(cursor, sql: str) -> Decimal | None:
    try:
        cursor.execute(sql)
        rows = cursor.fetchall()
        if not rows:
            return None
        value = rows[0][0] if rows[0] else None
        return decimal_value(value)
    except Exception:
        return None


def format_count_value(value: Decimal | None) -> str:
    return "" if value is None else format_value(value)


def should_skip_expensive_volume_diagnostics(sql: str) -> bool:
    """Avoid replaying large old-DataFactory ODS queries multiple times for zero diagnostics."""
    text = str(sql or "")
    upper = text.upper()
    if "ODS_VALUE" not in upper:
        return False
    old_datafactory_marker = "从旧 DATAFACTORY 子作业" in upper or "旧 DATAFACTORY" in upper
    complex_ods_markers = (
        "OUTP_QCTAG_CHEMO_REC",
        "MEDTECH_LIS_QCTAG_SAMPLE",
    )
    has_complex_source = any(marker in upper for marker in complex_ods_markers)
    has_union_or_large_sql = re.search(r"\bUNION\b", upper) is not None or len(text) > 10000
    return old_datafactory_marker and has_complex_source and has_union_or_large_sql


def query_volume_diagnostics(cursor, sql: str) -> dict[str, Any]:
    if should_skip_expensive_volume_diagnostics(sql):
        return {"diagnostics_skipped": "复杂 ODS SQL 跳过行数拆解诊断，避免重复全量扫描"}
    scope = count_sql_scope(sql)
    if not scope:
        return {}
    source_count = fetch_count_value(cursor, build_count_sql(scope))
    conditions = scope.get("conditions") or []
    filtered_count = fetch_count_value(cursor, build_count_sql(scope, conditions)) if conditions else source_count
    condition_rows = []
    failing_condition = ""
    previous_count = source_count
    cumulative_conditions: list[str] = []
    for condition in conditions:
        cumulative_conditions.append(condition)
        cumulative_count = fetch_count_value(cursor, build_count_sql(scope, cumulative_conditions))
        row = {
            "condition": condition,
            "cumulative_row_count": format_count_value(cumulative_count),
        }
        condition_rows.append(row)
        if not failing_condition and previous_count is not None and previous_count > 0 and cumulative_count == 0:
            failing_condition = condition
        previous_count = cumulative_count
    return {
        "source_row_count": format_count_value(source_count),
        "filtered_row_count": format_count_value(filtered_count),
        "condition_diagnostics": condition_rows,
        "unsatisfied_condition": failing_condition,
    }


def reason_with_query_volume(reason: str, diagnostics: dict[str, Any]) -> str:
    source_count = str((diagnostics or {}).get("source_row_count") or "").strip()
    filtered_count = str((diagnostics or {}).get("filtered_row_count") or "").strip()
    unsatisfied = str((diagnostics or {}).get("unsatisfied_condition") or "").strip()
    skipped = str((diagnostics or {}).get("diagnostics_skipped") or "").strip()
    parts = []
    if source_count:
        parts.append(f"查询表SQL涉及数据量：{source_count}")
    if filtered_count:
        parts.append(f"过滤后数据量：{filtered_count}")
    if unsatisfied:
        parts.append(f"不满足条件：{unsatisfied}")
    if skipped:
        parts.append(skipped)
    if not parts:
        return reason
    return "；".join(parts + [reason])


def case_when_condition_from_metric_expression(expression: str) -> str:
    """提取度量表达式第一个 CASE 的 WHEN 条件，用于明细行过滤。

    只取第一个 THEN 之前的条件，避免把嵌套 CASE 的 THEN/ELSE 拼进条件里
    （如 `CASE WHEN PCI_FLAG=1 THEN COALESCE(QTY, CASE WHEN ... THEN 1 ...)`）。
    THEN 字面量为 0 的分支对指标没有贡献，不作为正例条件；其余分支
    （1、数值列或 CASE 表达式）命中即计入指标。
    """
    text = str(expression or "")
    matched = re.search(r"\bCASE\s+WHEN\b", text, flags=re.IGNORECASE)
    if not matched:
        return ""
    rest = text[matched.end():]
    then = re.search(r"\bTHEN\b", rest, flags=re.IGNORECASE)
    if not then:
        return ""
    condition = rest[: then.start()].strip()
    then_value = rest[then.end():].lstrip()
    if re.match(r"0(?:\s|,|\)|$)", then_value):
        return ""
    return normalize_sql_inline(condition)


def count_distinct_case_parts(expression: str) -> tuple[str, str]:
    """提取 COUNT(DISTINCT CASE WHEN 条件 THEN 去重键 END) 的条件和去重键。"""
    normalized = normalize_sql_inline(expression)
    aggregate_cast = re.match(
        r"(?is)^(?P<aggregate>.+\))\s*::\s*[A-Za-z_][A-Za-z0-9_$]*(?:\s*\(\s*\d+\s*(?:,\s*\d+\s*)?\))?\s*$",
        normalized,
    )
    if aggregate_cast:
        normalized = normalize_sql_inline(aggregate_cast.group("aggregate"))
    count_distinct = re.match(
        r"(?is)^COUNT\s*\(\s*DISTINCT\s+(?P<inner>.+?)\s*\)$",
        normalized,
    )
    if not count_distinct:
        return "", ""
    case_expression = re.match(
        r"(?is)^CASE\s+WHEN\s+(?P<condition>.+?)\s+THEN\s+(?P<key>.+?)(?:\s+ELSE\s+NULL)?\s+END$",
        normalize_sql_inline(count_distinct.group("inner")),
    )
    if not case_expression:
        return "", ""
    return (
        normalize_sql_inline(case_expression.group("condition")),
        normalize_sql_inline(case_expression.group("key")),
    )


def metric_distinct_keys(metric_expression: str) -> list[str]:
    """从度量表达式提取去重键，支持 `COUNT(DISTINCT ...) + COUNT(DISTINCT ...)` 加法组合。

    单个 `COUNT(DISTINCT CASE ... THEN 键 END)` 返回一个键；加法组合按 `+` 拆开后
    逐项解析，去掉空白与重复（保序）。非 COUNT(DISTINCT) 形态返回空列表。
    """
    expression = normalize_sql_inline(metric_expression)
    if not expression:
        return []
    terms = split_top_level_add_terms(expression)
    keys: list[str] = []
    seen: set[str] = set()
    for term in terms:
        _condition, key = count_distinct_case_parts(term)
        if not key:
            # 尝试纯 COUNT(DISTINCT 键) 形态
            normalized = normalize_sql_inline(term)
            aggregate_cast = re.match(
                r"(?is)^(?P<aggregate>.+\))\s*::\s*[A-Za-z_][A-Za-z0-9_$]*(?:\s*\(\s*\d+\s*(?:,\s*\d+\s*)?\))?\s*$",
                normalized,
            )
            if aggregate_cast:
                normalized = normalize_sql_inline(aggregate_cast.group("aggregate"))
            count_distinct = re.match(
                r"(?is)^COUNT\s*\(\s*DISTINCT\s+(?P<inner>.+?)\s*\)$",
                normalized,
            )
            if count_distinct:
                key = normalize_sql_inline(count_distinct.group("inner"))
        if not key:
            return []
        key_upper = key.upper()
        if key_upper not in seen:
            seen.add(key_upper)
            keys.append(key)
    return keys


def flag_conditions_from_case_condition(condition: str) -> list[dict[str, str]]:
    rows: list[dict[str, str]] = []
    for item in split_top_level_and_conditions(condition):
        match = re.match(
            r"""(?is)^\s*(?:(?P<qualifier>[A-Z_][A-Z0-9_]*)\.)?(?P<field>[A-Z_][A-Z0-9_]*FLAG)\s*=\s*(?P<expected>'(?:''|[^'])*'|[0-9]+)\s*$""",
            item.strip(),
        )
        if not match:
            continue
        rows.append(
            {
                "field": match.group("field").upper(),
                "qualifier": (match.group("qualifier") or "").upper(),
                "expected": normalize_sql_inline(match.group("expected")),
                "condition": normalize_sql_inline(item),
            }
        )
    return rows


def query_case_flag_diagnostics(cursor, sql: str, metric_column: str) -> dict[str, Any]:
    scope = count_sql_scope(sql)
    if not scope:
        return {}
    metric_expression, metric_expression_sql = metric_select_expression(sql, metric_column)
    if not metric_expression:
        return {}
    case_condition = case_when_condition_from_metric_expression(metric_expression)
    if not case_condition:
        return {}
    flag_conditions = flag_conditions_from_case_condition(case_condition)
    if not flag_conditions:
        return {}

    base_conditions = scope.get("conditions") or []
    filtered_count = fetch_count_value(cursor, build_count_sql(scope, base_conditions)) if base_conditions else fetch_count_value(cursor, build_count_sql(scope))
    combined_count = fetch_count_value(cursor, build_count_sql(scope, base_conditions + [case_condition]))
    rows = []
    for flag in flag_conditions:
        match_count = fetch_count_value(cursor, build_count_sql(scope, base_conditions + [flag["condition"]]))
        rows.append(
            {
                **flag,
                "match_count": format_count_value(match_count),
                "filtered_row_count": format_count_value(filtered_count),
            }
        )

    return {
        "metric_expression": metric_expression_sql or metric_expression,
        "metric_case_condition": case_condition,
        "metric_condition_match_count": format_count_value(combined_count),
        "metric_condition_filtered_row_count": format_count_value(filtered_count),
        "flag_condition_diagnostics": rows,
    }


def reason_with_case_flag_diagnostics(reason: str, diagnostics: dict[str, Any]) -> str:
    expression = str(diagnostics.get("metric_expression") or "").strip()
    flag_rows = diagnostics.get("flag_condition_diagnostics") or []
    if not expression or not flag_rows:
        return reason
    denominator = str(diagnostics.get("metric_condition_filtered_row_count") or "").strip()
    flag_parts = []
    for row in flag_rows:
        label = f"{row.get('field', '')}={row.get('expected', '')}".strip("=")
        count = str(row.get("match_count") or "").strip()
        value = f"{count}/{denominator}" if denominator else count
        flag_parts.append(f"{label} 命中 {value}")
    combined_count = str(diagnostics.get("metric_condition_match_count") or "").strip()
    if combined_count:
        combined_value = f"{combined_count}/{denominator}" if denominator else combined_count
        flag_parts.append(f"组合命中 {combined_value}")
    return "；".join([reason, f"指标表达式：{expression}", f"依赖Flag校验：{', '.join(flag_parts)}"])


def zero_diagnostics_from_rows(cursor, rows) -> dict[str, Any]:
    row_count = len(rows or [])
    metric_idx = metric_column_index(cursor.description)
    metric_column = metric_column_name(cursor.description, metric_idx)
    raw_values = [row[metric_idx] for row in rows or []]
    non_null_values = [value for value in raw_values if value is not None and str(value).strip() != ""]
    numeric_values = [number for number in (decimal_value(value) for value in non_null_values) if number is not None]
    zero_count = sum(1 for value in numeric_values if value == 0)
    positive_count = sum(1 for value in numeric_values if value > 0)
    negative_count = sum(1 for value in numeric_values if value < 0)
    total_value = sum(numeric_values, Decimal(0)) if numeric_values else None

    diagnostics = {
        "row_count": row_count,
        "metric_column": metric_column,
        "non_null_count": len(non_null_values),
        "numeric_count": len(numeric_values),
        "zero_count": zero_count,
        "positive_count": positive_count,
        "negative_count": negative_count,
        "total_value": format_value(total_value),
        "min_value": format_value(min(numeric_values)) if numeric_values else "",
        "max_value": format_value(max(numeric_values)) if numeric_values else "",
    }

    if row_count == 0:
        reason_type = "no_rows"
        reason = "当前层SQL未返回数据，统计区间或机构范围下查询表数据量为0"
    elif not non_null_values:
        reason_type = "all_null"
        reason = "当前层SQL返回数据，但指标值列为空；常见原因是统计区间或机构范围内查询表数据量为0"
    elif len(numeric_values) != len(non_null_values):
        reason_type = "non_numeric_zero"
        reason = "当前层结果为0，但指标值列存在非数值内容，无法进一步判断业务原因"
    elif row_count == 1 and numeric_values and numeric_values[0] == 0:
        reason_type = "single_zero"
        reason = f"指标值字段（{metric_column}）计算结果为0"
    elif positive_count > 0 and negative_count > 0 and total_value == 0:
        reason_type = "offset_zero"
        reason = "当前层SQL返回正负值抵消，汇总后为0"
    elif numeric_values and zero_count == len(numeric_values):
        reason_type = "all_zero"
        reason = "当前层SQL返回数据，指标值列均为0"
    elif row_count > 1 and total_value == 0:
        reason_type = "multi_row_sum_zero"
        reason = "当前层SQL返回多行，指标值汇总后为0"
    else:
        reason_type = "zero_value"
        reason = "当前层结果为0，SQL执行成功但无法进一步判断业务原因"

    return {
        "zero_reason_type": reason_type,
        "zero_reason": reason,
        "zero_diagnostics": diagnostics,
    }


def format_value(value: Any) -> str:
    if value is None:
        return ""
    if isinstance(value, Decimal):
        normalized = value.normalize()
        if normalized == normalized.to_integral():
            return str(normalized.quantize(Decimal(1)))
        return format(normalized, "f")
    return str(value)


def compare_value_key(value: Any) -> tuple[str, str]:
    text = str(value or "").strip()
    if not text:
        return ("empty", "")
    try:
        number = Decimal(text)
    except Exception:
        return ("text", text)
    normalized = number.normalize()
    if normalized == normalized.to_integral():
        return ("decimal", str(normalized.quantize(Decimal(1))))
    return ("decimal", format(normalized, "f"))


def layer_value_summary(layer_rows: dict[str, dict[str, Any]]) -> str:
    parts = []
    for layer in LAYER_NAMES:
        row = layer_rows.get(layer) or {}
        parts.append(f"{layer}={row.get('result_value', '')}")
    return ", ".join(parts)


def sql_identifier_name(value: str) -> str:
    return str(value or "").strip().strip('`"[]')


def parse_primary_table_reference(from_clause: str) -> dict[str, str] | None:
    text = str(from_clause or "").strip()
    identifier = r'(?:[`"]?[A-Z_@][A-Z0-9_@$#]*[`"]?)'
    match = re.match(
        rf"(?is)^FROM\s+(?P<table>{identifier}(?:\s*\.\s*{identifier})?)"
        rf"(?:\s+(?:AS\s+)?(?P<alias>[`\"]?[A-Z_][A-Z0-9_@$#]*[`\"]?))?",
        text,
    )
    if not match:
        return None
    table_ref = normalize_sql_inline(match.group("table")).replace(" .", ".").replace(". ", ".")
    alias = sql_identifier_name(match.group("alias") or "")
    if alias.upper() in SQL_JOIN_KEYWORDS:
        alias = ""
    table_name = sql_identifier_name(re.split(r"\s*\.\s*", table_ref)[-1]).upper()
    qualifier = alias or table_name
    return {
        "table_ref": table_ref,
        "table_name": table_name,
        "alias": alias,
        "qualifier": qualifier,
    }


def unwrap_derived_inner_select(from_clause: str) -> str | None:
    """从 `FROM ( <inner> ) ALIAS` 中取出内层 SELECT 文本；非派生表返回 None。"""
    text = str(from_clause or "").strip()
    match = re.match(r"(?is)^FROM\s*\(", text)
    if not match:
        return None
    open_index = text.find("(", match.start())
    if open_index == -1:
        return None
    depth = 0
    for index in range(open_index, len(text)):
        char = text[index]
        if char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
            if depth == 0:
                return text[open_index + 1 : index]
    return None


def parse_derived_primary_table(from_clause: str) -> dict[str, Any] | None:
    """穿透 `FROM (子查询)` 派生表，返回真实主表与内层聚合信息。

    返回结构：{
        "table": {...},            # 内层真实主表（parse_primary_table_reference 结果）
        "table_refs": [...],       # 内层 FROM/JOIN 全部表引用
        "from_clause": str,        # 内层 FROM 子句（真实主表起点）
        "conditions": [str],       # 内层 WHERE 条件
        "metric_expression": str,  # 内层度量表达式（如 COUNT(DISTINCT CASE ... END)+...）
        "metric_condition": str,   # 内层度量命中条件
    }
    仅支持「单层派生表包裹一个物理表聚合 SELECT」的形态；多层嵌套/UNION 返回 None。
    """
    inner = unwrap_derived_inner_select(from_clause)
    if not inner:
        return None
    inner_scope = count_sql_scope(inner)
    if not inner_scope:
        return None
    inner_from = inner_scope.get("from_clause") or ""
    if re.match(r"(?is)^FROM\s*\(", inner_from.strip()):
        # 内层仍是派生表（多层嵌套 / UNION），暂不支持。
        return None
    table = parse_primary_table_reference(inner_from)
    if not table:
        return None
    table_refs = parse_table_references(inner_from)
    metric_expression, _metric_item = metric_select_expression(inner, "")
    metric_condition = metric_positive_condition(inner)
    return {
        "table": table,
        "table_refs": table_refs,
        "from_clause": inner_from,
        "conditions": list(inner_scope.get("conditions") or []),
        "metric_expression": metric_expression,
        "metric_condition": metric_condition,
    }


def parse_table_references(from_clause: str) -> list[dict[str, str]]:
    primary = parse_primary_table_reference(from_clause)
    references: list[dict[str, str]] = []
    if primary:
        references.append(primary)
    text = str(from_clause or "")
    identifier = r'(?:[`"]?[A-Z_@][A-Z0-9_@$#]*[`"]?)'
    pattern = re.compile(
        rf"(?is)\bJOIN\s+(?P<table>{identifier}(?:\s*\.\s*{identifier})?)"
        rf"(?:\s+(?:AS\s+)?(?P<alias>[`\"]?[A-Z_][A-Z0-9_@$#]*[`\"]?))?"
    )
    seen = {(item.get("qualifier") or "").upper() for item in references}
    for match in pattern.finditer(text):
        table_ref = normalize_sql_inline(match.group("table")).replace(" .", ".").replace(". ", ".")
        alias = sql_identifier_name(match.group("alias") or "")
        if alias.upper() in SQL_JOIN_KEYWORDS:
            alias = ""
        table_name = sql_identifier_name(re.split(r"\s*\.\s*", table_ref)[-1]).upper()
        qualifier = alias or table_name
        if qualifier.upper() in seen:
            continue
        seen.add(qualifier.upper())
        references.append(
            {
                "table_ref": table_ref,
                "table_name": table_name,
                "alias": alias,
                "qualifier": qualifier,
            }
        )
    return references


def normalize_available_columns(available_columns: dict[str, Any] | None) -> dict[str, set[str]]:
    normalized: dict[str, set[str]] = {}
    for qualifier, columns in (available_columns or {}).items():
        key = str(qualifier or "").upper()
        if not key:
            continue
        normalized[key] = {str(column or "").upper() for column in columns or [] if str(column or "").strip()}
    return normalized


def strip_sql_literals(sql: str) -> str:
    text = re.sub(r"(?is)'(?:''|[^'])*'", " ", str(sql or ""))
    text = re.sub(r'(?is)"(?:""|[^"])*"', " ", text)
    return text


def extract_qualified_column_refs(sql: str, valid_qualifiers: set[str] | None = None) -> list[tuple[str, str]]:
    refs: list[tuple[str, str]] = []
    seen: set[tuple[str, str]] = set()
    valid = {item.upper() for item in (valid_qualifiers or set())}
    for match in re.finditer(r"\b([A-Z_][A-Z0-9_$#]*)\s*\.\s*([A-Z_][A-Z0-9_$#]*)\b", strip_sql_literals(sql), re.IGNORECASE):
        qualifier = sql_identifier_name(match.group(1)).upper()
        field = sql_identifier_name(match.group(2)).upper()
        if valid and qualifier not in valid:
            continue
        key = (qualifier, field)
        if key not in seen:
            seen.add(key)
            refs.append(key)
    return refs


def is_drilldown_time_field(field: str) -> bool:
    name = str(field or "").upper()
    return (
        name in DWS_DRILLDOWN_TIME_COLUMNS
        or name.endswith("_TIME")
        or name.endswith("_DATE")
        or name.endswith("_AT")
        or name.endswith("_DT")
        or name == "TIME_KEY"
    )


def field_available(available_columns: dict[str, set[str]], qualifier: str, field: str, require_metadata: bool = False) -> bool:
    qualifier_key = str(qualifier or "").upper()
    field_key = str(field or "").upper()
    if not qualifier_key or not field_key:
        return False
    if qualifier_key not in available_columns:
        return not require_metadata
    return field_key in available_columns[qualifier_key]


def drilldown_field_alias(qualifier: str, field: str, primary_qualifier: str) -> str:
    qualifier_key = str(qualifier or "").lower()
    field_key = str(field or "").lower()
    alias = field_key if qualifier_key.upper() == str(primary_qualifier or "").upper() else f"{qualifier_key}__{field_key}"
    alias = re.sub(r"[^a-z0-9_]+", "_", alias).strip("_")
    return alias or "detail_field"


def append_drilldown_field(
    fields: list[dict[str, str]],
    seen: set[tuple[str, str]],
    qualifier: str,
    field: str,
    *,
    primary_qualifier: str,
    available_columns: dict[str, set[str]],
    require_metadata: bool = False,
    reason: str = "",
) -> None:
    qualifier_key = str(qualifier or "").upper()
    field_key = str(field or "").upper()
    if (qualifier_key, field_key) in seen:
        return
    # 删除标记仅用于 SQL 过滤，不作为下钻业务明细展示；同时覆盖
    # XXX_IS_DEL 这类扩展删除标记字段。
    if field_key in DWS_DRILLDOWN_EXCLUDED_COLUMNS or field_key == "IS_DEL" or field_key.endswith("_IS_DEL"):
        return
    if not field_available(available_columns, qualifier_key, field_key, require_metadata=require_metadata):
        return
    seen.add((qualifier_key, field_key))
    fields.append(
        {
            "qualifier": qualifier_key,
            "field": field_key,
            "alias": drilldown_field_alias(qualifier_key, field_key, primary_qualifier),
            "reason": reason,
        }
    )


def aggregate_inner_expression(function_name: str, expression: str) -> str:
    match = re.match(rf"(?is)^\s*{function_name}\s*\(\s*(?P<inner>.+)\s*\)\s*$", str(expression or "").strip())
    return normalize_sql_inline(match.group("inner")) if match else ""


def detail_metric_expression(metric_expression: str) -> tuple[str, str]:
    expression = normalize_sql_inline(metric_expression)
    if not expression:
        return "1", ""
    _case_condition, case_distinct_key = count_distinct_case_parts(expression)
    if case_distinct_key:
        return "1", case_distinct_key
    # PostgreSQL permits casts on the aggregate result, for example
    # COUNT(DISTINCT CASE ... END)::NUMERIC(19,0).  The cast belongs to the
    # aggregate value, not to the DISTINCT key used by the detail query.
    aggregate_cast = re.match(
        r"(?is)^(?P<aggregate>.+\))\s*::\s*[A-Za-z_][A-Za-z0-9_$]*(?:\s*\(\s*\d+\s*(?:,\s*\d+\s*)?\))?\s*$",
        expression,
    )
    if aggregate_cast:
        expression = normalize_sql_inline(aggregate_cast.group("aggregate"))
    count_distinct = re.match(r"(?is)^COUNT\s*\(\s*DISTINCT\s+(?P<inner>.+?)\s*\)$", expression)
    if count_distinct:
        return "1", normalize_sql_inline(count_distinct.group("inner"))
    if re.match(r"(?is)^COUNT\s*\(\s*\*\s*\)$", expression):
        return "1", ""
    sum_inner = aggregate_inner_expression("SUM", expression)
    if sum_inner:
        return sum_inner, ""
    max_inner = aggregate_inner_expression("MAX", expression)
    if max_inner:
        return max_inner, ""
    min_inner = aggregate_inner_expression("MIN", expression)
    if min_inner:
        return min_inner, ""
    if re.search(r"(?i)\b(SUM|COUNT|AVG|MIN|MAX)\s*\(", expression):
        return "1", ""
    return expression, ""


def referenced_drilldown_fields(
    scope: dict[str, Any],
    metric_expression: str,
    metric_condition: str,
    qualifiers: set[str],
) -> list[tuple[str, str]]:
    refs: list[tuple[str, str]] = []
    seen: set[tuple[str, str]] = set()
    fragments = [
        scope.get("from_clause") or "",
        scope.get("where_clause") or "",
        metric_expression,
        metric_condition,
    ]
    for fragment in fragments:
        for qualifier, field in extract_qualified_column_refs(fragment, valid_qualifiers=qualifiers):
            key = (qualifier, field)
            if key not in seen:
                seen.add(key)
                refs.append(key)
    return refs


def drilldown_select_fields(
    table_refs: list[dict[str, str]],
    primary_qualifier: str,
    scope: dict[str, Any],
    metric_expression: str,
    metric_condition: str,
    distinct_expression: str,
    available_columns: dict[str, Any] | None = None,
) -> list[dict[str, str]]:
    available = normalize_available_columns(available_columns)
    qualifiers = [(item.get("qualifier") or "").upper() for item in table_refs if item.get("qualifier")]
    qualifier_set = set(qualifiers)
    fields: list[dict[str, str]] = []
    seen: set[tuple[str, str]] = set()

    # 这些字段来自当前 DWS SQL 已使用的物理表，不引入未证明的一对多关联。
    # 患者姓名等字段按业务要求原样返回；调用方负责在受授权的数据环境中使用。
    for qualifier in qualifiers:
        for field in DWS_DRILLDOWN_PATIENT_COLUMNS:
            append_drilldown_field(
                fields, seen, qualifier, field,
                primary_qualifier=primary_qualifier, available_columns=available,
                require_metadata=True, reason="patient",
            )
    for qualifier in qualifiers:
        for field in DWS_DRILLDOWN_ENCOUNTER_COLUMNS:
            append_drilldown_field(
                fields, seen, qualifier, field,
                primary_qualifier=primary_qualifier, available_columns=available,
                require_metadata=True, reason="encounter",
            )
    for qualifier in qualifiers:
        for field in DWS_DRILLDOWN_KEY_COLUMNS:
            append_drilldown_field(
                fields,
                seen,
                qualifier,
                field,
                primary_qualifier=primary_qualifier,
                available_columns=available,
                require_metadata=True,
                reason="key",
            )
    for qualifier in qualifiers:
        for field in DWS_DRILLDOWN_TIME_COLUMNS:
            append_drilldown_field(
                fields,
                seen,
                qualifier,
                field,
                primary_qualifier=primary_qualifier,
                available_columns=available,
                require_metadata=True,
                reason="time",
            )
    for qualifier in qualifiers:
        for field in DWS_DRILLDOWN_CONTEXT_COLUMNS:
            append_drilldown_field(
                fields,
                seen,
                qualifier,
                field,
                primary_qualifier=primary_qualifier,
                available_columns=available,
                require_metadata=True,
                reason="context",
            )
    for qualifier in qualifiers:
        for field in DWS_DRILLDOWN_BUSINESS_COLUMNS:
            append_drilldown_field(
                fields, seen, qualifier, field,
                primary_qualifier=primary_qualifier, available_columns=available,
                require_metadata=True, reason="business",
            )

    for qualifier, field in referenced_drilldown_fields(scope, metric_expression, metric_condition, qualifier_set):
        reason = "time" if is_drilldown_time_field(field) else "caliber"
        append_drilldown_field(
            fields,
            seen,
            qualifier,
            field,
            primary_qualifier=primary_qualifier,
            available_columns=available,
            require_metadata=False,
            reason=reason,
        )
    for qualifier, field in extract_qualified_column_refs(distinct_expression, valid_qualifiers=qualifier_set):
        append_drilldown_field(
            fields,
            seen,
            qualifier,
            field,
            primary_qualifier=primary_qualifier,
            available_columns=available,
            require_metadata=False,
            reason="distinct_key",
        )
    # 同名字段可能同时来自业务主表和就诊等关联表。展示时优先使用业务主表；
    # 主表缺失时，若原 SQL 已关联门诊就诊表，则优先使用
    # DWS_OUTP_ENCOUNTER_D，避免 person_id、age 等重复列。
    table_names = {
        str(item.get("qualifier") or "").upper(): str(item.get("table_name") or "").upper()
        for item in table_refs
    }

    def source_priority(item: dict[str, str]) -> int:
        qualifier = str(item.get("qualifier") or "").upper()
        if qualifier == str(primary_qualifier or "").upper():
            return 0
        if table_names.get(qualifier) == "DWS_OUTP_ENCOUNTER_D":
            return 1
        return 2

    preferred: dict[str, tuple[int, int]] = {}
    for index, item in enumerate(fields):
        field_name = str(item.get("field") or "").upper()
        candidate = (source_priority(item), index)
        if field_name not in preferred or candidate < preferred[field_name]:
            preferred[field_name] = candidate
    return [
        item for index, item in enumerate(fields)
        if preferred.get(str(item.get("field") or "").upper()) == (source_priority(item), index)
    ]


def infer_dws_drilldown_grain(
    distinct_expression: str,
    primary_qualifier: str,
    selected_fields: list[dict[str, str]],
) -> dict[str, str]:
    """明确下钻行的业务粒度，供前端展示和回算校验使用。

    明细不再做 SQL 去重：指标去重键在 DWS 表一条键一行（代理键不重复），
    有去重键时也按来源记录展示，去重键仅保留在 expression 里供回算使用。
    """
    if distinct_expression:
        return {"type": "source_row", "expression": distinct_expression, "label": "按来源记录一行"}
    primary_fields = {
        str(item.get("field") or "").upper()
        for item in selected_fields
        if str(item.get("qualifier") or "").upper() == str(primary_qualifier or "").upper()
    }
    for field in DWS_DRILLDOWN_KEY_COLUMNS:
        if field in primary_fields:
            return {"type": "business_key", "expression": field, "label": f"按 {field} 业务记录一行"}
    return {"type": "source_row", "expression": "", "label": "按来源记录一行"}


def dws_drilldown_reconciliation(
    metric_rows: list[dict[str, Any]],
    drilldown_rows: list[dict[str, Any]],
    drilldown: dict[str, Any],
    *,
    limited: bool,
) -> dict[str, str]:
    """比较原 DWS 指标值和明细贡献值；截断明细不作错误判定。"""
    expected = None
    for row in metric_rows or []:
        for column in METRIC_COLUMNS:
            if column in row:
                value = decimal_value(row.get(column))
                if value is not None:
                    expected = value if expected is None else expected + value
                break
    if expected is None:
        return {"status": "unavailable", "message": "原DWS指标结果未返回可识别数值，无法回算"}
    if limited:
        return {"status": "partial", "expected": format_value(expected), "message": "明细已限行，未执行完整回算"}
    if drilldown.get("use_raw_rows") and drilldown.get("raw_row_keys"):
        # 分组汇总口径（COUNT(DISTINCT) 及加法组合）：明细是原始行（不去重），
        # 按去重键列在结果集中去重后行数与 DWS 指标值比对。
        key_aliases = [str(field.get("alias") or field.get("field") or "").lower() for field in drilldown["raw_row_keys"]]
        seen: set[tuple[str, ...]] = set()
        for row in drilldown_rows or []:
            key = tuple(str(row.get(alias, "") or "") for alias in key_aliases)
            seen.add(key)
        actual = Decimal(len(seen))
    elif drilldown.get("use_raw_rows"):
        # 分组汇总口径（COUNT(*) / COUNT(字段) 非去重计数）：明细行数即指标值。
        actual = Decimal(len(drilldown_rows or []))
    elif drilldown.get("distinct_expression"):
        # 明细不做 SQL 去重：指标去重键在 DWS 表一条键一行（代理键不重复），
        # 明细行数即指标值，不再向用户数据集额外暴露去重键辅助列。
        actual = Decimal(len(drilldown_rows or []))
    else:
        if not any("drilldown_metric_value" in row for row in drilldown_rows or []):
            return {"status": "unavailable", "expected": format_value(expected), "message": "下钻明细未返回贡献值字段，无法回算"}
        actual = sum((decimal_value(row.get("drilldown_metric_value")) or Decimal(0) for row in drilldown_rows or []), Decimal(0))
    status = "matched" if actual == expected else "mismatch"
    return {
        "status": status,
        "expected": format_value(expected),
        "actual": format_value(actual),
        "message": "明细贡献值与DWS指标结果一致" if status == "matched" else "明细贡献值与DWS指标结果不一致，请核对粒度或JOIN关系",
    }


def has_available_or_referenced_column(
    qualifier: str,
    field: str,
    available_columns: dict[str, Any] | None,
    referenced_fields: list[tuple[str, str]],
) -> bool:
    available = normalize_available_columns(available_columns)
    qualifier_key = str(qualifier or "").upper()
    field_key = str(field or "").upper()
    if qualifier_key in available:
        return field_key in available[qualifier_key]
    return (qualifier_key, field_key) in {(item[0].upper(), item[1].upper()) for item in referenced_fields}


def existing_dim_alias(table_refs: list[dict[str, str]], table_name: str) -> str:
    target = str(table_name or "").upper()
    for item in table_refs or []:
        if str(item.get("table_name") or "").upper() == target:
            return str(item.get("qualifier") or "").upper()
    return ""


def dim_table_ref(primary_table_ref: str, dim_table_name: str) -> str:
    schema_name, _table_name = table_schema_and_name(primary_table_ref)
    table_name = str(dim_table_name or "").upper()
    return f"{schema_name}.{table_name}" if schema_name else table_name


def dws_drilldown_hospital_join(
    table_refs: list[dict[str, str]],
    primary_table: dict[str, str],
    scope: dict[str, Any],
    metric_expression: str,
    metric_condition: str,
    available_columns: dict[str, Any] | None,
) -> dict[str, str]:
    existing_alias = existing_dim_alias(table_refs, "DIM_HOSPITAL")
    if existing_alias:
        return {
            "alias": existing_alias,
            "join_sql": "",
            "select_sql": f"{existing_alias}.HOSPITAL_NAME AS hospital_name",
        }
    primary_qualifier = str(primary_table.get("qualifier") or "").upper()
    referenced = referenced_drilldown_fields(scope, metric_expression, metric_condition, {primary_qualifier})
    if not has_available_or_referenced_column(primary_qualifier, "HOSPITAL_KEY", available_columns, referenced):
        return {}
    alias = DWS_DRILLDOWN_HOSPITAL_ALIAS
    return {
        "alias": alias,
        "join_sql": (
            f"LEFT JOIN {dim_table_ref(primary_table.get('table_ref') or '', 'DIM_HOSPITAL')} {alias}\n"
            f"  ON {primary_qualifier}.HOSPITAL_KEY = {alias}.HOSPITAL_KEY"
        ),
        "select_sql": f"{alias}.HOSPITAL_NAME AS hospital_name",
    }


def dws_drilldown_dept_join(
    table_refs: list[dict[str, str]],
    primary_table: dict[str, str],
    scope: dict[str, Any],
    metric_expression: str,
    metric_condition: str,
    available_columns: dict[str, Any] | None,
) -> dict[str, str]:
    existing_alias = existing_dim_alias(table_refs, "DIM_DEPT")
    if existing_alias:
        return {
            "alias": existing_alias,
            "join_sql": "",
            "select_sql": f"{existing_alias}.SOURCE_DEPT_NO AS dept_no",
        }
    primary_qualifier = str(primary_table.get("qualifier") or "").upper()
    qualifiers = [
        str(item.get("qualifier") or "").upper()
        for item in table_refs
        if str(item.get("qualifier") or "").strip()
    ]
    ordered_qualifiers = [primary_qualifier, *(item for item in qualifiers if item != primary_qualifier)]
    referenced = referenced_drilldown_fields(
        scope,
        metric_expression,
        metric_condition,
        set(ordered_qualifiers),
    )
    dept_source: tuple[str, str] | None = None
    # 优先使用标准 DEPT_KEY；住院诊断等业务表没有科室键时，再使用已关联
    # 就诊表上的当前/出院/入院科室键，不额外引入无法证明的一对多业务表。
    for field in ("DEPT_KEY", "CURRENT_DEPT_KEY", "DISCHARGE_DEPT_KEY", "ADMISSION_DEPT_KEY"):
        for qualifier in ordered_qualifiers:
            if has_available_or_referenced_column(qualifier, field, available_columns, referenced):
                dept_source = (qualifier, field)
                break
        if dept_source:
            break
    if not dept_source:
        return {}
    dept_qualifier, dept_field = dept_source
    alias = DWS_DRILLDOWN_DEPT_ALIAS
    return {
        "alias": alias,
        "join_sql": (
            f"LEFT JOIN {dim_table_ref(primary_table.get('table_ref') or '', 'DIM_DEPT')} {alias}\n"
            f"  ON {dept_qualifier}.{dept_field} = {alias}.DEPT_KEY"
        ),
        "select_sql": f"{alias}.SOURCE_DEPT_NO AS dept_no",
    }


def dws_drilldown_encounter_type_join(
    table_refs: list[dict[str, str]],
    primary_table: dict[str, str],
    scope: dict[str, Any],
    metric_expression: str,
    metric_condition: str,
    available_columns: dict[str, Any] | None,
) -> dict[str, str]:
    """将明细的就诊类型编码转换为维表中的中文名称。"""
    existing_alias = existing_dim_alias(table_refs, "DIM_ENCOUNTER_TYPE")
    if existing_alias:
        return {
            "alias": existing_alias,
            "join_sql": "",
            "select_sql": f"{existing_alias}.ENCOUNTER_TYPE_NAME AS encounter_type_name",
        }
    primary_qualifier = str(primary_table.get("qualifier") or "").upper()
    referenced = referenced_drilldown_fields(scope, metric_expression, metric_condition, {primary_qualifier})
    if not has_available_or_referenced_column(primary_qualifier, "ENCOUNTER_TYPE_CODE", available_columns, referenced):
        return {}
    alias = DWS_DRILLDOWN_ENCOUNTER_TYPE_ALIAS
    return {
        "alias": alias,
        "join_sql": (
            f"LEFT JOIN {dim_table_ref(primary_table.get('table_ref') or '', 'DIM_ENCOUNTER_TYPE')} {alias}\n"
            f"  ON {primary_qualifier}.ENCOUNTER_TYPE_CODE = {alias}.ENCOUNTER_TYPE_CODE"
        ),
        "select_sql": f"{alias}.ENCOUNTER_TYPE_NAME AS encounter_type_name",
    }


# 患者姓名优先级（大神 2026-11-05 定）：record_d 兜底 JOIN **优先**于参与表自带姓名列——
# 参与下钻的表已有姓名列时也统一走 record_d JOIN 取姓名（口径一致），
# 仅当 record JOIN 无法生成（就诊域不可判定/缺 ENCOUNTER_ID）时，
# 才退回使用参与表自带的姓名列。
# 「优先」是 COALESCE 语义，不是替换：record_d 表可能存在但无数据，
# 若剔除参与表自带姓名列，姓名会从有值变成 NULL。正确做法是 record 姓名为空时回落参与表姓名。
#
# 备用表名按版本区分（大神 2026-11-05 / 11-06 指定，**不核对表是否存在**，直接按下表取）：
# - 新版（2612 发版）：住院 DWS_OD_INP_RECORD_D / 门诊 DWS_OD_OUTP_RECORD_D
# - 老版本：住院 DWS_INP_ENCOUNTER_D / 门诊 DWS_OUTP_REGISTER_MAIN_D
# 用哪个版本由环境配置 `record_table_version` 声明（"new" / "old"），
# 不在运行时探测表是否存在 —— 表名以配置为准，表结构以各院实际为准。
# 关联键统一 ENCOUNTER_ID + CAST(HOSP_SCOPE_SOID) + IS_DEL=0（与平台脚本自身口径一致）。
# 门诊挂号主表主键含 UN_REGISTER_PERSON_FLAG（退号标志），同一就诊可能有退号/未退号两行，
# 需带上该条件避免明细行数翻倍。
DWS_DRILLDOWN_RECORD_ALIAS = "DRILLDOWN_DIM_RECORD"
DWS_DRILLDOWN_INP_RECORD_TABLES = ("DWS_OD_INP_RECORD_D", "DWS_INP_ENCOUNTER_D")
DWS_DRILLDOWN_OUTP_RECORD_TABLES = ("DWS_OD_OUTP_RECORD_D", "DWS_OUTP_REGISTER_MAIN_D")
# 版本 → 备用表名。大神指定的四个表，按环境配置的版本直接取，不做存在性核对。
DWS_DRILLDOWN_RECORD_TABLES_BY_VERSION = {
    "new": {
        "inpatient": "DWS_OD_INP_RECORD_D",
        "outpatient": "DWS_OD_OUTP_RECORD_D",
    },
    "old": {
        "inpatient": "DWS_INP_ENCOUNTER_D",
        "outpatient": "DWS_OUTP_REGISTER_MAIN_D",
    },
}
DWS_DRILLDOWN_RECORD_NAME_COLUMNS = ("PATIENT_NAME", "FULL_NAME", "PERSON_NAME", "NAME")
DWS_DRILLDOWN_NAME_FIELDS = {"PATIENT_NAME", "FULL_NAME", "PERSON_NAME", "NAME"}
# 门诊挂号主表带此列时，关联条件要带上它（主键含退号标志，不加会一行变两行）。
DWS_DRILLDOWN_UNREGISTER_FLAG_COLUMN = "UN_REGISTER_PERSON_FLAG"


def dws_drilldown_record_domain(table_refs: list[dict[str, str]], primary_table: dict[str, str]) -> str:
    """按表名前缀判定就诊域：inpatient / outpatient / 空串（无法判定）。

    WiNEX DWS 分层按就诊域拆表：DWS_INP_* 住院、DWS_OUTP_* 门诊；
    主表前缀优先，主表不带前缀时再看参与 JOIN 的表。
    """
    names = [str(primary_table.get("table_name") or "")]
    names.extend(str(item.get("table_name") or "") for item in table_refs or [])
    names = [re.sub(r"[^A-Z0-9_]", "", name.upper()) for name in names]

    def domain_of(name: str) -> str:
        if "_OUTP_" in name or name.startswith("DWS_OUTP"):
            return "outpatient"
        if "_INP_" in name or name.startswith("DWS_INP"):
            return "inpatient"
        return ""

    for name in names:
        domain = domain_of(name)
        if domain:
            return domain
    return ""


def dws_drilldown_record_join_plan(
    table_refs: list[dict[str, str]],
    primary_table: dict[str, str],
    selected_fields: list[dict[str, str]],
    record_version: str = "",
) -> tuple[str, ...]:
    """需要通过备用表取患者姓名时返回备用表名序列，否则返回空元组。

    优先级（大神 2026-11-05 定）：备用表 JOIN 优先于参与表自带姓名列——
    即使参与表已有姓名列，只要就诊域可判定就尝试备用表，由调用方在
    JOIN 成功生成后剔除参与表的姓名列，保证姓名口径统一来自备用表；
    仅当 JOIN 无法生成（缺就诊标识）时才保留参与表姓名列。
    就诊域无法判定（如表名既不带 INP 也不带 OUTP）时跳过。

    record_version 指定时（"new" / "old"），直接返回该版本对应的备用表，
    **不核对表是否存在**（大神 2026-11-06 指示）；未指定时返回全部候选，
    由调用方按元数据择优。
    """
    domain = dws_drilldown_record_domain(table_refs, primary_table)
    if not domain:
        return ()
    version = str(record_version or "").strip().lower()
    if version:
        table = (DWS_DRILLDOWN_RECORD_TABLES_BY_VERSION.get(version) or {}).get(domain)
        return (table,) if table else ()
    if domain == "outpatient":
        return DWS_DRILLDOWN_OUTP_RECORD_TABLES
    return DWS_DRILLDOWN_INP_RECORD_TABLES


def dws_drilldown_patient_record_join(
    table_refs: list[dict[str, str]],
    primary_table: dict[str, str],
    core_fields: list[dict[str, str]],
    available_columns: dict[str, Any] | None,
    extra_table_columns: dict[str, Any] | None,
    record_version: str = "",
) -> dict[str, Any]:
    """按就诊域 LEFT JOIN 住院/门诊备用表，补患者姓名列。

    表名由 record_version 决定（"new" / "old"），**不核对表是否存在**；
    record_version 为空时退回元数据择优（表存在且带姓名列才 JOIN）。
    姓名列取 PATIENT_NAME/FULL_NAME/PERSON_NAME/NAME 中第一个，
    关联源必须有 ENCOUNTER_ID；否则返回空 dict，不生成 JOIN。

    姓名取值为 COALESCE 语义：备用表姓名优先，备用表无数据时回落参与表自带姓名列
    （备用表可能存在但无数据，若剔除参与表姓名列，姓名会由有值变成 NULL）。
    native_name_field 返回参与表自带姓名列，由调用方拼成
    COALESCE(备用表姓名, 参与表姓名)。
    """
    candidates = dws_drilldown_record_join_plan(
        table_refs, primary_table, core_fields, record_version
    )
    if not candidates:
        return {}
    available = normalize_available_columns(available_columns)
    extra = extra_table_columns or {}
    record_table = ""
    record_columns: set[str] = set()
    for candidate in candidates:
        columns = {
            str(column or "").upper()
            for column in extra.get(candidate) or []
            if str(column or "").strip()
        }
        # 指定版本时按表名直接用，不核对存在性；姓名列缺失时退回候选序列择优。
        if columns and any(column in columns for column in DWS_DRILLDOWN_RECORD_NAME_COLUMNS):
            record_table = candidate
            record_columns = columns
            break
    if not record_table:
        # 指定版本时按表名直接用，不核对表是否存在（大神 2026-11-06 指示）。
        # 姓名列按各院表结构的实际列名取：四个备用表的患者姓名列都叫 full_name
        # （门诊挂号主表 DDL 注释为「患者姓名」），无元数据时也用 full_name。
        version_tables = DWS_DRILLDOWN_RECORD_TABLES_BY_VERSION.get(
            str(record_version or "").strip().lower()
        ) or {}
        domain = dws_drilldown_record_domain(table_refs, primary_table)
        record_table = version_tables.get(domain, "")
        if not record_table:
            return {}
        record_columns = {
            "FULL_NAME",
            # 关联键列：四张备用表都有 HOSP_SCOPE_SOID / IS_DEL；
            # 门诊挂号主表额外有退号标志（主键含它，不加会一行变两行）。
            "HOSP_SCOPE_SOID",
            "IS_DEL",
        }
        if record_table == DWS_DRILLDOWN_RECORD_TABLES_BY_VERSION["old"]["outpatient"]:
            record_columns.add(DWS_DRILLDOWN_UNREGISTER_FLAG_COLUMN)
    name_column = next(
        (column for column in DWS_DRILLDOWN_RECORD_NAME_COLUMNS if column in record_columns),
        "FULL_NAME",
    )
    primary_qualifier = str(primary_table.get("qualifier") or "").upper()
    qualifiers_with_encounter = [q for q, cols in available.items() if "ENCOUNTER_ID" in cols]
    source_qualifier = ""
    if primary_qualifier in qualifiers_with_encounter:
        source_qualifier = primary_qualifier
    else:
        # 主表没有就诊标识时，用原 SQL 已关联的就诊表（*_ENCOUNTER_D）。
        table_names = {
            str(item.get("qualifier") or "").upper(): str(item.get("table_name") or "").upper()
            for item in table_refs
        }
        for qualifier in qualifiers_with_encounter:
            if "_ENCOUNTER_D" in table_names.get(qualifier, ""):
                source_qualifier = qualifier
                break
        if not source_qualifier and qualifiers_with_encounter:
            source_qualifier = qualifiers_with_encounter[0]
    if not source_qualifier:
        return {}
    # 主表就是本次要 JOIN 的那张 record 表时，再 JOIN 一次是自关联，
    # 既无意义也可能因一表多行放大明细行数；此时直接用主表自身姓名列。
    # 注意只比对「本次选中的」record 表：老版主表（dws_inp_record_d，无姓名列）
    # JOIN 新版备用表（dws_od_inp_record_d，有姓名列）是正当场景，不能跳过。
    source_table_name = ""
    for item in table_refs:
        if str(item.get("qualifier") or "").upper() == source_qualifier:
            source_table_name = str(item.get("table_name") or "").upper()
            break
    if source_table_name == record_table:
        return {}
    alias = DWS_DRILLDOWN_RECORD_ALIAS
    conditions = [f"{source_qualifier}.ENCOUNTER_ID = {alias}.ENCOUNTER_ID"]
    if "HOSP_SCOPE_SOID" in record_columns and "HOSP_SCOPE_SOID" in available.get(source_qualifier, set()):
        # 平台脚本同表关联惯例：HOSP_SCOPE_SOID 双侧 CAST 后比对（多院区隔离键）。
        conditions.append(
            f"CAST({source_qualifier}.HOSP_SCOPE_SOID AS varchar) = CAST({alias}.HOSP_SCOPE_SOID AS varchar)"
        )
    if "IS_DEL" in record_columns:
        conditions.append(f"{alias}.IS_DEL = 0")
    if (
        DWS_DRILLDOWN_UNREGISTER_FLAG_COLUMN in record_columns
        or record_table == DWS_DRILLDOWN_RECORD_TABLES_BY_VERSION["old"]["outpatient"]
    ):
        # 门诊挂号主表主键含退号标志：同一就诊可能同时有"未退号/已退号"两行，
        # 不加此条件会让明细行数翻倍、回算校验对不上。取未退号（0）的那行。
        conditions.append(f"{alias}.{DWS_DRILLDOWN_UNREGISTER_FLAG_COLUMN} = 0")
    # 参与表自带的姓名列：record 姓名优先，但它无数据时要能回落。
    # 优先取主表上的姓名列；主表没有时取任一参与表的姓名列。
    native_name_field = ""
    for field in core_fields:
        if str(field.get("field") or "").upper() not in DWS_DRILLDOWN_NAME_FIELDS:
            continue
        qualifier = str(field.get("qualifier") or "").upper()
        if qualifier == primary_qualifier:
            native_name_field = f"{qualifier}.{field.get('field')}"
            break
        if not native_name_field:
            native_name_field = f"{qualifier}.{field.get('field')}"
    if native_name_field:
        select_sql = (
            f"COALESCE({alias}.{name_column}, {native_name_field}) AS patient_name"
        )
    else:
        select_sql = f"{alias}.{name_column} AS patient_name"
    return {
        "alias": alias,
        "record_table": record_table,
        "name_column": name_column,
        "native_name_field": native_name_field,
        "join_sql": (
            f"LEFT JOIN {dim_table_ref(primary_table.get('table_ref') or '', record_table)} {alias}\n"
            f"  ON " + "\n      AND ".join(conditions)
        ),
        "select_sql": select_sql,
    }


def nested_case_positive_condition(expression: str) -> str:
    match = re.search(
        r"(?is)\bCOALESCE\s*\(\s*CASE\s+WHEN\s+(?P<condition>.+?)\s+THEN\s+1\s+WHEN\s+.+?\s+THEN\s+0\s+ELSE\s+NULL\s+END\s*,\s*0\s*\)\s*=\s*1\b",
        str(expression or ""),
    )
    return normalize_sql_inline(match.group("condition")) if match else ""


_AGGREGATE_FLAG_CONDITION_PATTERN = re.compile(
    r"(?is)\b(?:MAX|MIN)\s*\(\s*(COALESCE\s*\(\s*(?:[A-Za-z_][\w$]*\.)?[A-Za-z_][\w$]*_FLAG\s*,\s*0\s*\))\s*\)"
)


def relax_aggregate_flag_condition(condition: str) -> str:
    """把明细层无法使用的 MAX/MIN(COALESCE(*_FLAG, 0)) 展开成行级条件。

    度量 SQL 常在「按就诊去重」的子查询上再做 MAX(flag)，下钻明细已经 JOIN
    这个去重子查询且列名保持 *_FLAG，明细行直接判断 flag 即可；聚合函数留在
    WHERE 会被数据库/平台拒绝。只展开 *_FLAG，其它聚合条件保持原样。
    """
    return _AGGREGATE_FLAG_CONDITION_PATTERN.sub(lambda matched: matched.group(1), str(condition or ""))


def metric_positive_condition(sql: str) -> str:
    expression, _ = metric_select_expression(sql, "")
    if not expression:
        return ""
    distinct_case_condition, _distinct_key = count_distinct_case_parts(expression)
    if distinct_case_condition:
        return relax_aggregate_flag_condition(distinct_case_condition)
    nested_condition = nested_case_positive_condition(expression)
    if nested_condition:
        return relax_aggregate_flag_condition(nested_condition)
    return relax_aggregate_flag_condition(case_when_condition_from_metric_expression(expression))


def append_unique_condition(conditions: list[str], condition: str) -> None:
    text = normalize_sql_inline(condition)
    if not text:
        return
    existing = {normalize_sql_inline(item).upper() for item in conditions}
    if text.upper() not in existing:
        conditions.append(text)


def build_key_detail_sql(sql: str, row_limit: int = DIFFERENCE_DETAIL_ROW_LIMIT + 1) -> dict[str, Any]:
    scope = count_sql_scope(sql)
    if not scope:
        return {"sql": "", "error": "无法识别 SQL 的 SELECT/FROM 结构"}
    table = parse_primary_table_reference(scope.get("from_clause") or "")
    if not table:
        return {"sql": "", "error": "无法识别 SQL 主表，暂不支持子查询主表的层级差异诊断"}

    qualifier = table["qualifier"]
    select_items = [
        f"CAST({qualifier}.{column} AS VARCHAR) AS {column.lower()}"
        for column in DIFFERENCE_KEY_COLUMNS
    ]
    conditions = list(scope.get("conditions") or [])
    append_unique_condition(conditions, metric_positive_condition(sql))

    detail_sql = f"{scope.get('prefix', '')}SELECT DISTINCT " + ", ".join(select_items) + f"\n{scope['from_clause']}"
    if conditions:
        detail_sql += "\nWHERE " + "\n  AND ".join(conditions)
    if row_limit:
        detail_sql += f"\nLIMIT {int(row_limit)}"
    return {
        "sql": detail_sql,
        "table": table,
        "conditions": conditions,
    }


# 平台给 DWS 脚本生成的临时表统一放在 TMP. 库下（如 TMP.TMP_DWS_ICU_QC_D_01），
# 只在脚本生成链路里有效。下钻明细由 BI Server 执行，该库不存在，必须摘掉。
DRILLDOWN_TEMP_TABLE_PREFIX = "TMP."

_JOIN_SEGMENT_PATTERN = re.compile(
    r"(?is)\b(?P<kind>(?:LEFT|RIGHT|FULL)(?:\s+OUTER)?\s+JOIN|INNER\s+JOIN|CROSS\s+JOIN|JOIN)\s+"
    r"(?P<table>[A-Za-z_][A-Za-z0-9_$#]*(?:\s*\.\s*[A-Za-z_][A-Za-z0-9_$#]*)?)"
)


def is_temp_table_reference(table_ref: str) -> bool:
    """判断表引用是否落在 TMP. 临时库下。"""
    normalized = re.sub(r"[\s\"'`\[\]]", "", str(table_ref or "")).upper()
    return normalized.startswith(DRILLDOWN_TEMP_TABLE_PREFIX)


def strip_temp_table_joins(from_clause: str) -> tuple[str, list[str]]:
    """摘掉 FROM 段里对 TMP. 临时表的 JOIN。

    返回 (清理后的 FROM 段, 被摘掉的表别名)。别名用于同步清理投影和
    WHERE 条件里的引用 —— 只删 JOIN 段而留着 `TMP_X.TIME_KEY` 会变成
    「未知表」语法错，比不删更糟。
    """
    text = str(from_clause or "")
    matches = list(_JOIN_SEGMENT_PATTERN.finditer(text))
    if not matches:
        return text, []

    drop_ranges: list[tuple[int, int]] = []
    removed_aliases: list[str] = []
    for index, match in enumerate(matches):
        if not is_temp_table_reference(match.group("table")):
            continue
        # JOIN 段 = 本 JOIN 关键字到下一个 JOIN 关键字（或串尾）；ON 条件一并删除。
        end = matches[index + 1].start() if index + 1 < len(matches) else len(text)
        drop_ranges.append((match.start(), end))
        alias_match = re.match(r"\s+(?P<alias>[A-Za-z_][A-Za-z0-9_$#]*)\b", text[match.end() : end])
        alias = (alias_match.group("alias") if alias_match else "").upper()
        if alias and alias not in ("ON", "USING"):
            removed_aliases.append(alias)
        else:
            # 无别名时按表名末段引用。
            removed_aliases.append(re.sub(r"[\s\"'`\[\]]", "", match.group("table")).split(".")[-1].upper())

    if not drop_ranges:
        return text, []
    for start, end in reversed(drop_ranges):
        text = text[:start] + text[end:]
    # 删段会留下连续空行，收一下但不动正常缩进。
    text = re.sub(r"\n[ \t]*(?:\n[ \t]*){1,}", "\n", text).strip()
    return text, removed_aliases


def drop_temp_alias_conditions(conditions: list[str], removed_aliases: list[str]) -> list[str]:
    """剔除 WHERE 里对已摘掉临时表别名的条件。"""
    if not removed_aliases:
        return conditions
    alias_pattern = re.compile(
        r"\b(?:%s)\s*\." % "|".join(re.escape(alias) for alias in removed_aliases),
        flags=re.IGNORECASE,
    )
    return [item for item in conditions or [] if not alias_pattern.search(str(item or ""))]


def build_dws_drilldown_sql(
    sql: str,
    row_limit: int = DWS_DRILLDOWN_ROW_LIMIT + 1,
    available_columns: dict[str, Any] | None = None,
    db_type: str = "postgresql",
    extra_table_columns: dict[str, Any] | None = None,
    record_version: str = "",
) -> dict[str, Any]:
    """生成 DWS 明细下钻 SQL。

    明细不做 SQL 去重（不使用 DISTINCT ON / ROW_NUMBER）：指标去重键在 DWS
    表一条键一行（代理键不重复），维表 JOIN 均为 1:1，回算按行数即可，LIMIT
    也不必等全量排序去重。db_type 仅为兼容调用方签名保留，明细 SQL 本身不再
    引入方言相关语法（时间列格式化仍在 server 层按 db_type 处理）。
    """
    scope = count_sql_scope(sql)
    if not scope:
        return {"sql": "", "error": "无法识别 DWS SQL 的 SELECT/FROM 结构"}

    # 平台生成的 TMP. 临时表只存在于脚本生成链路，下钻明细在 BI Server 侧执行时
    # 该表不存在；整段 JOIN 必须摘掉，否则明细直接报表或视图不存在。
    cleaned_from, removed_temp_aliases = strip_temp_table_joins(scope.get("from_clause") or "")
    if removed_temp_aliases:
        scope = {
            **scope,
            "from_clause": cleaned_from,
            "conditions": drop_temp_alias_conditions(scope.get("conditions") or [], removed_temp_aliases),
        }

    # 派生表主表（`FROM (内层 SELECT) 别名`）形态：穿透到内层真实主表。
    # 这类 DWS SQL 是「分组汇总口径」（内层 GROUP BY + 外层 SUM），明细应落到
    # 内层真实主表的原始行，而非对外层派生表做聚合。
    derived = parse_derived_primary_table(scope.get("from_clause") or "")
    if derived is not None:
        table = derived["table"]
        table_refs = derived["table_refs"]
        metric_expression = derived["metric_expression"]
        metric_condition = derived["metric_condition"]
        # 用内层 from/where 重构 scope，后续字段/维度推导均基于内层真实主表。
        scope = {
            "prefix": "",
            "from_clause": derived["from_clause"],
            "where_clause": "",
            "conditions": derived["conditions"],
        }
        conditions = drop_temp_alias_conditions(list(derived["conditions"]), removed_temp_aliases)
        scope["conditions"] = conditions
    else:
        table = parse_primary_table_reference(scope.get("from_clause") or "")
        if not table:
            return {"sql": "", "error": "无法识别 DWS SQL 主表，暂不支持子查询主表的明细下钻"}
        table_refs = parse_table_references(scope.get("from_clause") or "")
        metric_expression, _metric_item = metric_select_expression(sql, "")
        metric_condition = metric_positive_condition(sql)
        conditions = list(scope.get("conditions") or [])

    qualifier = table["qualifier"]

    # 分组汇总口径（派生表形态）：内层 GROUP BY + 外层 SUM。明细应落到内层真实
    # 主表的原始行（一行一条），不做分组、不做聚合，回算时与 DWS 值比对。
    # 去重键可能来自 `COUNT(DISTINCT A)+COUNT(DISTINCT B)` 加法组合，
    # detail_metric_expression 只认单个 COUNT(DISTINCT)，对加法组合会截断错位，
    # 故派生表形态优先用 metric_distinct_keys 拆解。
    derived_distinct_keys: list[str] = []
    derived_is_count = False
    if derived is not None:
        derived_distinct_keys = metric_distinct_keys(metric_expression)
        normalized_metric = normalize_sql_inline(metric_expression)
        derived_is_count = bool(re.match(r"(?is)^COUNT\s*\(", normalized_metric))
    # 计数类派生口径（COUNT(*) / COUNT(字段) / COUNT(DISTINCT ...) 及加法组合）
    # 走「原始行明细」：不去重、不聚合；有去重键按去重键回算，无去重键按行数回算。
    use_raw_rows = derived is not None and derived_is_count

    if use_raw_rows:
        distinct_expression = ""
    else:
        _metric_value_expression, distinct_expression = detail_metric_expression(metric_expression)
    # 分组汇总口径（原始行明细）：CASE 命中条件（门诊/急诊等）属于度量内部口径，
    # 明细要展示全部满足内层 WHERE 的原始行，故不追加 metric_condition 过滤。
    if not use_raw_rows:
        append_unique_condition(conditions, metric_condition)
    if distinct_expression:
        # 与 COUNT(DISTINCT ...) 的 NULL 语义一致：NULL 键行不计入指标，明细也不展示。
        append_unique_condition(conditions, f"{distinct_expression} IS NOT NULL")

    core_fields = drilldown_select_fields(
        table_refs,
        qualifier,
        scope,
        metric_expression,
        metric_condition,
        distinct_expression,
        available_columns=available_columns,
    )
    grain = infer_dws_drilldown_grain(distinct_expression, qualifier, core_fields)
    hospital_join = dws_drilldown_hospital_join(
        table_refs,
        table,
        scope,
        metric_expression,
        metric_condition,
        available_columns,
    )
    dept_join = dws_drilldown_dept_join(
        table_refs,
        table,
        scope,
        metric_expression,
        metric_condition,
        available_columns,
    )
    encounter_type_join = dws_drilldown_encounter_type_join(
        table_refs,
        table,
        scope,
        metric_expression,
        metric_condition,
        available_columns,
    )
    if encounter_type_join:
        core_fields = [
            field for field in core_fields
            if str(field.get("field") or "").upper() != "ENCOUNTER_TYPE_CODE"
        ]
    patient_record_join = dws_drilldown_patient_record_join(
        table_refs,
        table,
        core_fields,
        available_columns,
        extra_table_columns,
        record_version,
    )
    if patient_record_join:
        # 姓名优先级（大神 2026-11-05 定）：record_d JOIN 优先，统一姓名口径。
        # record 姓名以 COALESCE 形式取，参与表自带姓名列作为回落分支保留在 SQL 里，
        # 但不再单独投影 —— 否则明细里会出现两列姓名。
        # COALESCE 的回落分支已引用参与表姓名列，剔除其投影不影响取值。
        core_fields = [
            field for field in core_fields
            if str(field.get("field") or "").upper() not in DWS_DRILLDOWN_NAME_FIELDS
        ]

    # 所有代理键（*_KEY：病区/科室/医生/日期等）和布尔标记（*_FLAG）在明细里
    # 没有业务含义，整列去掉（2026-11-30 要求）。
    core_fields = [
        field for field in core_fields
        if not str(field.get("field") or "").upper().endswith(("_KEY", "_FLAG"))
    ]

    # 分组汇总口径：把去重键（如处方号 RECIPE_NO）作为明细列输出，保持
    # 「一行一条原始记录」不去重；回算时按这些列去重后行数与 DWS 值比对。
    raw_row_keys: list[dict[str, str]] = []
    if use_raw_rows:
        seen_key_fields: set[str] = set()
        for key_expression in derived_distinct_keys:
            refs = extract_qualified_column_refs(key_expression, valid_qualifiers={qualifier})
            if refs:
                for key_qualifier, field in refs:
                    field_upper = field.upper()
                    if field_upper in seen_key_fields:
                        continue
                    seen_key_fields.add(field_upper)
                    raw_row_keys.append(
                        {
                            "qualifier": key_qualifier,
                            "field": field,
                            "alias": drilldown_field_alias(key_qualifier, field, qualifier),
                            "reason": "distinct_key",
                        }
                    )
            else:
                # 无前缀的去重键（如 `RECIPE_NO`），归属主表。
                field = sql_identifier_name(key_expression)
                if not field or field.upper() in seen_key_fields:
                    continue
                seen_key_fields.add(field.upper())
                raw_row_keys.append(
                    {
                        "qualifier": qualifier,
                        "field": field,
                        "alias": drilldown_field_alias(qualifier, field, qualifier),
                        "reason": "distinct_key",
                    }
                )
    if use_raw_rows and raw_row_keys:
        key_labels = ", ".join(field["field"] for field in raw_row_keys)
        grain = {"type": "distinct_key", "expression": key_labels, "label": f"按 {key_labels} 去重一行"}
    elif use_raw_rows:
        # COUNT(*) / COUNT(字段) 等非去重计数：明细行数即指标值，不去重。
        grain = {"type": "source_row", "expression": "", "label": "按来源记录一行（计数）"}

    # 下钻结果只展示业务明细字段；命中标记、贡献值和命中原因属于内部
    # 辅助信息，不再写入用户可见的下钻 SQL 结果集。
    dept_name_fields = [field for field in core_fields if str(field.get("field") or "").upper() == "DEPT_NAME"]
    remaining_core_fields = [field for field in core_fields if str(field.get("field") or "").upper() != "DEPT_NAME"]
    select_items: list[str] = []
    if hospital_join.get("select_sql"):
        select_items.append(hospital_join["select_sql"])
    if dept_join.get("select_sql"):
        select_items.append(dept_join["select_sql"])
    # 科室代码与科室名称相邻展示，便于明细阅读与导出。
    select_items.extend(f"{field['qualifier']}.{field['field']} AS {field['alias']}" for field in dept_name_fields)
    if encounter_type_join.get("select_sql"):
        select_items.append(encounter_type_join["select_sql"])
    if patient_record_join.get("select_sql"):
        select_items.append(patient_record_join["select_sql"])
    select_items.extend(
        f"{field['qualifier']}.{field['field']} AS {field['alias']}"
        for field in remaining_core_fields
    )
    # 去重键列放在明细列之后，作为回算依据；与业务字段去重（避免重复列）。
    core_aliases = {str(item.get("alias") or "").lower() for item in core_fields}
    for field in raw_row_keys:
        if field["alias"].lower() in core_aliases:
            continue
        select_items.append(f"{field['qualifier']}.{field['field']} AS {field['alias']}")
    if not select_items:
        # 业务列被 *_KEY / *_FLAG 规则全部剔除时，保留一个常量列，保证 SQL 合法。
        select_items.append("1 AS row_no")
    fallback_to_all = False

    # 明细不做 SQL 去重：指标去重键在 DWS 表一条键一行（代理键不重复），
    # 医院/科室等维表 JOIN 都是 1:1，不会放大行数；普通 SELECT 还能让 LIMIT
    # 提前终止，不必像 DISTINCT ON 那样先全量排序去重。
    select_keyword = "SELECT"
    from_clause = scope["from_clause"]
    if hospital_join.get("join_sql"):
        from_clause = f"{from_clause}\n{hospital_join['join_sql']}"
    if dept_join.get("join_sql"):
        from_clause = f"{from_clause}\n{dept_join['join_sql']}"
    if encounter_type_join.get("join_sql"):
        from_clause = f"{from_clause}\n{encounter_type_join['join_sql']}"
    if patient_record_join.get("join_sql"):
        from_clause = f"{from_clause}\n{patient_record_join['join_sql']}"

    detail_sql = f"{scope.get('prefix', '')}{select_keyword} " + ",\n       ".join(select_items) + f"\n{from_clause}"
    if conditions:
        detail_sql += "\nWHERE " + "\n  AND ".join(conditions)
    if row_limit:
        detail_sql += f"\nLIMIT {int(row_limit)}"
    return {
        "sql": detail_sql,
        "table": table,
        "table_refs": table_refs,
        "conditions": conditions,
        "metric_expression": metric_expression,
        "metric_condition": metric_condition,
        "distinct_expression": distinct_expression,
        "selected_fields": core_fields,
        "grain": grain,
        "raw_row_keys": raw_row_keys,
        "use_raw_rows": use_raw_rows,
        "hospital_join": hospital_join,
        "dept_join": dept_join,
        "encounter_type_join": encounter_type_join,
        "patient_record_join": patient_record_join,
        "fallback_to_all": fallback_to_all,
        "row_limit": row_limit,
    }


def rows_to_dicts(description: Any, rows: list[Any]) -> list[dict[str, Any]]:
    columns = [str(desc[0]).lower() for desc in description or []]
    return [
        {columns[index]: db_value_to_json(row[index] if index < len(row) else None) for index in range(len(columns))}
        for row in rows or []
    ]


def db_value_to_json(value: Any) -> Any:
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, (datetime, date, time)):
        return value.isoformat()
    if isinstance(value, bytes):
        try:
            return value.decode("utf-8")
        except UnicodeDecodeError:
            return value.hex()
    return value


def query_rows_for_layer(
    layer: str,
    sql: str,
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> list[dict[str, Any]]:
    return query_rows_with_columns_for_layer(layer, sql, config, connect_func=connect_func)["rows"]


def query_rows_with_columns_for_layer(
    layer: str,
    sql: str,
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> dict[str, Any]:
    connect = connect_func or default_connect_data_source
    source = config.layer_source(layer)
    conn = None
    cursor = None
    try:
        conn = connect(source.key, source_entry=source, timeout=config.timeout)
        cursor = conn.cursor()
        cursor.execute(sql)
        rows = cursor.fetchall()
        columns = [str(desc[0]).lower() for desc in cursor.description or []]
        return {"columns": columns, "rows": rows_to_dicts(cursor.description, rows)}
    finally:
        if cursor is not None and hasattr(cursor, "close"):
            cursor.close()
        if conn is not None and hasattr(conn, "close"):
            conn.close()


def table_schema_and_name(table_ref: str, default_schema: str = "") -> tuple[str, str]:
    parts = [
        sql_identifier_name(part)
        for part in re.split(r"\s*\.\s*", str(table_ref or "").strip())
        if str(part or "").strip()
    ]
    if len(parts) >= 2:
        return parts[-2], parts[-1]
    return str(default_schema or "").strip(), parts[-1] if parts else ""


def datasource_metadata_schema(source) -> str:
    if source.schema:
        return source.schema
    if source.db_type == "sqlserver":
        return "dbo"
    return source.database if source.db_type == "doris" else ""


def query_table_columns_for_layer(
    layer: str,
    table_refs: list[dict[str, str]],
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> dict[str, list[str]]:
    connect = connect_func or default_connect_data_source
    source = config.layer_source(layer)
    conn = None
    cursor = None
    columns_by_qualifier: dict[str, list[str]] = {}
    try:
        conn = connect(source.key, source_entry=source, timeout=config.timeout)
        cursor = conn.cursor()
        for table_ref in table_refs or []:
            qualifier = str(table_ref.get("qualifier") or "").upper()
            schema_name, table_name = table_schema_and_name(
                table_ref.get("table_ref") or "",
                datasource_metadata_schema(source),
            )
            if not qualifier or not table_name:
                continue
            if source.db_type == "doris":
                # Doris 用 SHOW FULL COLUMNS 拿列名：information_schema.columns
                # 在跨库/外部 catalog 场景下可能查不全，导致 available_columns 缺列，
                # 进而 dept/hospital 维度 JOIN 不生成、保存下钻时报「维度未能提取字段」。
                columns = [
                    str(row[0]).upper()
                    for row in query_doris_table_columns(cursor, schema_name, table_name)
                    if row and str(row[0]).strip()
                ]
                if columns:
                    columns_by_qualifier[qualifier] = columns
                continue
            predicates = [f"LOWER(table_name) = LOWER({quote_string(table_name)})"]
            if schema_name:
                predicates.insert(0, f"LOWER(table_schema) = LOWER({quote_string(schema_name)})")
            metadata_sql = (
                "SELECT column_name\n"
                "FROM information_schema.columns\n"
                f"WHERE {' AND '.join(predicates)}\n"
                "ORDER BY ordinal_position"
            )
            try:
                cursor.execute(metadata_sql)
                rows = cursor.fetchall()
            except Exception:
                rows = []
            columns = [str(row[0]).upper() for row in rows or [] if row and str(row[0]).strip()]
            if columns:
                columns_by_qualifier[qualifier] = columns
        return columns_by_qualifier
    finally:
        if cursor is not None and hasattr(cursor, "close"):
            cursor.close()
        if conn is not None and hasattr(conn, "close"):
            conn.close()


def query_doris_table_columns(cursor: Any, schema_name: str, table_name: str) -> list[tuple[Any, ...]]:
    """用 Doris 的 SHOW FULL COLUMNS 取列名。

    Doris 的 information_schema.columns 在部分场景查不全，
    而 SHOW FULL COLUMNS 直接走表元数据，稳定性更好。
    先试带库名的全限定名，再退回当前库裸表名。
    """
    candidates = []
    if schema_name:
        candidates.append(f"{schema_name}.{table_name}")
    candidates.append(table_name)
    for candidate in candidates:
        try:
            cursor.execute(f"SHOW FULL COLUMNS FROM {candidate}")
            rows = cursor.fetchall() or []
        except Exception:
            continue
        if rows:
            return rows
    return []


def query_table_column_comments_for_layer(
    layer: str,
    table_refs: list[dict[str, str]],
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> dict[str, dict[str, str]]:
    """读取字段备注，供下钻 SQL 使用中文展示列名。"""
    connect = connect_func or default_connect_data_source
    source = config.layer_source(layer)
    conn = None
    cursor = None
    comments_by_qualifier: dict[str, dict[str, str]] = {}
    try:
        conn = connect(source.key, source_entry=source, timeout=config.timeout)
        cursor = conn.cursor()
        for table_ref in table_refs or []:
            qualifier = str(table_ref.get("qualifier") or "").upper()
            schema_name, table_name = table_schema_and_name(
                table_ref.get("table_ref") or "",
                datasource_metadata_schema(source),
            )
            if not qualifier or not table_name:
                continue
            if source.db_type == "doris":
                # SHOW FULL COLUMNS 同时给出列名与备注，比 information_schema 可靠：
                # Doris 的 information_schema.columns 在部分场景查不全或注释为空。
                rows = query_doris_table_columns(cursor, schema_name, table_name)
                comments = {
                    str(row[0]).upper(): str(row[-1]).strip()
                    for row in rows or []
                    if row and str(row[0]).strip() and str(row[-1]).strip()
                }
                if comments:
                    comments_by_qualifier[qualifier] = comments
                continue
            if source.db_type == "sqlserver":
                metadata_sql = (
                    "SELECT c.name, COALESCE(CAST(ep.value AS NVARCHAR(4000)), '')\n"
                    "FROM sys.columns c\n"
                    "JOIN sys.tables t ON t.object_id = c.object_id\n"
                    "JOIN sys.schemas s ON s.schema_id = t.schema_id\n"
                    "LEFT JOIN sys.extended_properties ep\n"
                    "  ON ep.major_id = c.object_id AND ep.minor_id = c.column_id\n"
                    " AND ep.name = 'MS_Description'\n"
                    "WHERE LOWER(s.name) = LOWER(%s) AND LOWER(t.name) = LOWER(%s)\n"
                    "ORDER BY c.column_id"
                )
            else:
                metadata_sql = (
                    "SELECT a.attname, COALESCE(col_description(a.attrelid, a.attnum), '')\n"
                    "FROM pg_catalog.pg_attribute a\n"
                    "JOIN pg_catalog.pg_class c ON c.oid = a.attrelid\n"
                    "JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace\n"
                    "WHERE LOWER(n.nspname) = LOWER(%s) AND LOWER(c.relname) = LOWER(%s)\n"
                    "  AND a.attnum > 0 AND NOT a.attisdropped\n"
                    "ORDER BY a.attnum"
                )
            try:
                cursor.execute(metadata_sql, (schema_name or datasource_metadata_schema(source), table_name))
                rows = cursor.fetchall()
            except Exception:
                rows = []
            comments = {
                str(row[0]).upper(): str(row[1]).strip()
                for row in rows or []
                if row and len(row) > 1 and str(row[0]).strip() and str(row[1]).strip()
            }
            if comments:
                comments_by_qualifier[qualifier] = comments
        return comments_by_qualifier
    finally:
        if cursor is not None and hasattr(cursor, "close"):
            cursor.close()
        if conn is not None and hasattr(conn, "close"):
            conn.close()


def key_tuple(row: dict[str, Any]) -> tuple[str, ...]:
    values = []
    for column in DIFFERENCE_KEY_COLUMNS:
        value = row.get(column.lower())
        values.append("" if value is None else str(value).strip())
    return tuple(values)


def key_to_dict(key: tuple[str, ...]) -> dict[str, str]:
    return {column.lower(): key[index] if index < len(key) else "" for index, column in enumerate(DIFFERENCE_KEY_COLUMNS)}


def key_match_condition(alias: str, key: tuple[str, ...]) -> str:
    parts = []
    for index, column in enumerate(DIFFERENCE_KEY_COLUMNS):
        value = key[index] if index < len(key) else ""
        if value == "":
            parts.append(f"{alias}.{column} IS NULL")
        else:
            parts.append(f"CAST({alias}.{column} AS VARCHAR) = {quote_string(value)}")
    return "(" + " AND ".join(parts) + ")"


def build_hdw_lookup_sql(table: dict[str, str], keys: list[tuple[str, ...]], include_is_del: bool = True) -> str:
    qualifier = table["alias"] or table["table_name"]
    select_items = [
        f"CAST({qualifier}.{column} AS VARCHAR) AS {column.lower()}"
        for column in DIFFERENCE_KEY_COLUMNS
    ]
    if include_is_del:
        select_items.append(f"{qualifier}.IS_DEL AS is_del")
    sql = f"SELECT " + ", ".join(select_items) + f"\nFROM {table['table_ref']} {qualifier}"
    sql += "\nWHERE " + "\n   OR ".join(key_match_condition(qualifier, key) for key in keys)
    return sql


def query_hdw_lookup_rows(
    table: dict[str, str],
    keys: list[tuple[str, ...]],
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> tuple[list[dict[str, Any]], str, bool]:
    if not keys:
        return [], "", True
    try:
        return query_rows_for_layer("HDW", build_hdw_lookup_sql(table, keys), config, connect_func=connect_func), "", True
    except Exception as exc:
        first_error = str(exc)
    try:
        rows = query_rows_for_layer("HDW", build_hdw_lookup_sql(table, keys, include_is_del=False), config, connect_func=connect_func)
        return rows, f"IS_DEL 回查失败，已改为不判断删除状态：{first_error}", True
    except Exception as exc:
        return [], f"{first_error}; {exc}", False


def hdw_lookup_summary(rows: list[dict[str, Any]], checked_keys: list[tuple[str, ...]]) -> dict[str, Any]:
    found_keys = {key_tuple(row) for row in rows}
    missing_keys = [key for key in checked_keys if key not in found_keys]
    deleted_rows = [row for row in rows if str(row.get("is_del") or "").strip() not in ("", "0", "False", "false")]
    return {
        "checked_count": len(checked_keys),
        "found_count": len(found_keys),
        "missing_count": len(missing_keys),
        "deleted_count": len(deleted_rows),
        "missing_examples": [key_to_dict(key) for key in missing_keys[:DIFFERENCE_EXAMPLE_LIMIT]],
        "found_examples": [key_to_dict(key_tuple(row)) for row in rows[:DIFFERENCE_EXAMPLE_LIMIT]],
    }


def layer_rows_by_name(layer_rows: dict[str, dict[str, Any]] | list[dict[str, Any]]) -> dict[str, dict[str, Any]]:
    if isinstance(layer_rows, dict):
        return {str(key).upper(): value for key, value in layer_rows.items()}
    return {str(row.get("layer") or "").upper(): row for row in layer_rows}


def diagnose_dws_hdw_difference(
    indicator_code: str,
    layer_rows: dict[str, dict[str, Any]] | list[dict[str, Any]],
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> dict[str, Any] | None:
    rows = layer_rows_by_name(layer_rows)
    dws_row = rows.get("DWS") or {}
    hdw_row = rows.get("HDW") or {}
    if dws_row.get("status") != "success" or hdw_row.get("status") != "success":
        return None
    if compare_value_key(dws_row.get("result_value")) == compare_value_key(hdw_row.get("result_value")):
        return None

    diagnosis: dict[str, Any] = {
        "indicator_code": indicator_code,
        "pair": "DWS-HDW",
        "left_layer": "DWS",
        "right_layer": "HDW",
        "status": "diagnosed",
        "summary": "",
    }
    try:
        dws_detail = build_key_detail_sql(str(dws_row.get("executed_sql") or ""))
        hdw_detail = build_key_detail_sql(str(hdw_row.get("executed_sql") or ""))
        if not dws_detail.get("sql") or not hdw_detail.get("sql"):
            error = dws_detail.get("error") or hdw_detail.get("error") or "无法生成明细 key SQL"
            diagnosis.update(status="skipped", error=error, summary=f"DWS-HDW 差异诊断未执行：{error}")
            return diagnosis

        dws_key_rows = query_rows_for_layer("DWS", dws_detail["sql"], config, connect_func=connect_func)
        hdw_key_rows = query_rows_for_layer("HDW", hdw_detail["sql"], config, connect_func=connect_func)
        dws_limited = len(dws_key_rows) > DIFFERENCE_DETAIL_ROW_LIMIT
        hdw_limited = len(hdw_key_rows) > DIFFERENCE_DETAIL_ROW_LIMIT
        dws_keys = {key_tuple(row) for row in dws_key_rows[:DIFFERENCE_DETAIL_ROW_LIMIT]}
        hdw_keys = {key_tuple(row) for row in hdw_key_rows[:DIFFERENCE_DETAIL_ROW_LIMIT]}
        dws_only = sorted(dws_keys - hdw_keys)
        hdw_only = sorted(hdw_keys - dws_keys)
        lookup_keys = dws_only[:DIFFERENCE_LOOKUP_LIMIT]
        lookup_rows, lookup_warning, lookup_succeeded = query_hdw_lookup_rows(hdw_detail["table"], lookup_keys, config, connect_func=connect_func)
        lookup = hdw_lookup_summary(lookup_rows, lookup_keys if lookup_succeeded else [])
        lookup["status"] = "success" if lookup_succeeded else "failed"
        lookup["checked_count"] = len(lookup_keys)
        if lookup_warning:
            lookup["warning"] = lookup_warning

        summary_parts = []
        if dws_only:
            summary_parts.append(f"DWS 比 HDW 多 {len(dws_only)} 条")
        if hdw_only:
            summary_parts.append(f"HDW 比 DWS 多 {len(hdw_only)} 条")
        hdw_table = str((hdw_detail.get("table") or {}).get("table_name") or "主表")
        if dws_only and lookup_succeeded and lookup["missing_count"] == lookup["checked_count"]:
            summary_parts.append(
                f"抽样回查 {lookup['checked_count']} 个 DWS-only key 在当前 HDW {hdw_table} 中不存在，疑似 DWS 残留历史数据或 HDW-DWS 同步未清理"
            )
        elif dws_only and lookup_succeeded and lookup["deleted_count"]:
            summary_parts.append(f"抽样回查发现 {lookup['deleted_count']} 个 DWS-only key 在 HDW {hdw_table} 中为删除状态")
        elif dws_only and not lookup_succeeded:
            summary_parts.append(f"HDW {hdw_table} 回查失败，仅完成 DWS/HDW key 差异比较")
        if dws_limited or hdw_limited:
            summary_parts.append(f"明细 key 超过 {DIFFERENCE_DETAIL_ROW_LIMIT} 条，仅按前 {DIFFERENCE_DETAIL_ROW_LIMIT} 条诊断")

        diagnosis.update(
            dws_only_count=len(dws_only),
            hdw_only_count=len(hdw_only),
            dws_detail_limited=dws_limited,
            hdw_detail_limited=hdw_limited,
            dws_only_examples=[key_to_dict(key) for key in dws_only[:DIFFERENCE_EXAMPLE_LIMIT]],
            hdw_only_examples=[key_to_dict(key) for key in hdw_only[:DIFFERENCE_EXAMPLE_LIMIT]],
            detail_sql={"DWS": dws_detail["sql"], "HDW": hdw_detail["sql"]},
            hdw_lookup=lookup,
            summary="；".join(summary_parts),
        )
        return diagnosis
    except Exception as exc:
        diagnosis.update(status="failed", error=str(exc), summary=f"DWS-HDW 差异诊断执行失败：{exc}")
        return diagnosis


def build_layer_difference_diagnostics(
    indicator_code: str,
    layer_rows: dict[str, dict[str, Any]] | list[dict[str, Any]],
    config: DataSourceConfig,
    connect_func: Callable[..., Any] | None = None,
) -> list[dict[str, Any]]:
    diagnosis = diagnose_dws_hdw_difference(indicator_code, layer_rows, config, connect_func=connect_func)
    return [diagnosis] if diagnosis else []


def attach_difference_diagnostics(layer_rows: dict[str, dict[str, Any]], diagnostics: list[dict[str, Any]]) -> None:
    for diagnosis in diagnostics:
        for layer in (diagnosis.get("left_layer"), diagnosis.get("right_layer")):
            row = layer_rows.get(str(layer or "").upper())
            if row is not None:
                row.setdefault("difference_diagnostics", []).append(diagnosis)


def collect_difference_diagnostics(layer_rows: dict[str, dict[str, Any]]) -> tuple[list[dict[str, Any]], str]:
    diagnostics = []
    summaries = []
    seen = set()
    for row in layer_rows.values():
        for diagnosis in row.get("difference_diagnostics") or []:
            key = (
                str(diagnosis.get("pair") or ""),
                str(diagnosis.get("status") or ""),
                str(diagnosis.get("summary") or ""),
            )
            if key in seen:
                continue
            seen.add(key)
            diagnostics.append(diagnosis)
            summary = str(diagnosis.get("summary") or "").strip()
            if summary:
                summaries.append(summary)
    return diagnostics, "；".join(summaries)


def build_layer_consistency_rows(layer_results: list[dict[str, Any]]) -> list[dict[str, Any]]:
    grouped: dict[str, dict[str, dict[str, Any]]] = {}
    source_files: dict[str, str] = {}
    for row in layer_results:
        indicator_code = str(row.get("indicator_code") or "")
        layer = str(row.get("layer") or "").upper()
        if not indicator_code or layer not in LAYER_NAMES:
            continue
        grouped.setdefault(indicator_code, {})[layer] = row
        if row.get("source_file") and not source_files.get(indicator_code):
            source_files[indicator_code] = str(row.get("source_file"))

    consistency_rows: list[dict[str, Any]] = []
    for indicator_code, layer_rows in grouped.items():
        missing_layers = [layer for layer in LAYER_NAMES if layer not in layer_rows]
        failed_layers = []
        compare_keys = []
        for layer in LAYER_NAMES:
            row = layer_rows.get(layer)
            if not row:
                continue
            status = str(row.get("status") or "")
            if status != "success":
                message = str(row.get("error") or status or "执行未成功")
                failed_layers.append(f"{layer}: {message}")
            else:
                compare_keys.append(compare_value_key(row.get("result_value")))

        distinct_values = set(compare_keys)
        mismatch = len(distinct_values) > 1
        if failed_layers:
            check_status = "failed"
        elif missing_layers:
            check_status = "missing"
        elif mismatch:
            check_status = "inconsistent"
        else:
            check_status = "consistent"

        reason_parts = []
        if missing_layers:
            reason_parts.append(f"缺失层级: {', '.join(missing_layers)}")
        if failed_layers:
            reason_parts.append(f"执行失败: {'; '.join(failed_layers)}")
        if mismatch:
            reason_parts.append(f"结果值不一致: {layer_value_summary(layer_rows)}")
        diagnostics, diagnosis_summary = collect_difference_diagnostics(layer_rows)
        if diagnosis_summary:
            reason_parts.append(diagnosis_summary)

        report_row = {
            "indicator_code": indicator_code,
            "is_consistent": "是" if check_status == "consistent" else "否",
            "check_status": check_status,
            "reason": "；".join(reason_parts),
            "diagnosis_summary": diagnosis_summary,
            "difference_diagnostics": diagnostics,
            "source_file": source_files.get(indicator_code, ""),
        }
        for layer in LAYER_NAMES:
            row = layer_rows.get(layer) or {}
            prefix = layer.lower()
            report_row[f"{prefix}_value"] = str(row.get("result_value") or "")
            report_row[f"{prefix}_status"] = str(row.get("status") or "missing")
            report_row[f"{prefix}_source"] = str(row.get("source") or "")
        consistency_rows.append(report_row)
    return consistency_rows


def write_layer_consistency_csv(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=[label for _, label in LAYER_CONSISTENCY_COLUMNS])
        writer.writeheader()
        for row in rows:
            writer.writerow({label: row.get(key, "") for key, label in LAYER_CONSISTENCY_COLUMNS})


def markdown_cell(value: Any) -> str:
    return str(value or "").replace("|", "\\|").replace("\n", "<br>")


def write_layer_consistency_markdown(path: Path, rows: list[dict[str, Any]]) -> None:
    headers = [label for _, label in LAYER_CONSISTENCY_COLUMNS]
    lines = [
        "# 指标四层结果值一致性校验",
        "",
        "| " + " | ".join(headers) + " |",
        "| " + " | ".join(["---"] * len(headers)) + " |",
    ]
    for row in rows:
        lines.append("| " + " | ".join(markdown_cell(row.get(key, "")) for key, _ in LAYER_CONSISTENCY_COLUMNS) + " |")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def write_layer_consistency_outputs(output_dir: str | Path, rows: list[dict[str, Any]]) -> None:
    out = Path(output_dir)
    out.mkdir(parents=True, exist_ok=True)
    (out / f"{LAYER_CONSISTENCY_BASENAME}.json").write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
    write_layer_consistency_csv(out / f"{LAYER_CONSISTENCY_BASENAME}.csv", rows)
    write_layer_consistency_markdown(out / f"{LAYER_CONSISTENCY_BASENAME}.md", rows)


def default_connect_data_source(source: str, **kwargs):
    from .db_client import connect_data_source

    return connect_data_source(source, **kwargs)


def execute_layer(
    indicator_code: str,
    layer: str,
    sql: str,
    config: DataSourceConfig,
    params: dict[str, Any],
    connect_func: Callable[..., Any] | None = None,
    *,
    read_only: bool = False,
    statement_timeout_ms: int | None = None,
) -> dict[str, Any]:
    connect = connect_func or default_connect_data_source
    source = config.layer_source(layer)
    base = {
        "indicator_code": indicator_code,
        "layer": layer,
        "source": source.key,
        "database": source.database,
        "status": "success",
        "result_value": "",
        "executed_sql": "",
        "error": "",
    }
    if read_only:
        try:
            ensure_read_only(sql)
        except ValueError as exc:
            base.update(status="failed", error=f"只读门禁拒绝: {exc}")
            return base
    rendered_sql = substitute_params(sql, params, schema=source.schema)
    placeholders = remaining_placeholders(rendered_sql)
    base["executed_sql"] = rendered_sql
    if read_only:
        try:
            ensure_read_only(rendered_sql)
        except ValueError as exc:
            base.update(status="failed", error=f"只读门禁拒绝: {exc}")
            return base
    if placeholders:
        base.update(status="failed", error=f"SQL 仍包含未替换参数: {', '.join(placeholders)}")
        return base
    conn = None
    cursor = None
    try:
        conn = connect(
            source.key,
            source_entry=source,
            timeout=config.timeout,
        )
        cursor = conn.cursor()
        if read_only and str(source.db_type).lower() in {"postgresql", "postgres"}:
            cursor.execute("SET TRANSACTION READ ONLY")
            if statement_timeout_ms:
                cursor.execute(f"SET LOCAL statement_timeout TO {int(statement_timeout_ms)}")
        cursor.execute(rendered_sql)
        rows = cursor.fetchall()
        result_value = format_value(metric_value_from_rows(cursor, rows))
        base["result_value"] = result_value
        if needs_empty_or_zero_diagnostics(result_value):
            diagnostics = zero_diagnostics_from_rows(cursor, rows)
            query_volume = query_volume_diagnostics(cursor, rendered_sql)
            if query_volume:
                diagnostics["zero_diagnostics"].update(query_volume)
                diagnostics["zero_reason"] = reason_with_query_volume(diagnostics["zero_reason"], diagnostics["zero_diagnostics"])
            flag_diagnostics = query_case_flag_diagnostics(cursor, rendered_sql, diagnostics["zero_diagnostics"].get("metric_column", ""))
            if flag_diagnostics:
                diagnostics["zero_diagnostics"].update(flag_diagnostics)
                diagnostics["zero_reason"] = reason_with_case_flag_diagnostics(diagnostics["zero_reason"], diagnostics["zero_diagnostics"])
            base.update(diagnostics)
        return base
    except Exception as exc:
        base.update(status="failed", error=str(exc))
        return base
    finally:
        if cursor is not None and hasattr(cursor, "close"):
            cursor.close()
        if conn is not None and hasattr(conn, "close"):
            conn.close()


def run_layer_checks(
    sql_index: dict[str, LayerSql],
    config: DataSourceConfig,
    output_dir: str | Path,
    params: dict[str, Any] | None = None,
    connect_func: Callable[..., Any] | None = None,
    progress_callback: Callable[[dict[str, Any]], None] | None = None,
    cancel_callback: Callable[[], bool] | None = None,
    *,
    read_only: bool = False,
    statement_timeout_ms: int | None = None,
) -> list[dict[str, Any]]:
    params = dict(params or {})
    out = Path(output_dir)
    out.mkdir(parents=True, exist_ok=True)
    results: list[dict[str, Any]] = []
    total = len(sql_index) * len(LAYER_NAMES)
    done = 0
    for indicator_code, layer_sql in sql_index.items():
        single = {"indicator_code": indicator_code, "source_file": str(layer_sql.path), "layers": {}}
        for layer in LAYER_NAMES:
            if cancel_callback and cancel_callback():
                row = {
                    "indicator_code": indicator_code,
                    "layer": layer,
                    "source_file": str(layer_sql.path),
                    "source": "",
                    "database": "",
                    "status": "skipped",
                    "result_value": "",
                    "executed_sql": "",
                    "error": "用户取消",
                }
            elif layer not in layer_sql.layers:
                row = {
                    "indicator_code": indicator_code,
                    "layer": layer,
                    "source_file": str(layer_sql.path),
                    "source": "",
                    "database": "",
                    "status": "not_generated",
                    "result_value": "",
                    "executed_sql": "",
                    "error": "未生成该层 SQL",
                }
            else:
                row = execute_layer(
                    indicator_code,
                    layer,
                    layer_sql.layers[layer],
                    config,
                    params,
                    connect_func=connect_func,
                    read_only=read_only,
                    statement_timeout_ms=statement_timeout_ms,
                )
                row["source_file"] = str(layer_sql.path)
            single["layers"][layer] = row
            results.append(row)
            done += 1
            if progress_callback:
                progress_callback({"done": done, "total": total, "indicator_code": indicator_code, "layer": layer, "row": row})
        diagnostics = build_layer_difference_diagnostics(indicator_code, single["layers"], config, connect_func=connect_func)
        attach_difference_diagnostics(single["layers"], diagnostics)
        single["diagnostics"] = diagnostics
        (out / f"{indicator_code}_layer_values.json").write_text(json.dumps(single, ensure_ascii=False, indent=2), encoding="utf-8")
    (out / "layer_check_results.json").write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")
    write_layer_consistency_outputs(out, build_layer_consistency_rows(results))
    return results
