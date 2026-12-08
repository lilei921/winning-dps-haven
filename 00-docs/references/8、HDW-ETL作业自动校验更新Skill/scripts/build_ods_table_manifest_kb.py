#!/usr/bin/env python3
"""Build the ODS table schema-ownership KB from ods_table_manifest.md."""

from __future__ import annotations

import argparse
from collections import defaultdict
from datetime import datetime
import json
from pathlib import Path
import re
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = Path.home() / "Desktop" / "ods_table_manifest.md"
DEFAULT_OUT_DIR = ROOT / "references" / "ods-table-manifest"


def parse_manifest(source: Path) -> list[dict[str, Any]]:
    text = source.read_text(encoding="utf-8-sig")
    rows: list[dict[str, Any]] = []
    current_schema: str | None = None
    for line in text.splitlines():
        heading = re.match(r"^##\s+(`?)(ods_[A-Za-z0-9_]+)\1\s*$", line.strip())
        if heading:
            current_schema = heading.group(2).lower()
            continue
        if not current_schema or not line.strip().startswith("|") or "`" not in line:
            continue
        parts = [part.strip() for part in line.strip().strip("|").split("|")]
        if len(parts) < 5 or not parts[0].isdigit():
            continue
        table_match = re.search(r"`([^`]+)`", parts[1])
        source_match = re.search(r"`([^`:]+):(\d+)`", parts[4])
        if not table_match:
            continue
        table_name = table_match.group(1).lower()
        try:
            field_count = int(parts[3].replace(",", ""))
        except ValueError:
            field_count = None
        rows.append(
            {
                "schema_name": current_schema,
                "table_name": table_name,
                "qualified_table_name": f"{current_schema}.{table_name}",
                "table_comment": parts[2] or None,
                "field_count": field_count,
                "source_script": source_match.group(1) if source_match else None,
                "table_definition_line": int(source_match.group(2)) if source_match else None,
                "manifest_order": int(parts[0]),
                "source_manifest": str(source),
            }
        )
    return rows


def write_kb(rows: list[dict[str, Any]], source: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    schema_index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    table_to_schema: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        schema_index[row["schema_name"]].append(row)
        table_to_schema[row["table_name"]].append(
            {
                "schema_name": row["schema_name"],
                "qualified_table_name": row["qualified_table_name"],
                "field_count": row["field_count"],
                "source_script": row["source_script"],
                "table_definition_line": row["table_definition_line"],
            }
        )
    for schema_rows in schema_index.values():
        schema_rows.sort(key=lambda row: (row["manifest_order"], row["table_name"]))
    for table_rows in table_to_schema.values():
        table_rows.sort(key=lambda row: (row["schema_name"], row["qualified_table_name"]))

    records_path = out_dir / "ods_table_manifest.tables.jsonl"
    with records_path.open("w", encoding="utf-8") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")
    (out_dir / "ods_table_manifest.schema_index.json").write_text(
        json.dumps(schema_index, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    (out_dir / "ods_table_manifest.table_to_schema_index.json").write_text(
        json.dumps(table_to_schema, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "schema_count": len(schema_index),
        "table_count": len(rows),
        "schemas": {schema: len(items) for schema, items in sorted(schema_index.items())},
        "duplicate_table_names": {
            table: items for table, items in sorted(table_to_schema.items()) if len(items) > 1
        },
        "files": {
            "tables_jsonl": records_path.name,
            "schema_index": "ods_table_manifest.schema_index.json",
            "table_to_schema_index": "ods_table_manifest.table_to_schema_index.json",
            "metadata": "metadata.json",
            "readme": "README.md",
        },
    }
    (out_dir / "metadata.json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")
    (out_dir / "README.md").write_text(readme(source, metadata), encoding="utf-8")
    return metadata


def readme(source: Path, metadata: dict[str, Any]) -> str:
    text = f"""# ODS Table Manifest Knowledge Base

Source file: `{source}`  
Generated at: `{metadata["generated_at"]}`

## Purpose

This KB records the authoritative schema ownership for ODS tables. When generating, validating, or repairing SQL, resolve each source table through this KB first and write the qualified table as `<schema_name>.<table_name>`.

## Files

- `ods_table_manifest.tables.jsonl`: one table per line, including `schema_name`, `table_name`, `qualified_table_name`, field count, source script, and definition line.
- `ods_table_manifest.schema_index.json`: grouped table list by schema.
- `ods_table_manifest.table_to_schema_index.json`: table-name to owning schema lookup for SQL generation and validation.
- `metadata.json`: generation metadata, schema counts, and duplicate table names.

## Scale

- Schemas: {metadata["schema_count"]}
- Tables: {metadata["table_count"]}

## Schema Distribution

| Schema | Tables |
|---|---:|
"""
    for schema, count in metadata["schemas"].items():
        text += f"| `{schema}` | {count} |\n"
    text += """
## Reuse Rules

1. Before writing or repairing SQL, look up every ODS table in `ods_table_manifest.table_to_schema_index.json`.
2. Use the manifest-qualified name, for example `ods_wn_sm.th_busi_operation_info`, instead of assuming `ods_win60`.
3. If a table name appears under multiple schemas, do not guess. Use field metadata and business context to choose; if still ambiguous, report the table as a KB gap.
4. If a SQL script references an ODS table with a schema that is not listed for that table, treat it as a schema mismatch and fix it before delivery.
5. Keep `references/ods-source-table-structure/` as the field-level KB; use this manifest KB as the table-schema ownership KB.
"""
    return text


def main() -> int:
    parser = argparse.ArgumentParser(description="Build ODS table schema-ownership KB")
    parser.add_argument("--source", default=str(DEFAULT_SOURCE))
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    source = Path(args.source)
    out_dir = Path(args.out_dir)
    rows = parse_manifest(source)
    metadata = write_kb(rows, source, out_dir)
    print(json.dumps({"out_dir": str(out_dir), **metadata}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
