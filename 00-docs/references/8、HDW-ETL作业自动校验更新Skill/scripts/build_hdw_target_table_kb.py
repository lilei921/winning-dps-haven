#!/usr/bin/env python3
"""Build a local JSONL knowledge base from the HDW target-table workbook."""

from __future__ import annotations

from collections import Counter, defaultdict
from datetime import datetime
import argparse
import json
from pathlib import Path
from typing import Any

import openpyxl


DEFAULT_OUT_DIR = Path(__file__).resolve().parents[1] / "references" / "hdw-target-table-structure"

SHEET_COLUMN_KEYS = [
    [
        "folder_name",
        "domain_name",
        "table_name",
        "table_comment",
        "column_name",
        "column_comment",
        "primary_key",
        "data_type",
        "required",
        "hdw_semantic_mapping",
        "needs_parse",
    ],
    [
        "domain_name",
        "table_name",
        "table_comment",
        "column_name",
        "column_comment",
        "primary_key",
        "data_type",
        "required",
        "hdw_semantic_mapping",
        "needs_parse",
        "encounter_scope",
    ],
    [
        "domain_name",
        "table_name",
        "table_comment",
        "column_name",
        "column_comment",
        "primary_key",
        "data_type",
        "required",
        "hdw_semantic_mapping",
        "needs_parse",
    ],
]


def clean(value: Any) -> Any:
    if value is None:
        return None
    if isinstance(value, str):
        value = value.replace("\r\n", "\n").replace("\r", "\n").strip()
        return value if value else None
    return value


def is_yes(value: Any) -> bool:
    return clean(value) == "是"


def split_mapping(value: Any) -> list[str]:
    if not value:
        return []
    parts = []
    for part in str(value).replace("\n", ";").split(";"):
        part = part.strip()
        if part:
            parts.append(part)
    return parts


def parse_field_notes(text: Any) -> dict[str, str | None]:
    result = {"description": None, "term_or_enum": None, "note_or_example": None}
    if not text:
        return result
    parts = [part.strip() for part in str(text).split("\n") if part and part.strip()]
    if parts:
        result["description"] = parts[0]
    for part in parts[1:]:
        if part.startswith("术语或枚举："):
            result["term_or_enum"] = part.replace("术语或枚举：", "", 1).strip()
        elif part.startswith("注释与示例："):
            result["note_or_example"] = part.replace("注释与示例：", "", 1).strip()
    return result


def workbook_rows(source: Path) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    workbook = openpyxl.load_workbook(source, read_only=True, data_only=True)
    rows: list[dict[str, Any]] = []
    sheet_stats: list[dict[str, Any]] = []
    for sheet_index, worksheet in enumerate(workbook.worksheets):
        if sheet_index >= len(SHEET_COLUMN_KEYS):
            continue
        keys = SHEET_COLUMN_KEYS[sheet_index]
        iterator = worksheet.iter_rows(values_only=True)
        raw_headers = [clean(value) for value in next(iterator)]
        data_rows = 0
        for excel_row_number, values in enumerate(iterator, start=2):
            record = {keys[i]: clean(values[i]) if i < len(values) else None for i in range(len(keys))}
            if not any(record.values()):
                continue
            data_rows += 1
            mapping_entries = split_mapping(record.get("hdw_semantic_mapping"))
            notes = parse_field_notes(record.get("column_comment"))
            rows.append(
                {
                    "source_sheet": worksheet.title,
                    "source_row": excel_row_number,
                    "folder_name": record.get("folder_name"),
                    "domain_name": record.get("domain_name"),
                    "table_name": record.get("table_name"),
                    "table_comment": record.get("table_comment"),
                    "column_name": record.get("column_name"),
                    "column_comment": record.get("column_comment"),
                    "column_description": notes["description"],
                    "term_or_enum": notes["term_or_enum"],
                    "note_or_example": notes["note_or_example"],
                    "primary_key": record.get("primary_key"),
                    "is_primary_key": is_yes(record.get("primary_key")),
                    "data_type": record.get("data_type"),
                    "required": record.get("required"),
                    "is_required": is_yes(record.get("required")),
                    "needs_parse": record.get("needs_parse"),
                    "needs_parse_bool": is_yes(record.get("needs_parse")),
                    "encounter_scope": record.get("encounter_scope"),
                    "hdw_semantic_mapping": record.get("hdw_semantic_mapping"),
                    "mapping_entries": mapping_entries,
                    "mapping_count": len(mapping_entries),
                }
            )
        sheet_stats.append(
            {
                "sheet_name": worksheet.title,
                "columns": len(keys),
                "data_rows": data_rows,
                "headers": raw_headers,
                "normalized_columns": keys,
            }
        )
    return rows, sheet_stats


def build_table_index(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    by_table: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        by_table[row.get("table_name") or "<UNKNOWN_TABLE>"].append(row)

    table_index = []
    for table, items in sorted(by_table.items()):
        domains = sorted({item.get("domain_name") for item in items if item.get("domain_name")})
        comments = [item.get("table_comment") for item in items if item.get("table_comment")]
        source_sheets = sorted({item.get("source_sheet") for item in items if item.get("source_sheet")})
        fields = [
            {
                "column_name": item.get("column_name"),
                "column_description": item.get("column_description"),
                "data_type": item.get("data_type"),
                "is_primary_key": item.get("is_primary_key"),
                "is_required": item.get("is_required"),
                "needs_parse": item.get("needs_parse_bool"),
                "encounter_scope": item.get("encounter_scope"),
                "source_sheet": item.get("source_sheet"),
                "mapping_count": item.get("mapping_count"),
            }
            for item in items
        ]
        table_index.append(
            {
                "table_name": table,
                "table_comment": Counter(comments).most_common(1)[0][0] if comments else None,
                "domains": domains,
                "source_sheets": source_sheets,
                "field_count": len(items),
                "primary_keys": [item.get("column_name") for item in items if item.get("is_primary_key")],
                "required_field_count": sum(1 for item in items if item.get("is_required")),
                "needs_parse_field_count": sum(1 for item in items if item.get("needs_parse_bool")),
                "flag_field_count": sum(
                    1
                    for item in items
                    if (item.get("column_name") or "").endswith("_FLAG") or item.get("source_sheet") == "flag字段"
                ),
                "fields": fields,
            }
        )
    return table_index


def write_json(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n")


def readme_text(source: Path, metadata: dict[str, Any], table_index: list[dict[str, Any]], rows: list[dict[str, Any]]) -> str:
    top_domains = Counter(row.get("domain_name") for row in rows if row.get("domain_name")).most_common(20)
    largest_tables = sorted(table_index, key=lambda row: row["field_count"], reverse=True)[:20]
    text = f"""# HDW 目标表结构知识库

来源文件：`{source.name}`  
生成时间：`{metadata["generated_at"]}`

## 文件说明

- `hdw_target_table_structure.fields.jsonl`：逐字段知识库，一行一个字段记录，最适合模型按行检索和局部读取。
- `hdw_target_table_structure.table_index.json`：按 `table_name` 聚合的表级索引，适合先定位表，再回查字段明细。
- `metadata.json`：来源、生成时间、sheet、行数、字段说明。

## 数据规模

- Sheet 数：{len(metadata["sheet_stats"])}
- 字段记录数：{metadata["row_count"]}
- 表数量：{metadata["table_count"]}
- 业务域数量：{metadata["domain_count"]}

## 原始 Sheet

| Sheet | 数据行数 | 列数 |
|---|---:|---:|
"""
    for sheet in metadata["sheet_stats"]:
        text += f"| {sheet['sheet_name']} | {sheet['data_rows']} | {sheet['columns']} |\n"

    text += """
## JSONL 字段说明

核心字段：

- `source_sheet` / `source_row`：来源 sheet 和 Excel 行号。
- `folder_name`：原始文件夹名，只有完整表结构 sheet 中有。
- `domain_name`：业务域中文名。
- `table_name` / `table_comment`：目标表名和表中文名。
- `column_name` / `column_comment`：字段名和原始字段描述。
- `column_description`：从字段描述第一行提取的简短描述。
- `term_or_enum`：从“术语或枚举”行提取的枚举信息。
- `note_or_example`：从“注释与示例”行提取的说明。
- `data_type`：字段类型和长度。
- `is_primary_key` / `is_required` / `needs_parse_bool`：布尔化标记。
- `hdw_semantic_mapping`：原始 HDW 语义映射文本。
- `mapping_entries` / `mapping_count`：按分号拆分后的映射条目和数量。
- `encounter_scope`：门诊/住院范围，仅部分 sheet 有。

## 建议检索方式

1. 需要查某张表有哪些字段：先读 `table_index.json`，按 `table_name` 精确匹配。
2. 需要查字段完整描述和语义映射：用 `rg '"table_name":"表名"' hdw_target_table_structure.fields.jsonl` 定位 JSONL 行。
3. 需要找某个字段在哪些表出现：用 `rg '"column_name":"字段名"' hdw_target_table_structure.fields.jsonl`。
4. 需要找 flag 字段：优先筛选 `source_sheet="flag字段"` 或 `column_name` 以 `_FLAG` 结尾。

## 业务域 Top 20

| 业务域 | 字段记录数 |
|---|---:|
"""
    for domain, count in top_domains:
        text += f"| {domain} | {count} |\n"

    text += "\n## 字段数最多的表 Top 20\n\n| 表名 | 表中文名 | 字段数 | 主键 |\n|---|---|---:|---|\n"
    for table in largest_tables:
        primary_keys = ", ".join(table["primary_keys"]) if table["primary_keys"] else ""
        text += f"| {table['table_name']} | {table.get('table_comment') or ''} | {table['field_count']} | {primary_keys} |\n"
    return text


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    rows, sheet_stats = workbook_rows(source)
    table_index = build_table_index(rows)

    fields_path = out_dir / "hdw_target_table_structure.fields.jsonl"
    table_index_path = out_dir / "hdw_target_table_structure.table_index.json"
    metadata_path = out_dir / "metadata.json"
    readme_path = out_dir / "README.md"

    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "format_version": 1,
        "sheet_stats": sheet_stats,
        "row_count": len(rows),
        "table_count": len(table_index),
        "domain_count": len({row.get("domain_name") for row in rows if row.get("domain_name")}),
        "columns": list(rows[0].keys()) if rows else [],
        "files": {
            "fields_jsonl": str(fields_path),
            "table_index_json": str(table_index_path),
            "readme_md": str(readme_path),
        },
    }

    write_jsonl(fields_path, rows)
    write_json(table_index_path, table_index)
    write_json(metadata_path, metadata)
    readme_path.write_text(readme_text(source, metadata, table_index, rows), encoding="utf-8")
    return {
        "source": str(source),
        "out_dir": str(out_dir),
        "rows": metadata["row_count"],
        "tables": metadata["table_count"],
        "domains": metadata["domain_count"],
        "files": [path.name for path in sorted(out_dir.iterdir())],
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Build HDW target-table local knowledge base from xlsx")
    parser.add_argument("--source", help="source xlsx; defaults to Desktop/HDW*.xlsx")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    return parser


def main() -> int:
    args = build_parser().parse_args()
    if args.source:
        source = Path(args.source)
    else:
        source = next(path for path in (Path.home() / "Desktop").glob("*.xlsx") if path.name.startswith("HDW"))
    result = build(source, Path(args.out_dir))
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
