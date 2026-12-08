#!/usr/bin/env python3
"""Build a local KB from the Winning rehab clinical ecosystem DOCX dictionary."""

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
DEFAULT_OUT_DIR = ROOT / "references" / "rehab-clinical-db-metadata"
SOURCE_SYSTEM = "卫宁康复临床生态软件"
SOURCE_SCHEMA = "wn_rehab"
WORD_NS = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
FIELD_HEADER = ["#", "字段", "名称", "数据类型", "主键", "非空", "默认值", "备注说明"]
TABLE_TITLE_RE = re.compile(r"^(?P<table>[A-Za-z][A-Za-z0-9_]*)\s*\[(?P<comment>.+?)\]\s*$")
IGNORED_PARAGRAPHS = {"表清单", "表字段明细", "文档修订历史", "修订类别：C = 创建，A = 增加，M = 修改，D = 删除"}


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    preferred = desktop / "业务系统数据源字典表 卫宁康复临床生态软件V6.0.2507-数据字典.docx"
    if preferred.exists():
        return preferred
    matches = sorted(desktop.glob("*康复临床生态软件*数据字典.docx"))
    matches = [path for path in matches if not path.name.startswith("~$")]
    if not matches:
        raise FileNotFoundError("Cannot find rehab clinical ecosystem data dictionary DOCX on Desktop")
    return matches[0]


def cell_text(cell: ET.Element) -> str:
    return "".join(node.text or "" for node in cell.findall(".//w:t", WORD_NS)).strip()


def paragraph_text(paragraph: ET.Element) -> str:
    return "".join(node.text or "" for node in paragraph.findall(".//w:t", WORD_NS)).strip()


def table_rows(table: ET.Element) -> list[list[str]]:
    rows = []
    for row in table.findall("./w:tr", WORD_NS):
        rows.append([cell_text(cell) for cell in row.findall("./w:tc", WORD_NS)])
    return rows


def is_yes(value: str | None) -> bool:
    return (value or "").strip() in {"√", "是", "Y", "y", "1", "true", "TRUE"}


def is_field_table(rows: list[list[str]]) -> bool:
    return bool(rows and rows[0][: len(FIELD_HEADER)] == FIELD_HEADER)


def parse_docx(source: Path) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    with zipfile.ZipFile(source) as package:
        document = package.read("word/document.xml")
    root = ET.fromstring(document)
    body = root.find(".//w:body", WORD_NS)
    if body is None:
        raise ValueError("DOCX document body not found")

    business_domain: str | None = None
    current_table: dict[str, str] | None = None
    tables: list[dict[str, Any]] = []
    fields: list[dict[str, Any]] = []
    seen_tables: set[str] = set()

    for child in body:
        tag = child.tag.rsplit("}", 1)[-1]
        if tag == "p":
            text = paragraph_text(child)
            if not text:
                continue
            title_match = TABLE_TITLE_RE.match(text)
            if title_match:
                current_table = {
                    "table_name": title_match.group("table"),
                    "table_comment": title_match.group("comment"),
                    "business_domain": business_domain,
                }
                continue
            if text not in IGNORED_PARAGRAPHS and not re.match(r"^#+$|^\d+$", text):
                business_domain = text
            continue

        if tag != "tbl":
            continue
        rows = table_rows(child)
        if not is_field_table(rows) or not current_table:
            continue

        table_name = current_table["table_name"]
        table_comment = current_table.get("table_comment")
        qualified = f"{SOURCE_SCHEMA}.{table_name}"
        table_order = len(tables) + 1 if table_name.lower() not in seen_tables else len(tables)
        field_rows: list[dict[str, Any]] = []
        primary_keys: list[str] = []
        for raw in rows[1:]:
            cells = (raw + [""] * len(FIELD_HEADER))[: len(FIELD_HEADER)]
            _, column_name, column_comment, data_type, primary_key, not_null, default_value, remark = [
                value.strip() for value in cells
            ]
            if not column_name:
                continue
            is_primary_key = is_yes(primary_key)
            if is_primary_key:
                primary_keys.append(column_name)
            field = {
                "source_file": str(source),
                "source_system": SOURCE_SYSTEM,
                "source_schema": SOURCE_SCHEMA,
                "business_domain": current_table.get("business_domain"),
                "table_order": table_order,
                "table_name": table_name,
                "qualified_table_name": qualified,
                "table_comment": table_comment,
                "column_order": len(field_rows) + 1,
                "column_name": column_name,
                "column_comment": column_comment or None,
                "data_type": data_type or None,
                "primary_key": primary_key or None,
                "is_primary_key": is_primary_key,
                "not_null": not_null or None,
                "is_nullable": not is_yes(not_null),
                "default_value": default_value or None,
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
                    "business_domain": current_table.get("business_domain"),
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

        current_table = None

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
                "default_value": field.get("default_value"),
                "remark": field.get("remark"),
            }
        )

    column_index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for field in fields:
        column_index[field["column_name"].lower()].append(
            {
                "source_schema": field["source_schema"],
                "business_domain": field.get("business_domain"),
                "table_name": field["table_name"],
                "qualified_table_name": field["qualified_table_name"],
                "table_comment": field.get("table_comment"),
                "column_name": field["column_name"],
                "column_comment": field.get("column_comment"),
                "data_type": field.get("data_type"),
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
    domain_counts = Counter(table.get("business_domain") for table in top_tables if table.get("business_domain"))
    text = f"""# 卫宁康复临床生态软件数据字典知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自卫宁康复临床生态软件 V6.0.2507 Word 数据字典，用于生成、校验和修复康复、康复治疗、康复评估、患者随访、康复订单、确费记录、治疗师排班和康复闭环相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、非空约束、默认值、备注和字段中文说明。

## 文件说明

- `rehab_clinical_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `rehab_clinical_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `rehab_clinical_db_metadata.table_index.json`：按 `wn_rehab.table_name` 建立的表级索引，包含字段列表。
- `rehab_clinical_db_metadata.column_index.json`：按字段名反查出现在哪些康复源系统表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：{metadata["table_count"]}
- 字段数量：{metadata["field_count"]}
- 有字段中文名的字段：{metadata["column_comment_count"]}
- 有备注的字段：{metadata["remark_count"]}
- source schema：`{SOURCE_SCHEMA}`

## 复用规则

1. 生成或修复康复临床相关逻辑前，先查 `rehab_clinical_db_metadata.table_index.json` 和 `rehab_clinical_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文名、字段类型、主键、非空、默认值、备注、表中文名和业务域。
3. 该知识库证明康复临床源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果康复源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 业务域 | 注释 | 字段数 | 主键 |
|---|---|---|---:|---|
"""
    for table in top_tables:
        text += (
            f"| `{table['qualified_table_name']}` | {table.get('business_domain') or ''} | "
            f"{table.get('table_comment') or ''} | {table['column_count']} | "
            f"{', '.join(table.get('primary_key_columns') or [])} |\n"
        )
    if domain_counts:
        text += "\n## Top 表业务域分布\n\n| 业务域 | 表数量 |\n|---|---:|\n"
        for domain, count in domain_counts.most_common():
            text += f"| {domain} | {count} |\n"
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
        "business_domain_count": len({table.get("business_domain") for table in tables if table.get("business_domain")}),
        "column_comment_count": sum(1 for field in fields if field.get("column_comment")),
        "remark_count": sum(1 for field in fields if field.get("remark")),
        "data_type_counts": Counter(field.get("data_type") for field in fields if field.get("data_type")).most_common(),
    }
    top_tables = sorted(tables, key=lambda row: row["column_count"], reverse=True)[:20]

    write_jsonl(out_dir / "rehab_clinical_db_metadata.tables.jsonl", tables)
    write_jsonl(out_dir / "rehab_clinical_db_metadata.fields.jsonl", fields)
    write_json(out_dir / "rehab_clinical_db_metadata.table_index.json", table_index)
    write_json(out_dir / "rehab_clinical_db_metadata.column_index.json", column_index)
    write_json(out_dir / "metadata.json", metadata)
    write_readme(out_dir, source, metadata, top_tables)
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
