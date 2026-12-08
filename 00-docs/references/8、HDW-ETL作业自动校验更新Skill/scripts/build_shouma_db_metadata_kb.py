#!/usr/bin/env python3
"""Build a local KB from the hand-anesthesia SQL Server metadata dictionary."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from datetime import datetime
import json
from pathlib import Path
import re
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT_DIR = ROOT / "references" / "shouma-db-metadata"

CREATE_TABLE_RE = re.compile(
    r"CREATE\s+TABLE\s+\[(?P<schema>[^\]]+)\]\.\[(?P<table>[^\]]+)\]\s*\((?P<body>.*?)\)\s*GO",
    re.IGNORECASE | re.S,
)
COLUMN_RE = re.compile(r"^\s*\[(?P<name>[^\]]+)\]\s+(?P<rest>.+?)(?:,)?\s*$")
PK_RE = re.compile(
    r"ALTER\s+TABLE\s+\[(?P<schema>[^\]]+)\]\.\[(?P<table>[^\]]+)\]\s+ADD\s+CONSTRAINT\s+\[(?P<constraint>[^\]]+)\]\s+PRIMARY\s+KEY[^(]*\((?P<columns>.*?)\)",
    re.IGNORECASE | re.S,
)
EXT_PROP_RE = re.compile(
    r"EXEC\s+sp_addextendedproperty\s*'MS_Description'\s*,\s*N'(?P<description>(?:''|[^'])*)'\s*,\s*'SCHEMA'\s*,\s*N'(?P<schema>[^']+)'\s*,\s*'TABLE'\s*,\s*N'(?P<table>[^']+)'(?:\s*,\s*'COLUMN'\s*,\s*N'(?P<column>[^']+)')?\s*GO",
    re.IGNORECASE | re.S,
)
TYPE_STOP_RE = re.compile(r"\s+(COLLATE|DEFAULT|NOT\s+NULL|NULL)\b", re.IGNORECASE)


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    preferred = desktop / "手麻数据库元数据字典.sql"
    if preferred.exists():
        return preferred
    matches = sorted(desktop.glob("*手麻*元数据字典*.sql")) + sorted(desktop.glob("*数据库元数据字典.sql"))
    if not matches:
        raise FileNotFoundError("Cannot find hand-anesthesia metadata SQL on Desktop")
    return matches[0]


def read_sql(path: Path) -> str:
    for encoding in ("utf-8-sig", "utf-8", "gb18030"):
        try:
            return path.read_text(encoding=encoding)
        except UnicodeDecodeError:
            continue
    return path.read_text(encoding="utf-8", errors="replace")


def split_column_lines(body: str) -> list[str]:
    lines: list[str] = []
    current: list[str] = []
    depth = 0
    quote = False
    for char in body:
        if char == "'":
            quote = not quote
        elif not quote and char == "(":
            depth += 1
        elif not quote and char == ")":
            depth = max(0, depth - 1)
        if char == "," and depth == 0 and not quote:
            item = "".join(current).strip()
            if item:
                lines.append(item)
            current = []
        else:
            current.append(char)
    item = "".join(current).strip()
    if item:
        lines.append(item)
    return lines


def clean_default(value: str | None) -> str | None:
    if not value:
        return None
    return value.strip().rstrip(",")


def parse_column_type(rest: str) -> tuple[str, str | None, bool]:
    type_match = TYPE_STOP_RE.search(rest)
    data_type = rest[: type_match.start()].strip() if type_match else rest.strip()
    default_match = re.search(
        r"\bDEFAULT\s+(?P<default>.*?)(?=\s+NOT\s+NULL|\s+NULL\s*$|$)",
        rest,
        flags=re.IGNORECASE | re.S,
    )
    nullable = not re.search(r"\bNOT\s+NULL\b", rest, flags=re.IGNORECASE)
    return data_type.strip(), clean_default(default_match.group("default") if default_match else None), nullable


def parse_extended_properties(sql: str) -> tuple[dict[tuple[str, str], str], dict[tuple[str, str, str], str]]:
    table_comments: dict[tuple[str, str], str] = {}
    column_comments: dict[tuple[str, str, str], str] = {}
    for match in EXT_PROP_RE.finditer(sql):
        schema = match.group("schema")
        table = match.group("table")
        column = match.group("column")
        description = match.group("description").replace("''", "'").strip()
        if column:
            column_comments[(schema.lower(), table.lower(), column.lower())] = description
        else:
            table_comments[(schema.lower(), table.lower())] = description
    return table_comments, column_comments


def parse_primary_keys(sql: str) -> dict[tuple[str, str], dict[str, Any]]:
    pks: dict[tuple[str, str], dict[str, Any]] = {}
    for match in PK_RE.finditer(sql):
        columns = re.findall(r"\[([^\]]+)\]", match.group("columns"))
        key = (match.group("schema").lower(), match.group("table").lower())
        pks[key] = {"constraint_name": match.group("constraint"), "columns": columns}
    return pks


def parse_sql(sql: str, source: Path) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    table_comments, column_comments = parse_extended_properties(sql)
    primary_keys = parse_primary_keys(sql)
    tables: list[dict[str, Any]] = []
    fields: list[dict[str, Any]] = []
    for table_order, match in enumerate(CREATE_TABLE_RE.finditer(sql), 1):
        schema = match.group("schema")
        table = match.group("table")
        key = (schema.lower(), table.lower())
        pk = primary_keys.get(key, {"constraint_name": None, "columns": []})
        pk_lower = {column.lower() for column in pk["columns"]}
        column_rows: list[dict[str, Any]] = []
        for column_order, line in enumerate(split_column_lines(match.group("body")), 1):
            column_match = COLUMN_RE.match(line)
            if not column_match:
                continue
            column = column_match.group("name")
            data_type, default_value, is_nullable = parse_column_type(column_match.group("rest"))
            comment = column_comments.get((schema.lower(), table.lower(), column.lower()))
            row = {
                "source_file": str(source),
                "schema_name": schema,
                "table_name": table,
                "qualified_table_name": f"{schema}.{table}",
                "table_comment": table_comments.get(key),
                "table_order": table_order,
                "column_order": column_order,
                "column_name": column,
                "column_comment": comment,
                "data_type": data_type,
                "is_nullable": is_nullable,
                "default_value": default_value,
                "is_primary_key": column.lower() in pk_lower,
                "primary_key_constraint": pk.get("constraint_name") if column.lower() in pk_lower else None,
                "raw_definition": line,
            }
            column_rows.append(row)
            fields.append(row)
        tables.append(
            {
                "source_file": str(source),
                "schema_name": schema,
                "table_name": table,
                "qualified_table_name": f"{schema}.{table}",
                "table_comment": table_comments.get(key),
                "table_order": table_order,
                "column_count": len(column_rows),
                "primary_key_columns": pk["columns"],
                "primary_key_constraint": pk.get("constraint_name"),
                "commented_column_count": sum(1 for row in column_rows if row.get("column_comment")),
            }
        )
    return tables, fields


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")


def build_indexes(tables: list[dict[str, Any]], fields: list[dict[str, Any]]) -> tuple[dict[str, Any], dict[str, Any]]:
    table_index = {row["qualified_table_name"].lower(): row for row in tables}
    column_index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in fields:
        column_index[row["column_name"].lower()].append(
            {
                "schema_name": row["schema_name"],
                "table_name": row["table_name"],
                "qualified_table_name": row["qualified_table_name"],
                "column_name": row["column_name"],
                "column_comment": row.get("column_comment"),
                "data_type": row.get("data_type"),
                "is_primary_key": row.get("is_primary_key"),
            }
        )
    return table_index, dict(sorted(column_index.items()))


def write_readme(out_dir: Path, source: Path, metadata: dict[str, Any], top_tables: list[dict[str, Any]]) -> None:
    text = f"""# 手麻业务系统数据库元数据知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自手麻业务系统 SQL Server 元数据字典，用于生成、校验和修复麻醉/手术/手麻相关 HDW 抽取 SQL 时查证源表、字段、字段类型、主键和字段中文说明。

## 文件说明

- `shouma_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `shouma_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `shouma_db_metadata.table_index.json`：按 `schema.table` 建立的表级索引。
- `shouma_db_metadata.column_index.json`：按字段名反查出现在哪些表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：{metadata["table_count"]}
- 字段数量：{metadata["field_count"]}
- schema 数量：{metadata["schema_count"]}
- 有表注释的表：{metadata["table_comment_count"]}
- 有字段注释的字段：{metadata["column_comment_count"]}

## 复用规则

1. 生成或修复手麻相关逻辑前，先查 `shouma_db_metadata.table_index.json` 和 `shouma_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文说明、字段类型、主键和业务上下文。
3. SQL Server 源表字段名大小写保留原始写法；写 PostgreSQL/ODS 脚本时再按实际落地 ODS 字段名转换。
4. 如果该知识库只能证明手麻源库存在某字段，但 ODS 知识库/实际库未落地该字段，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
"""
    for row in top_tables:
        text += (
            f"| `{row['qualified_table_name']}` | {row.get('table_comment') or ''} | "
            f"{row['column_count']} | {', '.join(row.get('primary_key_columns') or [])} |\n"
        )
    out_dir.joinpath("README.md").write_text(text, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Build hand-anesthesia DB metadata KB from SQL Server DDL")
    parser.add_argument("--source")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    source = Path(args.source) if args.source else default_source()
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    sql = read_sql(source)
    tables, fields = parse_sql(sql, source)
    table_index, column_index = build_indexes(tables, fields)
    type_counter = Counter(row["data_type"].split()[0].lower() for row in fields if row.get("data_type"))
    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "schema_count": len({row["schema_name"].lower() for row in tables}),
        "table_count": len(tables),
        "field_count": len(fields),
        "table_comment_count": sum(1 for row in tables if row.get("table_comment")),
        "column_comment_count": sum(1 for row in fields if row.get("column_comment")),
        "primary_key_table_count": sum(1 for row in tables if row.get("primary_key_columns")),
        "data_type_distribution": dict(type_counter.most_common()),
        "files": {
            "tables_jsonl": "shouma_db_metadata.tables.jsonl",
            "fields_jsonl": "shouma_db_metadata.fields.jsonl",
            "table_index": "shouma_db_metadata.table_index.json",
            "column_index": "shouma_db_metadata.column_index.json",
            "metadata": "metadata.json",
            "readme": "README.md",
        },
    }
    write_jsonl(out_dir / "shouma_db_metadata.tables.jsonl", tables)
    write_jsonl(out_dir / "shouma_db_metadata.fields.jsonl", fields)
    (out_dir / "shouma_db_metadata.table_index.json").write_text(
        json.dumps(table_index, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    (out_dir / "shouma_db_metadata.column_index.json").write_text(
        json.dumps(column_index, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    (out_dir / "metadata.json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")
    top_tables = sorted(tables, key=lambda row: row["column_count"], reverse=True)[:20]
    write_readme(out_dir, source, metadata, top_tables)
    print(
        json.dumps(
            {
                "out_dir": str(out_dir),
                "table_count": metadata["table_count"],
                "field_count": metadata["field_count"],
                "table_comment_count": metadata["table_comment_count"],
                "column_comment_count": metadata["column_comment_count"],
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
