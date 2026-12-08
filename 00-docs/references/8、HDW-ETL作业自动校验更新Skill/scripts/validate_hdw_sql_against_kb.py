#!/usr/bin/env python3
"""Validate exported HDW SQL scripts against local HDW/indicator knowledge bases."""

from __future__ import annotations

import argparse
from collections import defaultdict
import json
from pathlib import Path
import re
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SQL_DIR = ROOT / "runs" / "麻醉专业质控_副本_sql_export"
DEFAULT_OUT_DIR = ROOT / "runs" / "hdw_sql_validation"
HDW_FIELDS = ROOT / "references" / "hdw-target-table-structure" / "hdw_target_table_structure.fields.jsonl"
INDICATOR_RECORDS = (
    ROOT
    / "references"
    / "hospital-review-2025-quality-indicators"
    / "hospital_review_2025_quality_indicators.records.jsonl"
)
ODS_TABLE_SCHEMA_INDEX = (
    ROOT
    / "references"
    / "ods-table-manifest"
    / "ods_table_manifest.table_to_schema_index.json"
)


TARGET_RE = re.compile(r"目标表：\s*public\.([a-zA-Z0-9_]+)", re.IGNORECASE)
PUBLIC_INSERT_RE = re.compile(r"INSERT\s+INTO\s+public\.([a-zA-Z0-9_]+)\s*\((.*?)\)\s*SELECT", re.IGNORECASE | re.S)
FINAL_INSERT_RE = re.compile(
    r"INSERT\s+INTO\s+tmp\.tmp_([a-zA-Z0-9_]+)_final\s*\((.*?)\)\s*SELECT\s+(.*?)(?:\nFROM\s|\r\nFROM\s)",
    re.IGNORECASE | re.S,
)
CREATE_FINAL_RE = re.compile(r"CREATE\s+TABLE\s+tmp\.tmp_([a-zA-Z0-9_]+)_final\s*\((.*?)\)\s*;", re.IGNORECASE | re.S)
CREATE_AS_SELECT_RE = re.compile(
    r"CREATE\s+TABLE\s+tmp\.([a-zA-Z0-9_]+)\s+AS\s*SELECT\s+(.*?)(?:\nFROM\s|\r\nFROM\s)",
    re.IGNORECASE | re.S,
)
ODS_TABLE_REF_RE = re.compile(
    r'(?:"(?P<q_schema>ods_[A-Za-z0-9_]+)"|(?P<schema>ods_[A-Za-z0-9_]+))\s*\.\s*(?:"(?P<q_table>[A-Za-z0-9_]+)"|(?P<table>[A-Za-z0-9_]+))',
    re.IGNORECASE,
)


def load_jsonl(path: Path) -> list[dict[str, Any]]:
    rows = []
    with path.open("r", encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def load_table_schema_index(path: Path) -> dict[str, set[str]]:
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    index: dict[str, set[str]] = {}
    for table, entries in data.items():
        schemas = {
            str(entry.get("schema_name", "")).lower()
            for entry in entries
            if entry.get("schema_name")
        }
        if schemas:
            index[str(table).lower()] = schemas
    return index


def split_top_level_csv(text: str) -> list[str]:
    parts: list[str] = []
    current: list[str] = []
    depth = 0
    quote: str | None = None
    index = 0
    while index < len(text):
        char = text[index]
        if quote:
            current.append(char)
            if char == quote:
                if index + 1 < len(text) and text[index + 1] == quote:
                    current.append(text[index + 1])
                    index += 1
                else:
                    quote = None
        else:
            if char in {"'", '"'}:
                quote = char
                current.append(char)
            elif char == "(":
                depth += 1
                current.append(char)
            elif char == ")":
                depth = max(0, depth - 1)
                current.append(char)
            elif char == "," and depth == 0:
                item = "".join(current).strip()
                if item:
                    parts.append(item)
                current = []
            else:
                current.append(char)
        index += 1
    item = "".join(current).strip()
    if item:
        parts.append(item)
    return parts


def normalize_identifier(value: str) -> str:
    value = value.strip()
    value = re.sub(r"--.*$", "", value).strip()
    value = value.strip('"')
    return value.lower()


def parse_column_list(text: str) -> list[str]:
    columns = []
    without_comments = re.sub(r"--.*?(?=\r?\n|$)", "", text)
    for part in split_top_level_csv(without_comments):
        name = part.strip().split()[0].strip().strip('"')
        if name:
            columns.append(name.lower())
    return columns


def parse_select_aliases(text: str) -> dict[str, str]:
    aliases: dict[str, str] = {}
    for part in split_top_level_csv(text):
        cleaned = part.strip()
        match = re.search(r"\s+AS\s+([a-zA-Z0-9_]+)\s*$", cleaned, re.IGNORECASE)
        if match:
            aliases[match.group(1).lower()] = cleaned[: match.start()].strip()
            continue
        tail = re.search(r"\s+([a-zA-Z0-9_]+)\s*$", cleaned)
        if tail:
            aliases[tail.group(1).lower()] = cleaned[: tail.start()].strip()
    return aliases


def target_table_for_sql(sql: str, path: Path) -> str:
    match = TARGET_RE.search(sql)
    if match:
        return match.group(1).lower()
    match = PUBLIC_INSERT_RE.search(sql)
    if match:
        return match.group(1).lower()
    return path.stem.replace("_副本", "").lower()


def metadata_by_table(rows: list[dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    grouped: dict[str, dict[str, dict[str, Any]]] = defaultdict(dict)
    for row in rows:
        if row.get("table_name"):
            table = str(row["table_name"]).lower()
            column = str(row.get("column_name") or "").lower()
            if column and column not in grouped[table]:
                grouped[table][column] = row
    return {table: list(columns.values()) for table, columns in grouped.items()}


def indicator_by_code(rows: list[dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    grouped: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        if row.get("indicator_code"):
            grouped[str(row["indicator_code"]).lower()].append(row)
    return grouped


def expression_status(expr: str | None) -> str:
    if expr is None:
        return "missing"
    stripped = expr.strip()
    if stripped in {"''", "NULL", "null"}:
        return "empty"
    if re.fullmatch(r"CAST\s*\(\s*NULL\s+AS\s+[^)]+\)", stripped, flags=re.IGNORECASE):
        return "empty"
    if re.fullmatch(r"'98175'|'98176'|1|0", stripped, flags=re.IGNORECASE):
        return "constant"
    return "logic"


def is_hardcoded_98176(expr: str | None) -> bool:
    if expr is None:
        return False
    return expr.strip().lower() == "'98176'"


def validate_ods_schema_refs(sql: str, table_schema_index: dict[str, set[str]]) -> list[dict[str, Any]]:
    refs: dict[tuple[str, str], dict[str, Any]] = {}
    for match in ODS_TABLE_REF_RE.finditer(sql):
        schema = (match.group("q_schema") or match.group("schema") or "").lower()
        table = (match.group("q_table") or match.group("table") or "").lower()
        if not schema or not table:
            continue
        expected = sorted(table_schema_index.get(table, set()))
        if not expected:
            status = "unknown_table"
        elif schema in expected:
            status = "ok"
        else:
            status = "schema_mismatch"
        refs[(schema, table)] = {
            "schema": schema,
            "table": table,
            "qualified_name": f"{schema}.{table}",
            "expected_schemas": expected,
            "status": status,
        }
    return sorted(refs.values(), key=lambda row: (row["status"], row["qualified_name"]))


def validate_file(
    path: Path,
    hdw_by_table: dict[str, list[dict[str, Any]]],
    indicators: dict[str, list[dict[str, Any]]],
    table_schema_index: dict[str, set[str]],
) -> dict[str, Any]:
    sql = path.read_text(encoding="utf-8-sig")
    target_table = target_table_for_sql(sql, path)
    metadata_rows = hdw_by_table.get(target_table, [])
    metadata_columns = sorted({str(row["column_name"]).lower() for row in metadata_rows if row.get("column_name")})
    metadata_flags = [column for column in metadata_columns if column.endswith("_flag")]

    public_insert_match = PUBLIC_INSERT_RE.search(sql)
    public_insert_columns = parse_column_list(public_insert_match.group(2)) if public_insert_match else []

    final_create_match = CREATE_FINAL_RE.search(sql)
    final_create_columns = parse_column_list(final_create_match.group(2)) if final_create_match else []

    final_insert_match = FINAL_INSERT_RE.search(sql)
    final_insert_columns = parse_column_list(final_insert_match.group(2)) if final_insert_match else []
    final_select_aliases = parse_select_aliases(final_insert_match.group(3)) if final_insert_match else {}

    if not final_select_aliases:
        create_as_matches = list(CREATE_AS_SELECT_RE.finditer(sql))
        if create_as_matches:
            create_as_match = create_as_matches[-1]
            final_select_aliases = parse_select_aliases(create_as_match.group(2))
            final_create_columns = sorted(final_select_aliases)
            final_insert_columns = sorted(final_select_aliases)

    missing_from_public_insert = sorted(set(metadata_columns) - set(public_insert_columns))
    extra_in_public_insert = sorted(set(public_insert_columns) - set(metadata_columns))
    flag_rows = []
    for flag in metadata_flags:
        expr = final_select_aliases.get(flag)
        kb_records = indicators.get(flag.removesuffix("_flag").lower(), [])
        flag_rows.append(
            {
                "column": flag,
                "present_in_public_insert": flag in public_insert_columns,
                "present_in_final_create": flag in final_create_columns,
                "present_in_final_insert": flag in final_insert_columns,
                "expression": expr,
                "status": expression_status(expr),
                "hardcoded_98176": is_hardcoded_98176(expr),
                "metadata_comment": next((row.get("column_description") for row in metadata_rows if str(row.get("column_name", "")).lower() == flag), None),
                "metadata_note": next((row.get("note_or_example") for row in metadata_rows if str(row.get("column_name", "")).lower() == flag), None),
                "indicator_kb_count": len(kb_records),
            }
        )

    forbidden_patterns = []
    if re.search(r"SELECT\s+\*", sql, re.IGNORECASE):
        forbidden_patterns.append("SELECT *")
    if re.search(r"\bWITH\b", sql, re.IGNORECASE):
        forbidden_patterns.append("WITH")
    if "${HOSPITAL_SOID}" in sql:
        forbidden_patterns.append("${HOSPITAL_SOID}")
    if re.search(r"''\s+AS\s+[a-zA-Z0-9_]*flag\b", sql, re.IGNORECASE):
        forbidden_patterns.append("empty flag expression")
    ods_schema_refs = validate_ods_schema_refs(sql, table_schema_index)
    ods_schema_mismatches = [row for row in ods_schema_refs if row["status"] == "schema_mismatch"]
    ods_unknown_tables = [row for row in ods_schema_refs if row["status"] == "unknown_table"]
    if ods_schema_mismatches:
        forbidden_patterns.append("ODS schema mismatch")

    return {
        "file": str(path),
        "target_table": target_table,
        "metadata_column_count": len(metadata_columns),
        "metadata_flag_count": len(metadata_flags),
        "public_insert_column_count": len(public_insert_columns),
        "final_create_column_count": len(final_create_columns),
        "final_insert_column_count": len(final_insert_columns),
        "final_select_alias_count": len(final_select_aliases),
        "missing_from_public_insert": missing_from_public_insert,
        "extra_in_public_insert": extra_in_public_insert,
        "flag_summary": {
            "missing": sum(1 for row in flag_rows if row["status"] == "missing"),
            "empty": sum(1 for row in flag_rows if row["status"] == "empty"),
            "constant": sum(1 for row in flag_rows if row["status"] == "constant"),
            "logic": sum(1 for row in flag_rows if row["status"] == "logic"),
            "hardcoded_98176": sum(1 for row in flag_rows if row["hardcoded_98176"]),
        },
        "flags": flag_rows,
        "forbidden_patterns": forbidden_patterns,
        "ods_schema_summary": {
            "refs": len(ods_schema_refs),
            "mismatches": len(ods_schema_mismatches),
            "unknown_tables": len(ods_unknown_tables),
        },
        "ods_schema_refs": ods_schema_refs,
    }


def markdown_report(results: list[dict[str, Any]]) -> str:
    text = "# HDW 抽取脚本知识库校验报告\n\n"
    text += "## 汇总\n\n"
    text += "| 脚本 | 目标表 | 元数据字段 | INSERT字段 | 缺字段 | flag数 | 空flag | 常量flag | 逻辑flag | 风险 |\n"
    text += "|---|---|---:|---:|---:|---:|---:|---:|---:|---|\n"
    for result in results:
        risk = "; ".join(result["forbidden_patterns"])
        schema_risk = result.get("ods_schema_summary", {}).get("mismatches", 0)
        text += (
            f"| {Path(result['file']).name} | {result['target_table']} | {result['metadata_column_count']} | "
            f"{result['public_insert_column_count']} | {len(result['missing_from_public_insert'])} | "
            f"{result['metadata_flag_count']} | {result['flag_summary']['empty']} | "
            f"{result['flag_summary']['constant']} | {result['flag_summary']['logic']} | {risk}"
            f"{' ODS schema mismatch=' + str(schema_risk) if schema_risk else ''} |\n"
        )
    text += "\n## 需处理的 flag 字段\n\n"
    for result in results:
        problem_flags = [row for row in result["flags"] if row["status"] in {"missing", "empty"}]
        if not problem_flags:
            continue
        text += f"### {result['target_table']}\n\n"
        text += "| 字段 | 状态 | 元数据描述 | 备注/示例 |\n|---|---|---|---|\n"
        for row in problem_flags:
            text += f"| {row['column']} | {row['status']} | {row.get('metadata_comment') or ''} | {row.get('metadata_note') or ''} |\n"
        text += "\n"
    text += "\n## Hardcoded 98176 Flags Requiring KB Completion\n\n"
    text += "`98175` means has data / hit. `98176` means the current logic cannot get data. Direct `'98176' as xxx_flag` must be treated as unresolved logic.\n\n"
    any_hardcoded = False
    for result in results:
        hardcoded_flags = [row for row in result["flags"] if row.get("hardcoded_98176")]
        if not hardcoded_flags:
            continue
        any_hardcoded = True
        text += f"### {result['target_table']}\n\n"
        text += "| Field | Metadata Description | Metadata Note / Missing Source Hint |\n|---|---|---|\n"
        for row in hardcoded_flags:
            text += f"| {row['column']} | {row.get('metadata_comment') or ''} | {row.get('metadata_note') or ''} |\n"
        text += "\n"
    if not any_hardcoded:
        text += "No direct hardcoded `98176` flag expressions found.\n"
    text += "\n## ODS Schema Ownership Check\n\n"
    any_schema_issue = False
    for result in results:
        issue_refs = [row for row in result.get("ods_schema_refs", []) if row["status"] != "ok"]
        if not issue_refs:
            continue
        any_schema_issue = True
        text += f"### {result['target_table']}\n\n"
        text += "| SQL reference | Status | Manifest schemas |\n|---|---|---|\n"
        for row in issue_refs:
            expected = ", ".join(row.get("expected_schemas") or [])
            text += f"| `{row['qualified_name']}` | {row['status']} | {expected} |\n"
        text += "\n"
    if not any_schema_issue:
        text += "All ODS table references match `references/ods-table-manifest/` schema ownership.\n"
    return text


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate HDW SQL scripts against local KB")
    parser.add_argument("--sql-dir", default=str(DEFAULT_SQL_DIR))
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    sql_dir = Path(args.sql_dir)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    hdw_rows = load_jsonl(HDW_FIELDS)
    indicator_rows = load_jsonl(INDICATOR_RECORDS)
    hdw_by_table = metadata_by_table(hdw_rows)
    indicators = indicator_by_code(indicator_rows)
    table_schema_index = load_table_schema_index(ODS_TABLE_SCHEMA_INDEX)

    results = [validate_file(path, hdw_by_table, indicators, table_schema_index) for path in sorted(sql_dir.glob("*.sql"))]
    report = {
        "sql_dir": str(sql_dir),
        "validated_files": len(results),
        "results": results,
    }
    json_path = out_dir / "validation_report.json"
    md_path = out_dir / "validation_report.md"
    json_path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    md_path.write_text(markdown_report(results), encoding="utf-8")
    print(json.dumps({"validated_files": len(results), "json": str(json_path), "markdown": str(md_path)}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
