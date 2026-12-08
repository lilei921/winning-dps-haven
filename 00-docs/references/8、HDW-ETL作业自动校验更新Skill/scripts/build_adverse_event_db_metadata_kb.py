#!/usr/bin/env python3
"""Build a local KB from the Winning adverse-event management DOCX dictionary."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from datetime import datetime
import json
from pathlib import Path
import re
from typing import Any
import xml.etree.ElementTree as ET
import zipfile


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT_DIR = ROOT / "references" / "adverse-event-db-metadata"
SOURCE_SYSTEM = "卫宁医院安全（不良）事件管理软件(V5.5)"
SOURCE_SCHEMA = "wn_aers"
WORD_NS = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
FIELD_HEADER = ["字段名称", "中文名称", "数据类型", "可空", "主键", "备注"]
TITLE_PREFIX_RE = re.compile(r"^(?:\d+(?:\.\d+)*\.?\s*)?(?P<text>.+?)$")
TABLE_AT_END_RE = re.compile(r"^(?P<comment>.*?)(?P<table>[A-Za-z][A-Za-z0-9_]*)(?:\d+)?$")


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    root_matches = [
        path
        for path in sorted(desktop.glob("*.docx"))
        if "V5.5" in path.name and not path.name.startswith("~$")
    ]
    recursive_matches = [
        path
        for path in sorted(desktop.rglob("*.docx"))
        if "V5.5" in path.name and not path.name.startswith("~$")
    ]
    matches = root_matches or recursive_matches
    if not matches:
        raise FileNotFoundError("Cannot find adverse-event data dictionary DOCX on Desktop")
    return matches[0]


def cell_text(cell: ET.Element) -> str:
    return "".join(node.text or "" for node in cell.findall(".//w:t", WORD_NS)).strip()


def paragraph_text(paragraph: ET.Element) -> str:
    return "".join(node.text or "" for node in paragraph.findall(".//w:t", WORD_NS)).strip()


def table_rows(table: ET.Element) -> list[list[str]]:
    rows: list[list[str]] = []
    for row in table.findall("./w:tr", WORD_NS):
        rows.append([cell_text(cell) for cell in row.findall("./w:tc", WORD_NS)])
    return rows


def is_yes(value: str | None) -> bool:
    return (value or "").strip().lower() in {"是", "y", "yes", "1", "true", "√", "主键"}


def is_field_table(rows: list[list[str]]) -> bool:
    return bool(rows and rows[0][: len(FIELD_HEADER)] == FIELD_HEADER)


def clean_table_comment(value: str) -> str:
    value = re.sub(r"^【未找到】\s*", "", value.strip())
    value = value.strip(" ：:　")
    if not value or set(value) == {"?"}:
        return ""
    return value


def clean_table_name(value: str) -> str:
    # TOC entries append the page number directly after the table name, e.g. AERS_EVENT12.
    return re.sub(r"\d+$", "", value.strip())


def parse_title(text: str) -> dict[str, str] | None:
    prefix_match = TITLE_PREFIX_RE.match(text.strip())
    if not prefix_match:
        return None
    match = TABLE_AT_END_RE.match(prefix_match.group("text").strip())
    if not match:
        return None
    table_name = clean_table_name(match.group("table"))
    if not table_name:
        return None
    return {
        "table_name": table_name,
        "table_comment": clean_table_comment(match.group("comment")),
    }


def parse_docx(source: Path) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    with zipfile.ZipFile(source) as package:
        document = package.read("word/document.xml")
    root = ET.fromstring(document)
    body = root.find(".//w:body", WORD_NS)
    if body is None:
        raise ValueError("DOCX document body not found")

    current_title: dict[str, str] | None = None
    tables: list[dict[str, Any]] = []
    fields: list[dict[str, Any]] = []
    seen_tables: set[str] = set()

    for child in body:
        tag = child.tag.rsplit("}", 1)[-1]
        if tag == "p":
            text = paragraph_text(child)
            title = parse_title(text) if text else None
            if title:
                current_title = title
            continue

        if tag != "tbl":
            continue
        rows = table_rows(child)
        if not is_field_table(rows) or not current_title:
            continue

        current_table = current_title
        current_title = None
        table_name = current_table["table_name"]
        table_comment = current_table["table_comment"]
        qualified = f"{SOURCE_SCHEMA}.{table_name}"
        table_order = len(tables) + 1
        field_rows: list[dict[str, Any]] = []
        primary_keys: list[str] = []

        for raw in rows[1:]:
            cells = (raw + [""] * len(FIELD_HEADER))[: len(FIELD_HEADER)]
            column_name, column_comment, data_type, nullable, primary_key, remark = [value.strip() for value in cells]
            if not column_name:
                continue
            is_primary_key = is_yes(primary_key)
            if is_primary_key:
                primary_keys.append(column_name)
            field = {
                "source_file": str(source),
                "source_system": SOURCE_SYSTEM,
                "source_schema": SOURCE_SCHEMA,
                "table_order": table_order,
                "table_name": table_name,
                "qualified_table_name": qualified,
                "table_comment": table_comment,
                "column_order": len(field_rows) + 1,
                "column_name": column_name,
                "column_comment": column_comment or None,
                "data_type": data_type or None,
                "nullable": nullable or None,
                "is_nullable": nullable != "否",
                "primary_key": primary_key or None,
                "is_primary_key": is_primary_key,
                "remark": remark or None,
            }
            field_rows.append(field)
            fields.append(field)

        table_key = table_name.lower()
        if table_key not in seen_tables:
            tables.append(
                {
                    "source_file": str(source),
                    "source_system": SOURCE_SYSTEM,
                    "source_schema": SOURCE_SCHEMA,
                    "table_order": len(tables) + 1,
                    "table_name": table_name,
                    "qualified_table_name": qualified,
                    "table_comment": table_comment,
                    "column_count": len(field_rows),
                    "primary_key_columns": primary_keys,
                    "commented_column_count": sum(1 for field in field_rows if field.get("column_comment")),
                    "remarked_column_count": sum(1 for field in field_rows if field.get("remark")),
                }
            )
            seen_tables.add(table_key)

    return tables, fields


def build_indexes(tables: list[dict[str, Any]], fields: list[dict[str, Any]]) -> tuple[dict[str, Any], dict[str, Any]]:
    table_index = {table["qualified_table_name"].lower(): {**table, "fields": []} for table in tables}
    for field in sorted(fields, key=lambda item: (item["table_order"], item["column_order"])):
        table_index[field["qualified_table_name"].lower()]["fields"].append(
            {
                "column_order": field["column_order"],
                "column_name": field["column_name"],
                "column_comment": field.get("column_comment"),
                "data_type": field.get("data_type"),
                "is_nullable": field.get("is_nullable"),
                "is_primary_key": field.get("is_primary_key"),
                "remark": field.get("remark"),
            }
        )

    column_index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for field in fields:
        column_index[field["column_name"].lower()].append(
            {
                "source_system": field["source_system"],
                "source_schema": field["source_schema"],
                "table_name": field["table_name"],
                "qualified_table_name": field["qualified_table_name"],
                "table_comment": field.get("table_comment"),
                "column_name": field["column_name"],
                "column_comment": field.get("column_comment"),
                "data_type": field.get("data_type"),
                "is_nullable": field.get("is_nullable"),
                "is_primary_key": field.get("is_primary_key"),
                "remark": field.get("remark"),
            }
        )
    return table_index, dict(sorted(column_index.items()))


def write_json(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n")


def write_readme(out_dir: Path, source: Path, metadata: dict[str, Any], top_tables: list[dict[str, Any]]) -> None:
    text = f"""# 卫宁医院安全（不良）事件管理软件(V5.5)数据字典知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自卫宁医院安全（不良）事件管理软件 Word 数据字典，用于生成、校验和修复不良事件、医疗安全、护理不良事件、药品不良反应、输血不良反应、跌倒坠床、压疮、导管脱落、院感事件、信息安全、行政后勤、事件上报、审核、转发、跟踪、考核、预警和鱼骨图分析相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、可空约束、备注和中文说明。

## 文件说明

- `adverse_event_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `adverse_event_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，适合按表名、字段名和中文说明检索。
- `adverse_event_db_metadata.table_index.json`：按 `wn_aers.table_name` 建立的表级索引，包含字段列表。
- `adverse_event_db_metadata.column_index.json`：按字段名反查出现在哪些不良事件源系统表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：{metadata["table_count"]}
- 字段数量：{metadata["field_count"]}
- 有字段中文名的字段：{metadata["column_comment_count"]}
- 有备注的字段：{metadata["remark_count"]}
- 有主键定义的表：{metadata["primary_key_table_count"]}
- source schema：`{SOURCE_SCHEMA}`

## 复用规则

1. 生成或修复不良事件/医疗安全/AERS 相关逻辑前，先查 `adverse_event_db_metadata.table_index.json` 和 `adverse_event_db_metadata.fields.jsonl`。
2. 不要仅凭英文字段名猜逻辑；必须结合表中文名、字段中文名、字段类型、主键、可空约束和备注。
3. 该知识库证明不良事件源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果不良事件源系统有字段但 ODS/实际库未确认，报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
"""
    for table in top_tables:
        text += (
            f"| `{table['qualified_table_name']}` | {table.get('table_comment') or ''} | "
            f"{table['column_count']} | {', '.join(table.get('primary_key_columns') or [])} |\n"
        )
    out_dir.joinpath("README.md").write_text(text, encoding="utf-8")


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    tables, fields = parse_docx(source)
    table_index, column_index = build_indexes(tables, fields)
    out_dir.mkdir(parents=True, exist_ok=True)

    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "table_count": len(tables),
        "field_count": len(fields),
        "source_system": SOURCE_SYSTEM,
        "source_schema": SOURCE_SCHEMA,
        "column_comment_count": sum(1 for field in fields if field.get("column_comment")),
        "remark_count": sum(1 for field in fields if field.get("remark")),
        "primary_key_table_count": sum(1 for table in tables if table.get("primary_key_columns")),
        "data_type_distribution": dict(Counter(field.get("data_type") for field in fields if field.get("data_type")).most_common()),
        "files": {
            "tables_jsonl": "adverse_event_db_metadata.tables.jsonl",
            "fields_jsonl": "adverse_event_db_metadata.fields.jsonl",
            "table_index": "adverse_event_db_metadata.table_index.json",
            "column_index": "adverse_event_db_metadata.column_index.json",
            "readme": "README.md",
        },
    }

    write_jsonl(out_dir / "adverse_event_db_metadata.tables.jsonl", tables)
    write_jsonl(out_dir / "adverse_event_db_metadata.fields.jsonl", fields)
    write_json(out_dir / "adverse_event_db_metadata.table_index.json", table_index)
    write_json(out_dir / "adverse_event_db_metadata.column_index.json", column_index)
    write_json(out_dir / "metadata.json", metadata)
    write_readme(out_dir, source, metadata, sorted(tables, key=lambda row: row["column_count"], reverse=True)[:20])
    return metadata


def main() -> int:
    parser = argparse.ArgumentParser(description="Build adverse-event DB metadata KB from DOCX")
    parser.add_argument("--source")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    source = Path(args.source) if args.source else default_source()
    metadata = build(source, Path(args.out_dir))
    print(json.dumps(metadata, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
