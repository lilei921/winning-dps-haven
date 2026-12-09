---
name: etl-mapping-flow
description: Orchestrate end-to-end ETL field mapping from source and target table documents into mapping SQL. Use when users provide source/target table structures in Word, Excel, PDF, Markdown, SQL, or text files and ask to convert documents, compare fields, generate mapping SQL, 字段映射, 映射SQL, 源表目标表映射, or ETL映射.
---

# ETL Mapping Flow

Use this skill as the coordinator for document-to-SQL mapping work. Delegate document normalization to `file-to-md` and mapping SQL generation to `sql-mapping`.

## Inputs

Require:

- Source table document path
- Target table document path

Accept optional context:

- Output directory
- PDF parsing config or layout notes
- Target database type or SQL dialect
- Target table name when the target document contains multiple tables

## Output Directory

Use `C:\Users\shiyi\.codex\skills\5-sql-mapping\output` as the default output directory for all generated artifacts unless the user explicitly provides another output directory. Create the directory if it does not exist.

Place these artifacts there:

- Normalized source structure file
- Normalized target structure file
- Generated mapping SQL file
- Mapping summary and review notes
- Any machine-readable mapping detail file, such as CSV or JSON

## Workflow

1. Inspect both input paths and identify file types.
2. Normalize `.docx`, `.xlsx`, `.xls`, and `.pdf` files with `file-to-md`.
3. Use `.md`, `.sql`, and `.txt` directly only after confirming they contain usable field definitions or DDL.
4. Preserve multi-table context; do not merge unrelated source or target tables.
5. Invoke `sql-mapping` with the normalized source and target structures.
6. Return the normalized source path, normalized target path, generated SQL path, and mapping quality notes.

## Normalization Rules

- Treat SQL files as DDL sources.
- Treat Markdown tables, field lists, and data dictionaries as structure sources when field names and meanings are readable.
- For PDFs with unusual layouts, use the provided parsing config before falling back to generic extraction.
- Keep original field names, data types, comments, and table names whenever available.
- Do not invent source or target fields that are absent from the provided artifacts.

## Mapping Review

Always report:

- Matched field count and unmatched source/target fields.
- Fields matched by name, alias, or business meaning.
- Ambiguous matches that need manual confirmation.
- Any unusually low mapping rate or missing key fields.

If the mapping quality is weak, explain the likely cause and suggest the smallest manual review needed.

## Trigger Examples

- 根据源表和目标表文档生成映射 SQL
- 把这两个表结构文件转成字段映射脚本
- 先把 Word/Excel/PDF 转 Markdown，再生成 ETL 映射
- Compare source and target table structures and create mapping SQL
## SQL Mapping Handoff Contract

When handing normalized source/target structures to `sql-mapping`, enforce these requirements:

- Generate only pure `SELECT` mapping SQL. Do not generate insert/upsert/load statements unless the user explicitly asks for them.
- For every target table SQL block, include a header with:
  - target table code and Chinese name;
  - mapping rate, calculated as non-NULL mapped target fields divided by total target fields;
  - matched/total counts and high/medium/low confidence counts;
  - primary source table and candidate source tables;
  - source table relationship notes.
- For multi-source mappings, include table relationships in both places:
  - header comments, as readable `LEFT JOIN source alias ON key = key; reason`;
  - SQL body, as actual `LEFT JOIN ... ON ...` clauses.
- Avoid relationship placeholders such as `ON 1 = 1`. Use them only when the source documents truly lack relationship keys, and mark the missing key as a review item.
- Keep every target field in the `SELECT` list. Use `NULL AS target_field` for unmatched fields with a reason in the line comment.
- Before returning, validate:
  - no insert statement literal appears in generated SQL;
  - number of `SELECT` blocks equals the number of target tables;
  - number of mapping-rate headers equals the number of target tables;
  - number of relationship headers equals the number of target tables;
  - every SQL alias used in expressions is defined in `FROM` or `JOIN`;
  - no trailing comma appears immediately before `FROM`;
  - machine-readable detail rows equal target field count.
