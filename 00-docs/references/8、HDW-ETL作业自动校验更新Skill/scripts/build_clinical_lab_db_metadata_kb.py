#!/usr/bin/env python3
"""Build a local KB from the clinical-lab SQL Server metadata dictionary."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from datetime import datetime
import json
from pathlib import Path
import re
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT_DIR = ROOT / "references" / "clinical-lab-db-metadata"

CREATE_TABLE_RE = re.compile(
    r"CREATE\s+TABLE\s+(?P<table>(?:\[[^\]]+\]\.)?(?:\[[^\]]+\]|[A-Za-z0-9_]+))\s*\(",
    re.IGNORECASE,
)
BLOCK_COMMENT_RE = re.compile(r"/\*(?P<body>.*?)\*/", re.S)
ALTER_ADD_RE = re.compile(
    r"^\s*Alter\s+table\s+(?P<table>(?:\[[^\]]+\]\.)?(?:\[[^\]]+\]|[A-Za-z0-9_]+))\s+ADD?\s+(?P<column>\[[^\]]+\]|[A-Za-z0-9_]+)\s+(?P<rest>.+)$",
    re.IGNORECASE | re.MULTILINE,
)


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    preferred = desktop / "临床检验元数据字典.sql"
    if preferred.exists():
        return preferred
    matches = sorted(desktop.glob("*临床检验*元数据字典*.sql")) + sorted(desktop.glob("*检验*元数据*.sql"))
    if not matches:
        raise FileNotFoundError("Cannot find clinical-lab metadata SQL on Desktop")
    return matches[0]


def read_sql(path: Path) -> str:
    for encoding in ("utf-8-sig", "utf-8", "gb18030"):
        try:
            return path.read_text(encoding=encoding)
        except UnicodeDecodeError:
            continue
    return path.read_text(encoding="utf-8", errors="replace")


def clean_identifier(value: str | None) -> str | None:
    if not value:
        return None
    value = value.strip()
    if "." in value:
        return ".".join((part.strip().strip("[]") for part in value.split(".")))
    return value.strip("[]")


def split_table_name(raw: str) -> tuple[str, str]:
    value = clean_identifier(raw) or raw
    if "." in value:
        schema, table = value.rsplit(".", 1)
        return schema or "dbo", table
    return "dbo", value


def parse_table_header(comment_body: str | None) -> tuple[str | None, str | None]:
    if not comment_body:
        return None, None
    for line in comment_body.splitlines():
        match = re.search(r"\bTABLE:\s*(?P<table>\S+)\s*(?P<comment>.*?)\s*$", line, re.IGNORECASE)
        if match:
            table = match.group("table").strip()
            comment = match.group("comment").strip() or None
            return table, comment
    return None, None


def find_previous_table_comment(sql: str, position: int) -> tuple[str | None, str | None]:
    comments = list(BLOCK_COMMENT_RE.finditer(sql, max(0, position - 1000), position))
    if not comments:
        return None, None
    return parse_table_header(comments[-1].group("body"))


def find_matching_paren(sql: str, open_index: int) -> int:
    depth = 0
    quote: str | None = None
    in_line_comment = False
    for index in range(open_index, len(sql)):
        char = sql[index]
        next_char = sql[index + 1] if index + 1 < len(sql) else ""
        if in_line_comment:
            if char in "\r\n":
                in_line_comment = False
            continue
        if quote:
            if char == quote:
                quote = None
            continue
        if char == "-" and next_char == "-":
            in_line_comment = True
            continue
        if char in "'\"":
            quote = char
            continue
        if char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
            if depth == 0:
                return index
    raise ValueError(f"Unmatched parenthesis at offset {open_index}")


def normalize_data_type(value: str) -> str:
    value = value.strip().rstrip(",")
    value = re.sub(r"\s+", " ", value)
    value = re.sub(r"\[([^\]]+)\]", r"\1", value)
    value = re.sub(r"\s*\(\s*", "(", value)
    value = re.sub(r"\s*,\s*", ",", value)
    value = re.sub(r"\s*\)", ")", value)
    return value


def parse_column_rest(rest: str) -> tuple[str, str | None, bool]:
    definition = rest.strip().rstrip(",")
    type_match = re.match(r"(?P<type>(?:\[[^\]]+\]|[A-Za-z0-9_]+)\s*(?:\([^)]*\))?)", definition)
    data_type = normalize_data_type(type_match.group("type")) if type_match else normalize_data_type(definition)
    default_match = re.search(r"\bDEFAULT\s+(?P<default>.+?)(?=\s*,?\s*(?:NOT\s+NULL|NULL)\b|$)", definition, re.IGNORECASE)
    default_value = default_match.group("default").strip().rstrip(",") if default_match else None
    is_nullable = not re.search(r"\bNOT\s+NULL\b", definition, re.IGNORECASE)
    return data_type, default_value, is_nullable


def parse_primary_key_columns(body: str) -> tuple[list[str], str | None]:
    match = re.search(
        r"CONSTRAINT\s+(?P<constraint>\[[^\]]+\]|[A-Za-z0-9_]+)\s+PRIMARY\s+KEY.*?\((?P<columns>.*?)\)",
        body,
        flags=re.IGNORECASE | re.S,
    )
    if not match:
        return [], None
    columns = []
    for item in match.group("columns").split(","):
        token = item.strip()
        token = re.sub(r"\bASC\b|\bDESC\b", "", token, flags=re.IGNORECASE).strip()
        token = clean_identifier(token)
        if token:
            columns.append(token)
    return columns, clean_identifier(match.group("constraint"))


def parse_columns(body: str, pk_columns: list[str], pk_constraint: str | None) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    pk_lower = {column.lower() for column in pk_columns}
    for raw_line in body.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("--"):
            continue
        if re.match(r"^(CONSTRAINT|PRIMARY\s+KEY|FOREIGN\s+KEY|UNIQUE|INDEX)\b", line, re.IGNORECASE):
            continue
        definition, _, comment = line.partition("--")
        definition = definition.strip().rstrip(",")
        if not definition:
            continue
        match = re.match(r"^\s*(?P<column>\[[^\]]+\]|[A-Za-z0-9_]+)\s+(?P<rest>.+)$", definition)
        if not match:
            continue
        column = clean_identifier(match.group("column"))
        if not column:
            continue
        data_type, default_value, is_nullable = parse_column_rest(match.group("rest"))
        rows.append(
            {
                "column_order": len(rows) + 1,
                "column_name": column,
                "column_comment": comment.strip() or None,
                "data_type": data_type,
                "is_nullable": is_nullable,
                "default_value": default_value,
                "is_primary_key": column.lower() in pk_lower,
                "primary_key_constraint": pk_constraint if column.lower() in pk_lower else None,
                "raw_definition": raw_line.strip(),
                "source_kind": "create_table",
            }
        )
    return rows


def previous_comment(sql: str, position: int) -> str | None:
    before = sql[:position].splitlines()
    for line in reversed(before[-5:]):
        stripped = line.strip()
        if not stripped:
            continue
        if stripped.startswith("--"):
            return stripped.lstrip("-").strip() or None
        if stripped.lower() == "go" or stripped.lower().startswith("if "):
            continue
        break
    return None


def parse_alter_comment(comment: str | None, column: str) -> str | None:
    if not comment:
        return None
    patterns = [
        rf"\[\[{re.escape(column)}\]\]\s*(?P<comment>.+)$",
        rf"\[{re.escape(column)}\]\s*(?P<comment>.+)$",
        rf"\b{re.escape(column)}\b\s*(?P<comment>.+)$",
    ]
    for pattern in patterns:
        match = re.search(pattern, comment, flags=re.IGNORECASE)
        if match:
            value = match.group("comment").strip()
            return value or None
    return comment


def parse_sql(sql: str, source: Path) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    tables: list[dict[str, Any]] = []
    fields: list[dict[str, Any]] = []
    fields_by_table: dict[str, set[str]] = defaultdict(set)
    table_comments: dict[str, str | None] = {}

    for table_order, match in enumerate(CREATE_TABLE_RE.finditer(sql), 1):
        schema, table = split_table_name(match.group("table"))
        qualified = f"{schema}.{table}"
        open_index = match.end() - 1
        close_index = find_matching_paren(sql, open_index)
        body = sql[open_index + 1 : close_index]
        header_table, table_comment = find_previous_table_comment(sql, match.start())
        if header_table and header_table.lower() != table.lower():
            table_comment = table_comment
        pk_columns, pk_constraint = parse_primary_key_columns(body)
        column_rows = parse_columns(body, pk_columns, pk_constraint)
        table_comments[table.lower()] = table_comment
        for row in column_rows:
            row.update(
                {
                    "source_file": str(source),
                    "schema_name": schema,
                    "table_name": table,
                    "qualified_table_name": qualified,
                    "table_comment": table_comment,
                    "table_order": table_order,
                }
            )
            fields_by_table[table.lower()].add(row["column_name"].lower())
            fields.append(row)
        tables.append(
            {
                "source_file": str(source),
                "schema_name": schema,
                "table_name": table,
                "qualified_table_name": qualified,
                "table_comment": table_comment,
                "table_order": table_order,
                "column_count": len(column_rows),
                "primary_key_columns": pk_columns,
                "primary_key_constraint": pk_constraint,
                "commented_column_count": sum(1 for row in column_rows if row.get("column_comment")),
            }
        )

    table_order_by_name = {table["table_name"].lower(): table["table_order"] for table in tables}
    schema_by_name = {table["table_name"].lower(): table["schema_name"] for table in tables}
    for match in ALTER_ADD_RE.finditer(sql):
        schema, table = split_table_name(match.group("table"))
        table_key = table.lower()
        column = clean_identifier(match.group("column"))
        if not column or column.lower() in fields_by_table[table_key]:
            continue
        data_type, default_value, is_nullable = parse_column_rest(match.group("rest"))
        schema = schema_by_name.get(table_key, schema)
        qualified = f"{schema}.{table}"
        comment = parse_alter_comment(previous_comment(sql, match.start()), column)
        row = {
            "source_file": str(source),
            "schema_name": schema,
            "table_name": table,
            "qualified_table_name": qualified,
            "table_comment": table_comments.get(table_key),
            "table_order": table_order_by_name.get(table_key),
            "column_order": len([field for field in fields if field["table_name"].lower() == table_key]) + 1,
            "column_name": column,
            "column_comment": comment,
            "data_type": data_type,
            "is_nullable": is_nullable,
            "default_value": default_value,
            "is_primary_key": False,
            "primary_key_constraint": None,
            "raw_definition": match.group(0).strip(),
            "source_kind": "alter_table_add",
        }
        fields_by_table[table_key].add(column.lower())
        fields.append(row)

    if fields:
        counts: dict[str, int] = defaultdict(int)
        comments: dict[str, int] = defaultdict(int)
        for field in fields:
            key = field["qualified_table_name"].lower()
            counts[key] += 1
            if field.get("column_comment"):
                comments[key] += 1
        for table in tables:
            key = table["qualified_table_name"].lower()
            table["column_count"] = counts[key]
            table["commented_column_count"] = comments[key]

    return tables, fields


def build_indexes(tables: list[dict[str, Any]], fields: list[dict[str, Any]]) -> tuple[dict[str, Any], dict[str, Any]]:
    table_index = {row["qualified_table_name"].lower(): row for row in tables}
    for table in table_index.values():
        table["fields"] = []
    for row in sorted(fields, key=lambda item: ((item.get("table_order") or 0), item.get("column_order") or 0)):
        table_index.setdefault(
            row["qualified_table_name"].lower(),
            {
                "source_file": row["source_file"],
                "schema_name": row["schema_name"],
                "table_name": row["table_name"],
                "qualified_table_name": row["qualified_table_name"],
                "table_comment": row.get("table_comment"),
                "table_order": row.get("table_order"),
                "column_count": 0,
                "primary_key_columns": [],
                "primary_key_constraint": None,
                "commented_column_count": 0,
                "fields": [],
            },
        )
        table_index[row["qualified_table_name"].lower()]["fields"].append(
            {
                "column_order": row.get("column_order"),
                "column_name": row.get("column_name"),
                "column_comment": row.get("column_comment"),
                "data_type": row.get("data_type"),
                "is_primary_key": row.get("is_primary_key"),
                "is_nullable": row.get("is_nullable"),
                "default_value": row.get("default_value"),
                "source_kind": row.get("source_kind"),
            }
        )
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
                "source_kind": row.get("source_kind"),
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
    text = f"""# 临床检验业务系统元数据知识库

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自临床检验 SQL Server 元数据字典，用于生成、校验和修复临床检验、LIS、检验报告、标本、危急值、TAT、质控相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键和字段中文说明。

## 文件说明

- `clinical_lab_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `clinical_lab_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `clinical_lab_db_metadata.table_index.json`：按 `schema.table` 建立的表级索引，内含字段列表。
- `clinical_lab_db_metadata.column_index.json`：按字段名反查出现在哪些临床检验表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：{metadata["table_count"]}
- 字段数量：{metadata["field_count"]}
- schema 数量：{metadata["schema_count"]}
- 有表注释的表：{metadata["table_comment_count"]}
- 有字段注释的字段：{metadata["column_comment_count"]}
- `ALTER TABLE ADD` 补充字段：{metadata["alter_add_field_count"]}

## 复用规则

1. 生成或修复临床检验相关逻辑前，先查 `clinical_lab_db_metadata.table_index.json` 和 `clinical_lab_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文说明、字段类型、主键、表说明和业务上下文。
3. 该知识库证明临床检验源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果临床检验源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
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


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    sql = read_sql(source)
    tables, fields = parse_sql(sql, source)
    table_index, column_index = build_indexes(tables, fields)
    out_dir.mkdir(parents=True, exist_ok=True)

    schemas = sorted({row.get("schema_name") for row in fields if row.get("schema_name")})
    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "table_count": len(tables),
        "field_count": len(fields),
        "schema_count": len(schemas),
        "schemas": schemas,
        "table_comment_count": sum(1 for row in tables if row.get("table_comment")),
        "column_comment_count": sum(1 for row in fields if row.get("column_comment")),
        "alter_add_field_count": sum(1 for row in fields if row.get("source_kind") == "alter_table_add"),
        "data_type_counts": Counter(row.get("data_type") for row in fields if row.get("data_type")).most_common(),
    }
    top_tables = sorted(tables, key=lambda row: row["column_count"], reverse=True)[:20]

    write_jsonl(out_dir / "clinical_lab_db_metadata.tables.jsonl", tables)
    write_jsonl(out_dir / "clinical_lab_db_metadata.fields.jsonl", fields)
    write_json(out_dir / "clinical_lab_db_metadata.table_index.json", table_index)
    write_json(out_dir / "clinical_lab_db_metadata.column_index.json", column_index)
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
