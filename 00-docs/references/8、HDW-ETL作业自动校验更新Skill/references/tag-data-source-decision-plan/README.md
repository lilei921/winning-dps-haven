# 标签数据来源与判定方案 knowledge base

## Source

- Source workbook: `C:\Users\Administrator\Desktop\标签数据来源与判定方案_V2.xlsx`
- Main sheet: `标签数据来源方案`
- Anchor sheet: `源表锚点约定`

This KB is intended to support HDW extraction SQL generation and flag-logic review. It captures business judgement standards, data landing points, executable judgement hints, source-system anchors, and implementation suggestions.

## Files

- `tag_data_source_decision_plan.records.jsonl`
  One record per tag. This is the primary source for logic generation.

- `tag_data_source_decision_plan.source_anchors.jsonl`
  Logical source table anchors and key fields, such as `ED_VISIT`, `PHM_ORDER`, `ECG_REPORT`, `LAB_RESULT`.

- `tag_data_source_decision_plan.code_index.json`
  Index by normalized tag code, for example `_ppci`.

- `tag_data_source_decision_plan.category_index.json`
  Index by tag category.

- `tag_data_source_decision_plan.bucket_index.json`
  Index by judgement bucket.

- `tag_data_source_decision_plan.acquisition_method_index.json`
  Index by data acquisition method, such as dictionary matching, time difference calculation, NLP parsing, or multi-source association.

- `tag_data_source_decision_plan.department_index.json`
  Index by department to communicate with.

- `tag_data_source_decision_plan.logical_table_index.json`
  Index by logical source table names detected in landing/standard text.

- `tag_data_source_decision_plan.source_anchor_index.json`
  Index by logical source table name to anchor row.

- `metadata.json`
  Build metadata and statistics.

## Record Shape

Each tag record contains:

- `tag_code`
- `tag_name_cn`
- `category`
- `bucket`
- `data_acquisition_method`
- `medical_judgement_original`
- `guideline_basis`
- `data_landing`
- `data_landing_steps`
- `executable_standard_and_sources`
- `executable_standard_steps`
- `departments_to_communicate`
- `improvement_suggestion`
- `related_logical_tables`

## How To Use For SQL Generation

1. Use `code_index` when the upstream modifier/tag code is known.
2. Use `category_index`, `bucket_index`, and `acquisition_method_index` to group tags by implementation style.
3. Use `source_anchors` and `logical_table_index` to translate business logic into candidate source tables and time anchors.
4. Cross-check candidate source fields against `references/ods-source-table-structure/` before writing executable SQL.
5. Cross-check target fields against `references/hdw-target-table-structure/`.
6. If the acquisition method is `C NLP解析`, do not invent pure SQL unless an existing structured source field is found. Record it as a missing structured source/NLP dependency.
7. If the acquisition method is `B 时间差计算`, identify both start and end time anchors before generating logic.
8. If the acquisition method is `D 多源关联`, require all participating source tables/fields to be available or document the unresolved dependency.

## Recommended Reference Order

For HDW script generation:

1. HDW target table metadata.
2. ODS source table metadata.
3. `modifier-hdw-full-columns` for target field and modifier relation.
4. This KB for judgement standard, data source, and implementation pattern.
5. Hospital review indicators for regulatory definitions.

## Rebuild

```powershell
$py='C:\Users\Administrator\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe'
& $py .\references\tag-data-source-decision-plan\scripts\build_tag_data_source_decision_plan_kb.py --source 'C:\Users\Administrator\Desktop\标签数据来源与判定方案_V2.xlsx' --out-dir .\references\tag-data-source-decision-plan
```

