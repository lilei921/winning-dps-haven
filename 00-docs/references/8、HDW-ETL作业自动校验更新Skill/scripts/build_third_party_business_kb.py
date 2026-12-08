#!/usr/bin/env python3
"""Build a local KB from the third-party business result-table dictionary."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from datetime import datetime
import json
from pathlib import Path
import re
from typing import Any

from openpyxl import load_workbook


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = Path.home() / "Desktop" / "三方业务数据字典.xlsx"
DEFAULT_OUT_DIR = ROOT / "references" / "third-party-business-metadata"

COLUMN_MAP = {
    "schema": "schema_name",
    "表名": "table_name",
    "表中文说明": "table_comment",
    "字段序号": "column_order",
    "字段名": "column_name",
    "字段类型": "data_type",
    "是否主键": "primary_key",
    "是否可为空": "nullable",
    "默认值": "default_value",
    "字段中文说明": "column_comment",
    "是否直接关联字段": "direct_relation",
    "直接关联目标ODS": "direct_target_ods",
    "直接关联目标表": "direct_target_table",
    "直接关联目标字段": "direct_target_column",
    "直接关联类型": "direct_relation_type",
    "直接关联关系说明": "direct_relation_comment",
    "来源脚本": "source_script",
    "表定义行号": "table_definition_line",
    "字段定义行号": "column_definition_line",
    "是否AI生成字段中文名": "ai_generated_column_comment",
}

RESULT_TABLE_RE = re.compile(
    r"(_QCTAG_|_RPT$|_REPORT$|_REPORT_|_RESULT$|_RESULT_|_RSLT_|_REC$|_FOLLOWUP$|_MAIN$)",
    re.IGNORECASE,
)
RESULT_COMMENT_RE = re.compile(r"(结果|报告|记录|随访|统计|首页|质控|标签)")
NON_RESULT_TABLE_RE = re.compile(r"^(DICT_|.*_DICT_|.*_X_|.*_MAPPING$|.*_TYPE$|.*_SET$)", re.IGNORECASE)
NON_RESULT_COMMENT_RE = re.compile(r"(字典|类别|类型|组套|关联表|映射)")


def clean(value: Any) -> Any:
    if value is None:
        return None
    if isinstance(value, str):
        value = value.replace("\r\n", "\n").replace("\r", "\n").strip()
        return value if value else None
    return value


def is_yes(value: Any) -> bool:
    return clean(value) == "是"


def to_int(value: Any) -> int | None:
    value = clean(value)
    if value is None:
        return None
    try:
        return int(float(str(value)))
    except ValueError:
        return None


def default_source() -> Path:
    if DEFAULT_SOURCE.exists():
        return DEFAULT_SOURCE
    matches = sorted((Path.home() / "Desktop").glob("*三方*业务*数据字典*.xlsx"))
    if not matches:
        raise FileNotFoundError("Cannot find third-party business dictionary xlsx on Desktop")
    return matches[0]


def normalize_header(value: Any) -> str:
    return str(value or "").strip()


def read_xlsx_rows(source: Path, sheet_name: str | None = None) -> list[dict[str, Any]]:
    workbook = load_workbook(source, read_only=True, data_only=True)
    try:
        worksheet = workbook[sheet_name] if sheet_name else workbook[workbook.sheetnames[0]]
        raw_rows = worksheet.iter_rows(values_only=True)
        try:
            headers = [normalize_header(value) for value in next(raw_rows)]
        except StopIteration:
            return []
        mapped_headers = [COLUMN_MAP.get(header, header) for header in headers]

        rows: list[dict[str, Any]] = []
        for source_row, raw in enumerate(raw_rows, start=2):
            if not any(clean(value) is not None for value in raw):
                continue
            normalized = {mapped_headers[index]: clean(value) for index, value in enumerate(raw) if index < len(mapped_headers)}
            schema_name = normalized.get("schema_name")
            table_name = normalized.get("table_name")
            column_name = normalized.get("column_name")
            if not table_name or not column_name:
                continue
            row = {
                "source_row": source_row,
                "schema_name": schema_name,
                "table_name": table_name,
                "qualified_table_name": f"{schema_name}.{table_name}" if schema_name else str(table_name),
                "table_comment": normalized.get("table_comment"),
                "column_order": to_int(normalized.get("column_order")),
                "column_name": column_name,
                "data_type": normalized.get("data_type"),
                "primary_key": normalized.get("primary_key"),
                "is_primary_key": is_yes(normalized.get("primary_key")),
                "nullable": normalized.get("nullable"),
                "is_nullable": is_yes(normalized.get("nullable")),
                "default_value": normalized.get("default_value"),
                "column_comment": normalized.get("column_comment"),
                "direct_relation": normalized.get("direct_relation"),
                "has_direct_relation": is_yes(normalized.get("direct_relation")),
                "direct_target_ods": normalized.get("direct_target_ods"),
                "direct_target_table": normalized.get("direct_target_table"),
                "direct_target_column": normalized.get("direct_target_column"),
                "direct_relation_type": normalized.get("direct_relation_type"),
                "direct_relation_comment": normalized.get("direct_relation_comment"),
                "source_script": normalized.get("source_script"),
                "table_definition_line": to_int(normalized.get("table_definition_line")),
                "column_definition_line": to_int(normalized.get("column_definition_line")),
                "ai_generated_column_comment": normalized.get("ai_generated_column_comment"),
                "is_ai_generated_column_comment": is_yes(normalized.get("ai_generated_column_comment")),
            }
            rows.append(row)
        return rows
    finally:
        workbook.close()


def is_result_table(table_name: str, table_comment: str | None) -> bool:
    upper_name = table_name.upper()
    comment = table_comment or ""
    if NON_RESULT_TABLE_RE.search(upper_name) and not RESULT_TABLE_RE.search(upper_name):
        return False
    if NON_RESULT_COMMENT_RE.search(comment) and not RESULT_COMMENT_RE.search(comment):
        return False
    return bool(RESULT_TABLE_RE.search(upper_name) or RESULT_COMMENT_RE.search(comment))


def result_table_reason(table_name: str, table_comment: str | None) -> str | None:
    reasons = []
    if RESULT_TABLE_RE.search(table_name):
        reasons.append("table_name_pattern")
    if RESULT_COMMENT_RE.search(table_comment or ""):
        reasons.append("table_comment_pattern")
    return ",".join(reasons) or None


def build_table_rows(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    grouped: dict[tuple[str | None, str], list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        grouped[(row.get("schema_name"), row["table_name"])].append(row)

    tables: list[dict[str, Any]] = []
    for (schema_name, table_name), items in sorted(grouped.items(), key=lambda pair: (pair[0][0] or "", pair[0][1])):
        comments = [item.get("table_comment") for item in items if item.get("table_comment")]
        table_comment = Counter(comments).most_common(1)[0][0] if comments else None
        source_scripts = sorted({item.get("source_script") for item in items if item.get("source_script")})
        qualified = f"{schema_name}.{table_name}" if schema_name else table_name
        result_table = is_result_table(table_name, table_comment)
        tables.append(
            {
                "schema_name": schema_name,
                "table_name": table_name,
                "qualified_table_name": qualified,
                "table_comment": table_comment,
                "field_count": len(items),
                "primary_keys": [item["column_name"] for item in items if item.get("is_primary_key")],
                "nullable_field_count": sum(1 for item in items if item.get("is_nullable")),
                "commented_field_count": sum(1 for item in items if item.get("column_comment")),
                "direct_relation_field_count": sum(1 for item in items if item.get("has_direct_relation")),
                "ai_generated_comment_count": sum(1 for item in items if item.get("is_ai_generated_column_comment")),
                "source_scripts": source_scripts,
                "table_definition_lines": sorted(
                    {item.get("table_definition_line") for item in items if item.get("table_definition_line") is not None}
                ),
                "is_result_table": result_table,
                "result_table_reason": result_table_reason(table_name, table_comment) if result_table else None,
            }
        )
    return tables


def build_indexes(rows: list[dict[str, Any]], tables: list[dict[str, Any]]) -> tuple[dict[str, Any], dict[str, Any], dict[str, Any]]:
    table_index = {table["qualified_table_name"].lower(): table for table in tables}
    result_table_index = {
        table["qualified_table_name"].lower(): table
        for table in tables
        if table.get("is_result_table")
    }
    column_index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        column_index[row["column_name"].lower()].append(
            {
                "schema_name": row.get("schema_name"),
                "table_name": row["table_name"],
                "qualified_table_name": row["qualified_table_name"],
                "table_comment": row.get("table_comment"),
                "column_name": row["column_name"],
                "column_comment": row.get("column_comment"),
                "data_type": row.get("data_type"),
                "is_primary_key": row.get("is_primary_key"),
                "is_result_table": row["qualified_table_name"].lower() in result_table_index,
                "source_script": row.get("source_script"),
            }
        )
    return table_index, dict(sorted(column_index.items())), result_table_index


def build_relation_index(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    relations = []
    for row in rows:
        if not row.get("has_direct_relation"):
            continue
        relations.append(
            {
                "source_schema": row.get("schema_name"),
                "source_table": row.get("table_name"),
                "source_column": row.get("column_name"),
                "source_qualified_table_name": row.get("qualified_table_name"),
                "target_ods": row.get("direct_target_ods"),
                "target_table": row.get("direct_target_table"),
                "target_column": row.get("direct_target_column"),
                "relation_type": row.get("direct_relation_type"),
                "relation_comment": row.get("direct_relation_comment"),
                "source_script": row.get("source_script"),
                "source_row": row.get("source_row"),
            }
        )
    return relations


def write_json(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n")


def write_readme(out_dir: Path, source: Path, metadata: dict[str, Any], tables: list[dict[str, Any]]) -> None:
    schema_counts = Counter(table.get("schema_name") for table in tables if table.get("schema_name"))
    largest_tables = sorted(tables, key=lambda row: row["field_count"], reverse=True)[:20]
    result_tables = [table for table in tables if table.get("is_result_table")]
    text = f"""# 三方业务数据字典知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自桌面 `三方业务数据字典.xlsx`。当 HDW 抽取逻辑涉及三方业务系统时，应优先查看本知识库，并优先从三方业务结果表取数；只有结果表缺失必要字段或语义证据不足时，才回退到原始业务过程表，并在交付说明中写明原因。

## 文件说明

- `third_party_business_metadata.fields.jsonl`：逐字段明细，一行一个字段。
- `third_party_business_metadata.tables.jsonl`：逐表概要，一行一张表。
- `third_party_business_metadata.table_index.json`：按 `schema.table` 建立表索引。
- `third_party_business_metadata.column_index.json`：按字段名反查字段出现位置。
- `third_party_business_metadata.relation_index.json`：直接关联字段索引，记录三方字段到目标 ODS/表/字段的关系。
- `third_party_business_metadata.result_table_index.json`：按表名/表注释规则识别出的三方结果表索引。
- `metadata.json`：来源、生成时间、表/字段规模、结果表数量等元数据。

## 复用规则

1. 涉及三方业务系统时，先查 `third_party_business_metadata.result_table_index.json`，优先选择三方结果表。
2. 结果表字段不足时，再查 `fields.jsonl` 和 `column_index.json` 寻找字段证据；不要仅凭字段名猜测映射。
3. `direct_relation_index.json` 里的三方到 ODS 关系可作为落地链路证据，但不能替代字段语义核对。
4. 三方表都来自中间库 `public` schema；写 HDW SQL 时仍需按实际落地库/schema 使用完整限定名。
5. 如果选择非结果表作为来源，必须说明结果表为什么不可用。

## 数据规模

- 表数量：{metadata["table_count"]}
- 字段数量：{metadata["field_count"]}
- 结果表数量：{metadata["result_table_count"]}
- 直接关联字段数量：{metadata["direct_relation_count"]}
- 有字段中文说明的字段数量：{metadata["commented_field_count"]}

## Schema 分布

| schema | 表数量 |
|---|---:|
"""
    for schema_name, count in schema_counts.most_common():
        text += f"| `{schema_name}` | {count} |\n"

    text += "\n## 字段数最多的表 Top 20\n\n| 表 | 中文说明 | 字段数 | 主键 | 是否结果表 |\n|---|---|---:|---|---|\n"
    for table in largest_tables:
        text += (
            f"| `{table['qualified_table_name']}` | {table.get('table_comment') or ''} | "
            f"{table['field_count']} | {', '.join(table.get('primary_keys') or [])} | "
            f"{'是' if table.get('is_result_table') else '否'} |\n"
        )

    text += "\n## 结果表样例 Top 30\n\n| 表 | 中文说明 | 字段数 | 识别原因 |\n|---|---|---:|---|\n"
    for table in sorted(result_tables, key=lambda row: row["qualified_table_name"])[:30]:
        text += (
            f"| `{table['qualified_table_name']}` | {table.get('table_comment') or ''} | "
            f"{table['field_count']} | {table.get('result_table_reason') or ''} |\n"
        )

    (out_dir / "README.md").write_text(text, encoding="utf-8")


def build(source: Path, out_dir: Path, sheet_name: str | None = None) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    rows = read_xlsx_rows(source, sheet_name=sheet_name)
    tables = build_table_rows(rows)
    table_index, column_index, result_table_index = build_indexes(rows, tables)
    relations = build_relation_index(rows)

    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "format_version": 1,
        "field_count": len(rows),
        "table_count": len(tables),
        "schema_count": len({row.get("schema_name") for row in rows if row.get("schema_name")}),
        "result_table_count": len(result_table_index),
        "direct_relation_count": len(relations),
        "commented_field_count": sum(1 for row in rows if row.get("column_comment")),
        "source_script_counts": Counter(row.get("source_script") for row in rows if row.get("source_script")),
        "files": {
            "fields_jsonl": "third_party_business_metadata.fields.jsonl",
            "tables_jsonl": "third_party_business_metadata.tables.jsonl",
            "table_index_json": "third_party_business_metadata.table_index.json",
            "column_index_json": "third_party_business_metadata.column_index.json",
            "relation_index_json": "third_party_business_metadata.relation_index.json",
            "result_table_index_json": "third_party_business_metadata.result_table_index.json",
            "readme_md": "README.md",
        },
    }

    write_jsonl(out_dir / "third_party_business_metadata.fields.jsonl", rows)
    write_jsonl(out_dir / "third_party_business_metadata.tables.jsonl", tables)
    write_json(out_dir / "third_party_business_metadata.table_index.json", table_index)
    write_json(out_dir / "third_party_business_metadata.column_index.json", column_index)
    write_json(out_dir / "third_party_business_metadata.relation_index.json", relations)
    write_json(out_dir / "third_party_business_metadata.result_table_index.json", result_table_index)
    write_json(out_dir / "metadata.json", metadata)
    write_readme(out_dir, source, metadata, tables)
    return metadata


def main() -> int:
    parser = argparse.ArgumentParser(description="Build third-party business metadata KB from Excel")
    parser.add_argument("--source", default=str(default_source()))
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    parser.add_argument("--sheet-name")
    args = parser.parse_args()

    metadata = build(Path(args.source), Path(args.out_dir), sheet_name=args.sheet_name)
    print(json.dumps(metadata, ensure_ascii=False, indent=2, default=dict))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
