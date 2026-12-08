#!/usr/bin/env python3
"""Build a local KB from the transfusion business-system SQL dictionary."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from datetime import datetime
import json
from pathlib import Path
import re
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT_DIR = ROOT / "references" / "transfusion-db-metadata"
SOURCE_SYSTEM = "输血业务系统"
SOURCE_SCHEMA = "transfusion"
DEFAULT_DB_SCHEMA = "dbo"

CREATE_TABLE_START_RE = re.compile(
    r"CREATE\s+TABLE\s+(?P<name>(?:\[[^\]]+\]|[A-Za-z_][\w#$@]*)(?:\s*\.\s*(?:\[[^\]]+\]|[A-Za-z_][\w#$@]*))?)\s*\(",
    re.IGNORECASE,
)
COLUMN_RE = re.compile(
    r"^\s*(?:\[(?P<bracketed>[^\]]+)\]|(?P<plain>[A-Za-z_][\w#$@]*))\s+(?P<rest>.+?)\s*,?\s*$",
    re.S,
)
TYPE_STOP_RE = re.compile(r"\s+(COLLATE|DEFAULT|NOT\s+NULL|NULL|CONSTRAINT|PRIMARY|REFERENCES)\b", re.IGNORECASE)
TABLE_COMMENT_RE = re.compile(r"/\*(?P<body>.*?)\*/", re.S)
INLINE_PK_RE = re.compile(
    r"(?:CONSTRAINT\s+(?:\[(?P<constraint_bracketed>[^\]]+)\]|(?P<constraint_plain>[A-Za-z_][\w#$@]*))\s+)?"
    r"PRIMARY\s+KEY[^(]*\((?P<columns>.*?)\)",
    re.IGNORECASE | re.S,
)
ALTER_PK_RE = re.compile(
    r"ALTER\s+TABLE\s+(?P<name>(?:\[[^\]]+\]|[A-Za-z_][\w#$@]*)(?:\s*\.\s*(?:\[[^\]]+\]|[A-Za-z_][\w#$@]*))?)\s+"
    r"ADD\s+CONSTRAINT\s+(?:\[(?P<constraint_bracketed>[^\]]+)\]|(?P<constraint_plain>[A-Za-z_][\w#$@]*))\s+"
    r"PRIMARY\s+KEY[^(]*\((?P<columns>.*?)\)",
    re.IGNORECASE | re.S,
)


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    preferred = desktop / "08 表结构设计-输血.sql"
    if preferred.exists():
        return preferred
    matches = sorted(path for path in desktop.glob("*输血*.sql") if path.is_file())
    if not matches:
        raise FileNotFoundError("Cannot find transfusion metadata SQL on Desktop")
    return matches[0]


def read_sql(path: Path) -> str:
    for encoding in ("utf-8-sig", "utf-8", "gb18030"):
        try:
            return path.read_text(encoding=encoding)
        except UnicodeDecodeError:
            continue
    return path.read_text(encoding="utf-8", errors="replace")


def normalize_identifier(value: str) -> str:
    value = value.strip()
    if value.startswith("[") and value.endswith("]"):
        return value[1:-1]
    return value


def split_table_name(name: str) -> tuple[str, str]:
    parts = [normalize_identifier(part) for part in re.split(r"\s*\.\s*", name.strip())]
    if len(parts) == 1:
        return DEFAULT_DB_SCHEMA, parts[0]
    return parts[-2], parts[-1]


def split_code_comment(line: str) -> tuple[str, str | None]:
    in_string = False
    index = 0
    while index < len(line):
        char = line[index]
        if char == "'":
            if in_string and index + 1 < len(line) and line[index + 1] == "'":
                index += 2
                continue
            in_string = not in_string
        if not in_string and line[index : index + 2] == "--":
            return line[:index].rstrip(), line[index + 2 :].strip()
        index += 1
    return line.rstrip(), None


def clean_default(value: str | None) -> str | None:
    if not value:
        return None
    return value.strip().rstrip(",")


def parse_column_type(rest: str) -> tuple[str, str | None, bool]:
    type_match = TYPE_STOP_RE.search(rest)
    data_type = rest[: type_match.start()].strip() if type_match else rest.strip()
    default_match = re.search(
        r"\bDEFAULT\s+(?P<default>.*?)(?=\s+NOT\s+NULL|\s+NULL\b|$)",
        rest,
        flags=re.IGNORECASE | re.S,
    )
    is_nullable = not re.search(r"\bNOT\s+NULL\b", rest, flags=re.IGNORECASE)
    return data_type, clean_default(default_match.group("default") if default_match else None), is_nullable


def parse_column_names(columns: str) -> list[str]:
    names: list[str] = []
    for item in columns.split(","):
        token = item.strip()
        if not token:
            continue
        token = re.sub(r"\bASC\b|\bDESC\b", "", token, flags=re.IGNORECASE).strip()
        names.append(normalize_identifier(token))
    return names


def parse_primary_keys(sql: str) -> dict[tuple[str, str], dict[str, Any]]:
    pks: dict[tuple[str, str], dict[str, Any]] = {}
    for match in ALTER_PK_RE.finditer(sql):
        schema, table = split_table_name(match.group("name"))
        constraint = match.group("constraint_bracketed") or match.group("constraint_plain")
        pks[(schema.lower(), table.lower())] = {
            "constraint_name": constraint,
            "columns": parse_column_names(match.group("columns")),
        }
    return pks


def parse_inline_primary_key(body: str) -> dict[str, Any]:
    match = INLINE_PK_RE.search(body)
    if match:
        return {
            "constraint_name": match.group("constraint_bracketed") or match.group("constraint_plain"),
            "columns": parse_column_names(match.group("columns")),
        }
    return {"constraint_name": None, "columns": []}


def find_matching_paren(sql: str, open_index: int) -> int:
    depth = 1
    index = open_index + 1
    in_string = False
    in_line_comment = False
    in_block_comment = False
    while index < len(sql):
        char = sql[index]
        next_two = sql[index : index + 2]
        if in_line_comment:
            if char in "\r\n":
                in_line_comment = False
            index += 1
            continue
        if in_block_comment:
            if next_two == "*/":
                in_block_comment = False
                index += 2
            else:
                index += 1
            continue
        if in_string:
            if char == "'" and index + 1 < len(sql) and sql[index + 1] == "'":
                index += 2
                continue
            if char == "'":
                in_string = False
            index += 1
            continue
        if next_two == "--":
            in_line_comment = True
            index += 2
            continue
        if next_two == "/*":
            in_block_comment = True
            index += 2
            continue
        if char == "'":
            in_string = True
        elif char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
            if depth == 0:
                return index
        index += 1
    raise ValueError(f"Cannot find closing parenthesis for CREATE TABLE at offset {open_index}")


def iter_create_tables(sql: str):
    for match in CREATE_TABLE_START_RE.finditer(sql):
        open_index = match.end() - 1
        close_index = find_matching_paren(sql, open_index)
        yield match.group("name"), sql[open_index + 1 : close_index], match.start()


def find_table_comment(sql: str, create_start: int, table: str) -> str | None:
    previous_go = sql.rfind("GO", 0, create_start)
    search_start = previous_go + 2 if previous_go >= 0 else 0
    blocks = list(TABLE_COMMENT_RE.finditer(sql, search_start, create_start))
    if not blocks:
        return None
    fallback: str | None = None
    for block in reversed(blocks):
        text = " ".join(line.strip(" *\t") for line in block.group("body").splitlines() if line.strip(" *\t"))
        text = re.sub(r"\s+", " ", text).strip()
        if not text or re.fullmatch(r"[=\-_\s]+", text):
            continue
        fallback = fallback or text
        paren_match = re.search(rf"\b{re.escape(table)}\b\s*\((?P<comment>.*?)\)", text, flags=re.IGNORECASE | re.S)
        if paren_match:
            return paren_match.group("comment").strip()
        table_match = re.search(
            rf"\bTABLE\s*:\s*\[?{re.escape(table)}\]?\s+(?P<comment>.+)$",
            text,
            flags=re.IGNORECASE | re.S,
        )
        if table_match:
            return table_match.group("comment").strip()
        if re.search(rf"\b{re.escape(table)}\b", text, flags=re.IGNORECASE):
            cleaned = re.sub(r"\bTABLE\s*:", "", text, flags=re.IGNORECASE)
            cleaned = re.sub(rf"\[?{re.escape(table)}\]?", "", cleaned, flags=re.IGNORECASE).strip(" -:\t")
            return cleaned or text
    return fallback


def parse_sql(sql: str, source: Path) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    alter_primary_keys = parse_primary_keys(sql)
    tables: list[dict[str, Any]] = []
    fields: list[dict[str, Any]] = []
    for table_order, (name, body, create_start) in enumerate(iter_create_tables(sql), 1):
        db_schema, table = split_table_name(name)
        original_key = (db_schema.lower(), table.lower())
        pk = alter_primary_keys.get(original_key) or parse_inline_primary_key(body)
        pk_lower = {column.lower() for column in pk["columns"]}
        table_comment = find_table_comment(sql, create_start, table)
        column_rows: list[dict[str, Any]] = []
        column_order = 0
        for raw_line in body.splitlines():
            code, inline_comment = split_code_comment(raw_line)
            code = code.strip().rstrip(",").strip()
            if not code:
                continue
            if re.match(r"^(CONSTRAINT|PRIMARY|UNIQUE|FOREIGN|CHECK|INDEX|KEY)\b", code, flags=re.IGNORECASE):
                continue
            column_match = COLUMN_RE.match(code)
            if not column_match:
                continue
            if re.match(r"^(ASC|DESC)\b", column_match.group("rest").strip(), flags=re.IGNORECASE):
                continue
            column_order += 1
            column = column_match.group("bracketed") or column_match.group("plain")
            data_type, default_value, is_nullable = parse_column_type(column_match.group("rest").strip())
            row = {
                "source_file": str(source),
                "source_system": SOURCE_SYSTEM,
                "source_schema": SOURCE_SCHEMA,
                "source_db_schema": db_schema,
                "table_name": table,
                "qualified_table_name": f"{SOURCE_SCHEMA}.{table}",
                "original_qualified_table_name": f"{db_schema}.{table}",
                "table_comment": table_comment,
                "table_order": table_order,
                "column_order": column_order,
                "column_name": column,
                "column_comment": inline_comment,
                "data_type": data_type,
                "is_nullable": is_nullable,
                "default_value": default_value,
                "is_primary_key": column.lower() in pk_lower,
                "primary_key_constraint": pk.get("constraint_name") if column.lower() in pk_lower else None,
                "raw_definition": raw_line.strip(),
            }
            column_rows.append(row)
            fields.append(row)
        tables.append(
            {
                "source_file": str(source),
                "source_system": SOURCE_SYSTEM,
                "source_schema": SOURCE_SCHEMA,
                "source_db_schema": db_schema,
                "table_name": table,
                "qualified_table_name": f"{SOURCE_SCHEMA}.{table}",
                "original_qualified_table_name": f"{db_schema}.{table}",
                "table_comment": table_comment,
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
                "source_system": row["source_system"],
                "source_schema": row["source_schema"],
                "source_db_schema": row["source_db_schema"],
                "table_name": row["table_name"],
                "qualified_table_name": row["qualified_table_name"],
                "original_qualified_table_name": row["original_qualified_table_name"],
                "table_comment": row.get("table_comment"),
                "column_name": row["column_name"],
                "column_comment": row.get("column_comment"),
                "data_type": row.get("data_type"),
                "is_nullable": row.get("is_nullable"),
                "default_value": row.get("default_value"),
                "is_primary_key": row.get("is_primary_key"),
            }
        )
    return table_index, dict(sorted(column_index.items()))


def normalize_type_for_distribution(data_type: str) -> str:
    value = re.sub(r"\s+", "", data_type.lower().replace("[", "").replace("]", ""))
    known_types = (
        "nvarchar",
        "varchar",
        "numeric",
        "decimal",
        "datetime",
        "rowversion",
        "tinyint",
        "money",
        "float",
        "image",
        "char",
        "text",
        "real",
        "date",
        "int",
    )
    for base in known_types:
        if not value.startswith(base):
            continue
        scale_match = re.match(rf"{base}(?P<scale>\([^)]*\))", value)
        return f"{base}{scale_match.group('scale')}" if scale_match else base
    match = re.match(r"(?P<base>[a-z]+)(?P<scale>\([^)]*\))?", value)
    if match:
        return f"{match.group('base')}{match.group('scale') or ''}"
    return value


def write_readme(out_dir: Path, source: Path, metadata: dict[str, Any], top_tables: list[dict[str, Any]]) -> None:
    text = f"""# 输血业务系统数据字典知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自输血业务系统 SQL Server 表结构设计文件，用于生成、校验和修复输血、血库、血液成分、输血申请、配血、发血、输血记录、输血反应和质控相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键和中文说明。

## 文件说明

- `transfusion_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `transfusion_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，适合按表名、字段名和中文说明检索。
- `transfusion_db_metadata.table_index.json`：按 `transfusion.table` 建立的表级索引。
- `transfusion_db_metadata.column_index.json`：按字段名反查出现在哪些表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：{metadata["table_count"]}
- 字段数量：{metadata["field_count"]}
- 原始 schema 数量：{metadata["source_db_schema_count"]}
- 有表注释的表：{metadata["table_comment_count"]}
- 有字段注释的字段：{metadata["column_comment_count"]}
- 有主键的表：{metadata["primary_key_table_count"]}

## 复用规则

1. 生成或修复输血相关逻辑前，先查 `transfusion_db_metadata.table_index.json` 和 `transfusion_db_metadata.fields.jsonl`。
2. 不要仅凭英文字段名猜测逻辑；必须结合表注释、字段中文说明、字段类型、主键和业务上下文。
3. 该知识库证明的是输血源系统侧字段存在，不等同于 ODS 可执行证据；写 SQL 前仍要用 `references/ods-table-manifest/` 和 `references/ods-source-table-structure/` 确认落地库表。
4. 如果输血源系统有字段但 ODS 未确认落地，报告为“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。
5. SQL Server 源字段名保留原始大小写；写 PostgreSQL/ODS 脚本时再按实际 ODS 字段名转换。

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


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    sql = read_sql(source)
    tables, fields = parse_sql(sql, source)
    table_index, column_index = build_indexes(tables, fields)
    type_counter = Counter(normalize_type_for_distribution(row["data_type"]) for row in fields if row.get("data_type"))
    metadata = {
        "source_file": str(source),
        "source_system": SOURCE_SYSTEM,
        "source_schema": SOURCE_SCHEMA,
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "source_db_schema_count": len({row["source_db_schema"].lower() for row in tables}),
        "table_count": len(tables),
        "field_count": len(fields),
        "table_comment_count": sum(1 for row in tables if row.get("table_comment")),
        "column_comment_count": sum(1 for row in fields if row.get("column_comment")),
        "primary_key_table_count": sum(1 for row in tables if row.get("primary_key_columns")),
        "data_type_distribution": dict(type_counter.most_common()),
        "files": {
            "tables_jsonl": "transfusion_db_metadata.tables.jsonl",
            "fields_jsonl": "transfusion_db_metadata.fields.jsonl",
            "table_index": "transfusion_db_metadata.table_index.json",
            "column_index": "transfusion_db_metadata.column_index.json",
            "readme": "README.md",
        },
    }
    write_jsonl(out_dir / "transfusion_db_metadata.tables.jsonl", tables)
    write_jsonl(out_dir / "transfusion_db_metadata.fields.jsonl", fields)
    (out_dir / "transfusion_db_metadata.table_index.json").write_text(
        json.dumps(table_index, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (out_dir / "transfusion_db_metadata.column_index.json").write_text(
        json.dumps(column_index, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (out_dir / "metadata.json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")
    top_tables = sorted(tables, key=lambda row: row["column_count"], reverse=True)[:20]
    write_readme(out_dir, source, metadata, top_tables)
    return metadata


def main() -> int:
    parser = argparse.ArgumentParser(description="Build transfusion DB metadata KB from SQL Server DDL")
    parser.add_argument("--source")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    source = Path(args.source) if args.source else default_source()
    metadata = build(source, Path(args.out_dir))
    print(json.dumps(metadata, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
