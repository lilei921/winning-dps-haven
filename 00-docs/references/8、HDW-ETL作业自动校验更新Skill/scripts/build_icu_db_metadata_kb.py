#!/usr/bin/env python3
"""Build a local KB from the ICU metadata CSV."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
from datetime import datetime
import json
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT_DIR = ROOT / "references" / "icu-db-metadata"

COLUMN_MAP = {
    "ODS": "source_schema",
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
    "直接关联目标ODS": "direct_target_schema",
    "直接关联目标表": "direct_target_table",
    "直接关联目标字段": "direct_target_column",
    "直接关联类型": "direct_relation_type",
    "直接关联关系说明": "direct_relation_comment",
    "来源脚本": "source_script",
    "表定义行号": "table_definition_line",
    "字段定义行号": "column_definition_line",
    "是否AI生成字段中文名": "ai_generated_column_comment",
}


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    preferred = desktop / "重症表结构说明.csv"
    if preferred.exists():
        return preferred
    matches = sorted(desktop.glob("*重症*表结构*.csv")) + sorted(desktop.glob("*ICU*表结构*.csv"))
    if not matches:
        raise FileNotFoundError("Cannot find ICU metadata CSV on Desktop")
    return matches[0]


def clean(value: Any) -> Any:
    if value is None:
        return None
    if isinstance(value, str):
        value = value.replace("\r\n", "\n").replace("\r", "\n").strip()
        return value or None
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


def read_rows(source: Path) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    with source.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        for source_row, raw in enumerate(reader, start=2):
            normalized = {COLUMN_MAP.get(key, key): clean(value) for key, value in raw.items()}
            source_schema = normalized.get("source_schema")
            table_name = normalized.get("table_name")
            column_name = normalized.get("column_name")
            row = {
                "source_file": str(source),
                "source_row": source_row,
                "source_schema": source_schema,
                "table_name": table_name,
                "qualified_table_name": f"{source_schema}.{table_name}" if source_schema and table_name else table_name,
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
                "direct_target_schema": normalized.get("direct_target_schema"),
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


def build_table_index(rows: list[dict[str, Any]]) -> dict[str, dict[str, Any]]:
    grouped: dict[tuple[str | None, str | None], list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        grouped[(row.get("source_schema"), row.get("table_name"))].append(row)

    index: dict[str, dict[str, Any]] = {}
    for (source_schema, table_name), items in sorted(grouped.items(), key=lambda pair: (pair[0][0] or "", pair[0][1] or "")):
        comments = [item.get("table_comment") for item in items if item.get("table_comment")]
        source_scripts = sorted({item.get("source_script") for item in items if item.get("source_script")})
        qualified = f"{source_schema}.{table_name}" if source_schema and table_name else table_name or ""
        fields = []
        for item in sorted(items, key=lambda item: item.get("column_order") or 0):
            fields.append(
                {
                    "column_order": item.get("column_order"),
                    "column_name": item.get("column_name"),
                    "column_comment": item.get("column_comment"),
                    "data_type": item.get("data_type"),
                    "is_primary_key": item.get("is_primary_key"),
                    "is_nullable": item.get("is_nullable"),
                    "default_value": item.get("default_value"),
                    "has_direct_relation": item.get("has_direct_relation"),
                    "direct_target_schema": item.get("direct_target_schema"),
                    "direct_target_table": item.get("direct_target_table"),
                    "direct_target_column": item.get("direct_target_column"),
                    "source_script": item.get("source_script"),
                    "column_definition_line": item.get("column_definition_line"),
                }
            )
        index[qualified.lower()] = {
            "source_schema": source_schema,
            "table_name": table_name,
            "qualified_table_name": qualified,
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
    return index


def build_column_index(rows: list[dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        column_name = row.get("column_name")
        if not column_name:
            continue
        index[column_name.lower()].append(
            {
                "source_schema": row.get("source_schema"),
                "table_name": row.get("table_name"),
                "qualified_table_name": row.get("qualified_table_name"),
                "column_name": column_name,
                "column_comment": row.get("column_comment"),
                "data_type": row.get("data_type"),
                "is_primary_key": row.get("is_primary_key"),
                "source_script": row.get("source_script"),
            }
        )
    return dict(sorted(index.items()))


def build_relation_index(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    relations = []
    for row in rows:
        if not row.get("has_direct_relation"):
            continue
        relations.append(
            {
                "source_schema": row.get("source_schema"),
                "source_table": row.get("table_name"),
                "source_column": row.get("column_name"),
                "target_schema": row.get("direct_target_schema"),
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


def write_readme(out_dir: Path, source: Path, metadata: dict[str, Any], table_index: dict[str, dict[str, Any]]) -> None:
    largest_tables = sorted(table_index.values(), key=lambda row: row["field_count"], reverse=True)[:20]
    text = f"""# 重症 ICU 业务系统元数据知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自重症 ICU 业务系统表结构说明，用于生成、校验和修复重症、ICU、危重症质控相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、字段中文说明和直接关联关系。

## 文件说明

- `icu_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `icu_db_metadata.table_index.json`：按 `source_schema.table_name` 建立的表级索引。
- `icu_db_metadata.column_index.json`：按字段名反查出现在哪些 ICU 表。
- `icu_db_metadata.relation_index.json`：直接关联字段索引。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 字段记录数：{metadata["field_count"]}
- 表数量：{metadata["table_count"]}
- source schema 数量：{metadata["source_schema_count"]}
- 直接关联字段数：{metadata["direct_relation_count"]}
- AI 生成字段中文名数：{metadata["ai_generated_comment_count"]}

## 复用规则

1. 生成或修复重症 ICU 相关逻辑前，先查 `icu_db_metadata.table_index.json` 和 `icu_db_metadata.fields.jsonl`。
2. 不要只凭字段名猜逻辑；必须结合字段中文说明、字段类型、主键、直接关联关系和业务上下文。
3. 该知识库证明 ICU 源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果 ICU 源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
"""
    for row in largest_tables:
        text += (
            f"| `{row['qualified_table_name']}` | {row.get('table_comment') or ''} | "
            f"{row['field_count']} | {', '.join(row.get('primary_keys') or [])} |\n"
        )
    out_dir.joinpath("README.md").write_text(text, encoding="utf-8")


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    rows = read_rows(source)
    table_index = build_table_index(rows)
    column_index = build_column_index(rows)
    relation_index = build_relation_index(rows)
    out_dir.mkdir(parents=True, exist_ok=True)

    source_schema_values = sorted({row.get("source_schema") for row in rows if row.get("source_schema")})
    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "field_count": len(rows),
        "table_count": len(table_index),
        "source_schema_count": len(source_schema_values),
        "source_schemas": source_schema_values,
        "direct_relation_count": len(relation_index),
        "ai_generated_comment_count": sum(1 for row in rows if row.get("is_ai_generated_column_comment")),
        "data_type_counts": Counter(row.get("data_type") for row in rows if row.get("data_type")).most_common(),
        "source_script_counts": Counter(row.get("source_script") for row in rows if row.get("source_script")).most_common(),
        "column_map": COLUMN_MAP,
    }

    write_jsonl(out_dir / "icu_db_metadata.fields.jsonl", rows)
    write_json(out_dir / "icu_db_metadata.table_index.json", table_index)
    write_json(out_dir / "icu_db_metadata.column_index.json", column_index)
    write_json(out_dir / "icu_db_metadata.relation_index.json", relation_index)
    write_json(out_dir / "metadata.json", metadata)
    write_readme(out_dir, source, metadata, table_index)
    return metadata


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=None)
    parser.add_argument("--out-dir", type=Path, default=DEFAULT_OUT_DIR)
    args = parser.parse_args()

    source = args.source or default_source()
    metadata = build(source, args.out_dir)
    print(json.dumps(metadata, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
