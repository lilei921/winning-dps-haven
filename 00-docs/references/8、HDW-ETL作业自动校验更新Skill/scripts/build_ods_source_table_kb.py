#!/usr/bin/env python3
"""Build a local JSONL knowledge base from the ODS source-table CSV."""

from __future__ import annotations

from collections import Counter, defaultdict
from datetime import datetime
import argparse
import csv
import json
from pathlib import Path
from typing import Any


DEFAULT_OUT_DIR = Path(__file__).resolve().parents[1] / "references" / "ods-source-table-structure"

COLUMN_MAP = {
    "ODS": "ods_name",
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
        return int(str(value))
    except ValueError:
        return None


def read_csv_rows(source: Path) -> list[dict[str, Any]]:
    with source.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        rows = []
        for source_row, raw in enumerate(reader, start=2):
            normalized = {COLUMN_MAP.get(key, key): clean(value) for key, value in raw.items()}
            row = {
                "source_row": source_row,
                "ods_name": normalized.get("ods_name"),
                "table_name": normalized.get("table_name"),
                "table_comment": normalized.get("table_comment"),
                "column_order": to_int(normalized.get("column_order")),
                "column_name": normalized.get("column_name"),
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


def build_table_index(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    by_table: dict[tuple[str | None, str | None], list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        by_table[(row.get("ods_name"), row.get("table_name"))].append(row)

    table_index = []
    for (ods_name, table_name), items in sorted(by_table.items(), key=lambda pair: (pair[0][0] or "", pair[0][1] or "")):
        comments = [item.get("table_comment") for item in items if item.get("table_comment")]
        source_scripts = sorted({item.get("source_script") for item in items if item.get("source_script")})
        fields = [
            {
                "column_order": item.get("column_order"),
                "column_name": item.get("column_name"),
                "column_comment": item.get("column_comment"),
                "data_type": item.get("data_type"),
                "is_primary_key": item.get("is_primary_key"),
                "is_nullable": item.get("is_nullable"),
                "default_value": item.get("default_value"),
                "has_direct_relation": item.get("has_direct_relation"),
                "direct_target_ods": item.get("direct_target_ods"),
                "direct_target_table": item.get("direct_target_table"),
                "direct_target_column": item.get("direct_target_column"),
                "source_script": item.get("source_script"),
                "column_definition_line": item.get("column_definition_line"),
            }
            for item in sorted(items, key=lambda item: item.get("column_order") or 0)
        ]
        table_index.append(
            {
                "ods_name": ods_name,
                "table_name": table_name,
                "table_comment": Counter(comments).most_common(1)[0][0] if comments else None,
                "field_count": len(items),
                "primary_keys": [item.get("column_name") for item in items if item.get("is_primary_key")],
                "nullable_field_count": sum(1 for item in items if item.get("is_nullable")),
                "direct_relation_field_count": sum(1 for item in items if item.get("has_direct_relation")),
                "ai_generated_comment_count": sum(1 for item in items if item.get("is_ai_generated_column_comment")),
                "source_scripts": source_scripts,
                "table_definition_lines": sorted(
                    {item.get("table_definition_line") for item in items if item.get("table_definition_line") is not None}
                ),
                "fields": fields,
            }
        )
    return table_index


def build_relation_index(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    relations = []
    for row in rows:
        if not row.get("has_direct_relation"):
            continue
        relations.append(
            {
                "source_ods": row.get("ods_name"),
                "source_table": row.get("table_name"),
                "source_column": row.get("column_name"),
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


def readme_text(
    source: Path,
    metadata: dict[str, Any],
    table_index: list[dict[str, Any]],
    rows: list[dict[str, Any]],
    relations: list[dict[str, Any]],
) -> str:
    ods_counts = Counter(row.get("ods_name") for row in rows if row.get("ods_name")).most_common()
    largest_tables = sorted(table_index, key=lambda row: row["field_count"], reverse=True)[:20]
    text = f"""# ODS 数据源表结构知识库

来源文件：`{source.name}`  
生成时间：`{metadata["generated_at"]}`

## 文件说明

- `ods_source_table_structure.fields.jsonl`：逐字段知识库，一行一个 ODS 字段记录，最适合模型按行检索。
- `ods_source_table_structure.table_index.json`：按 `ods_name + table_name` 聚合的表级索引。
- `ods_source_table_structure.relation_index.json`：直接关联字段索引，记录源字段到目标 ODS/表/字段。
- `metadata.json`：来源、生成时间、字段规模和列说明。

## 数据规模

- 字段记录数：{metadata["row_count"]}
- ODS 数量：{metadata["ods_count"]}
- 表数量：{metadata["table_count"]}
- 直接关联字段数：{len(relations)}

## JSONL 字段说明

核心字段：

- `ods_name`：ODS 数据源/库名。
- `table_name` / `table_comment`：源表名和表中文说明。
- `column_order` / `column_name` / `column_comment`：字段序号、字段名、字段中文说明。
- `data_type`：字段类型。
- `is_primary_key`：是否主键。
- `is_nullable`：是否可为空。
- `default_value`：默认值。
- `has_direct_relation`：是否直接关联字段。
- `direct_target_ods` / `direct_target_table` / `direct_target_column`：直接关联目标。
- `direct_relation_type` / `direct_relation_comment`：关联类型和关系说明。
- `source_script`：来源脚本。
- `table_definition_line` / `column_definition_line`：表定义和字段定义行号。
- `is_ai_generated_column_comment`：字段中文名是否 AI 生成。

## 建议检索方式

1. 查某张表结构：先读 `table_index.json`，按 `ods_name + table_name` 精确匹配。
2. 查字段明细：用 `rg '"table_name":"表名"' ods_source_table_structure.fields.jsonl`。
3. 查字段出现位置：用 `rg '"column_name":"字段名"' ods_source_table_structure.fields.jsonl`。
4. 查直接关联：优先读 `relation_index.json`，或筛选 `has_direct_relation=true`。

## ODS 分布

| ODS | 字段记录数 |
|---|---:|
"""
    for ods_name, count in ods_counts:
        text += f"| {ods_name} | {count} |\n"

    text += "\n## 字段数最多的表 Top 20\n\n| ODS | 表名 | 表中文说明 | 字段数 | 主键 |\n|---|---|---|---:|---|\n"
    for table in largest_tables:
        primary_keys = ", ".join(table["primary_keys"]) if table["primary_keys"] else ""
        text += (
            f"| {table.get('ods_name') or ''} | {table.get('table_name') or ''} | "
            f"{table.get('table_comment') or ''} | {table['field_count']} | {primary_keys} |\n"
        )
    return text


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    rows = read_csv_rows(source)
    table_index = build_table_index(rows)
    relations = build_relation_index(rows)

    fields_path = out_dir / "ods_source_table_structure.fields.jsonl"
    table_index_path = out_dir / "ods_source_table_structure.table_index.json"
    relation_index_path = out_dir / "ods_source_table_structure.relation_index.json"
    metadata_path = out_dir / "metadata.json"
    readme_path = out_dir / "README.md"

    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "format_version": 1,
        "encoding": "utf-8-sig",
        "delimiter": ",",
        "row_count": len(rows),
        "ods_count": len({row.get("ods_name") for row in rows if row.get("ods_name")}),
        "table_count": len(table_index),
        "relation_count": len(relations),
        "columns": list(rows[0].keys()) if rows else [],
        "files": {
            "fields_jsonl": str(fields_path),
            "table_index_json": str(table_index_path),
            "relation_index_json": str(relation_index_path),
            "readme_md": str(readme_path),
        },
    }

    write_jsonl(fields_path, rows)
    write_json(table_index_path, table_index)
    write_json(relation_index_path, relations)
    write_json(metadata_path, metadata)
    readme_path.write_text(readme_text(source, metadata, table_index, rows, relations), encoding="utf-8")
    return {
        "source": str(source),
        "out_dir": str(out_dir),
        "rows": metadata["row_count"],
        "ods": metadata["ods_count"],
        "tables": metadata["table_count"],
        "relations": metadata["relation_count"],
        "files": [path.name for path in sorted(out_dir.iterdir())],
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Build ODS source-table local knowledge base from CSV")
    parser.add_argument("--source", help="source csv; defaults to Desktop/ODS*.csv")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    return parser


def main() -> int:
    args = build_parser().parse_args()
    if args.source:
        source = Path(args.source)
    else:
        source = next(path for path in (Path.home() / "Desktop").glob("*.csv") if path.name.startswith("ODS"))
    result = build(source, Path(args.out_dir))
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
