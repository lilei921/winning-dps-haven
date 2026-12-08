# HDW SQL validation and flag output standards

## Scope

This reference records the reusable workflow for validating and repairing HDW extraction SQL exported from DataFactory jobs.

For cross-specialty DF job validation, root-cause classification, dependency-chain analysis, and final completion criteria, first apply `references/df-job-validation-general-rules/`.

Current validated export:

- `runs/麻醉专业质控_副本_sql_export`

## Workflow

1. Back up the SQL export directory before editing.
2. Run static validation against local knowledge bases:

   ```powershell
   python scripts/validate_hdw_sql_against_kb.py --sql-dir runs/麻醉专业质控_副本_sql_export --out-dir runs/hdw_sql_validation
   ```

3. Repair missing or empty flag logic when local KBs provide enough source fields:

   ```powershell
   python scripts/repair_hdw_sql_flag_logic.py --sql-dir runs/麻醉专业质控_副本_sql_export --report-dir runs/hdw_sql_validation
   ```

4. Run rollback-only runtime validation for the repaired/generated SQL. This is mandatory before delivery or DataFactory overwrite:

   ```powershell
   python scripts/check_sql_runtime_rollback.py --sql-dir runs/麻醉专业质控_副本_sql_export --out-dir runs/hdw_sql_validation
   ```

   Database connection settings are read from `C:\Users\Administrator\Desktop\新版skill\DF作业自动校验更新Skill\config\postgresql_connections.json` (relative path `config/postgresql_connections.json`). The live config uses the `password` field; do not print the password in reports or handoff notes.

5. If a source DB is available, run read-only output sampling:

   ```powershell
   python scripts/check_hdw_flag_output_samples.py --sample-size 5000 --out-dir runs/hdw_sql_validation
   ```

## Professional Standard-Output Rule

When the user requests `<XX专业> HDW-ETL脚本校验`, issue repair, and repaired
standard-output generation, always use
`C:\Users\Administrator\Desktop\新版skill\BI-skills` together with the local
knowledge bases in this repository. The final workbook must follow
`references/validation-output-standard-template/` and must be usable as the
baseline for hospital quality-control, medical-affairs, and business-department
coordination.

The repaired standard output must explicitly cover:

1. Basic information: profession, indicator name, policy requirement, and policy
   calculation formula or equivalent calculation explanation.
2. Business standard: business rule and business calculation standard.
3. Calculation standard: statistical caliber, source system, source detail
   fields, and dependent data dictionaries.
4. Data-quality information: whether data is produced and whether reform is
   required.
5. Reform information: whether reform is required, reform type, and reform
   method. Use concrete values such as medical-record template, system
   function, assessment form, source-data access, dictionary mapping, adding
   template nodes, adding assessment forms, adding functions, or maintaining
   dictionary mappings.

After the workbook is generated, the collaboration sequence is: quality-control
reviews the caliber and reform plan first; then teams review data and implement
system/template/dictionary changes in a pipeline mode.

## Output Standard

- Flag values use `98175` for yes/included/hit and `98176` for no/not included/not hit.
- Prefer structured source fields from ODS metadata over text matching.
- Prefer stable coded fields over dictionary display names when source dictionaries are incomplete.
- For numeric comparisons, check that the source value is numeric before casting.
- If the current KBs cannot identify a reliable source, output conservative `98176` and register the missing KB.

## Current Validated Results

Latest static validation output:

- `runs/hdw_sql_validation/validation_report.json`
- `runs/hdw_sql_validation/validation_report.md`

Latest read-only source sample output:

- `runs/hdw_sql_validation/flag_output_sample_report.json`

Latest rollback-only runtime output:

- `runs/hdw_sql_validation/runtime_rollback_check_report.json`

Hardcoded unresolved flag output standard:

- `references/hdw-sql-validation/unresolved-98176-output-standard.md`

Post-repair runtime validation standard:

- `references/hdw-sql-validation/post-repair-runtime-check-standard.md`

Static validation requires:

- no target metadata field missing from public insert column list
- no metadata flag missing from final logic
- no empty flag expression
- no `${HOSPITAL_SOID}` placeholder
- no `SELECT *`
- no `WITH`

Runtime rollback validation requires:

- every generated/repaired SQL file executes inside a transaction and is rolled back
- no syntax error, missing relation/column error, type conversion error, or executable expression error
- `${TIMESTAMP}` and related placeholders are replaced with safe validation literals during the check
- failures must be fixed before delivery; if the database is unavailable, report runtime validation as pending instead of claiming the script is guaranteed error-free

After validation or repair, always report hardcoded unresolved flags separately:

- `98175` means the tag has data / is hit.
- `98176` means the current logic cannot get data.
- Direct constants like `'98176' as xxx_flag` must be listed as unresolved and mapped to missing KB/source needs.
- `CASE WHEN ... THEN '98175' ELSE '98176' END` is acceptable only when it uses real source fields.

## Reference Order For Logic Generation

When completing flag logic, use these references together:

1. `references/hdw-target-table-structure/` for required target columns.
2. `references/hdw-flag-atomic-semantics/` for the standard atomic meaning and expected judgement logic of HDW `*_FLAG` fields before selecting executable ODS/source fields.
3. `references/source-lineage-selection-rules/` for source-lineage boundaries: use business-system, third-party, or ODS sources for judgement logic; do not scan or use HDW `public` result tables as business sources.
4. `references/etl-zero-value-repair-rules/` for zero-value investigation and repair boundaries when `HDW_VALUE=0`, `*_FLAG` is all `98176`/NULL, or ODS/source records do not hit HDW labels.
5. `references/ods-table-manifest/` for authoritative ODS table schema ownership.
6. `references/ods-source-table-structure/` for executable source tables and fields.
7. `references/shouma-db-metadata/` for hand-anesthesia source-system table metadata, field comments, data types, primary keys, and source-side evidence for anesthesia/surgery tags.
8. `references/icu-db-metadata/` for ICU source-system table metadata, field comments, data types, primary keys, and source-side evidence for critical-care tags.
9. `references/clinical-lab-db-metadata/` for clinical-lab/LIS source-system table metadata, field comments, data types, primary keys, and source-side evidence for lab, specimen, critical-value, TAT, and quality-control tags.
10. `references/clinical-lab-qctag-repair-rules/` for reusable clinical-lab quality-tag validation and repair patterns, especially `98175/98176`, hardcoded FLAG classification, report/sample quality tags, `EXISTS` detail checks, non-zero status flags, prefix-coded reasons, and post-DF-overwrite verification.
11. `references/transfusion-db-metadata/` for transfusion/blood-bank source-system table metadata, field comments, data types, primary keys, and source-side evidence for blood component, blood application, compatibility test, blood dispatch, transfusion record, adverse reaction, and quality-control tags.
12. `references/infection-control-db-metadata/` for Winning infection-control source-system table metadata, field comments, data types, primary keys, nullability, and source-side evidence for hospital-acquired infection monitoring, environmental hygiene, hand hygiene, antimicrobial, microbiology, MDRO, suspected-case warning, and infection reporting tags.
13. `references/imaging-db-metadata/` for Winning imaging information source-system table metadata, field comments, data types, primary keys, nullability, remarks, and source-side evidence for imaging, radiology, RIS/PACS, registration, appointment, scheduling, technician, report, quality-control, image processing, equipment maintenance, and consent-form tags.
14. `references/adverse-event-db-metadata/` for Winning adverse-event management source-system table metadata, field comments, data types, primary keys, nullability, remarks, and source-side evidence for AERS, patient-safety, medical/nursing/drug/transfusion adverse reaction, fall, pressure injury, tube dislodgement, event reporting, review, forwarding, tracking, assessment, warning, and fishbone-analysis tags.
15. `references/winex-pe-db-metadata/` for WiNEX physical-exam center source-system table metadata, field comments, data types, primary keys, and source-side evidence for physical-exam, guidance, report, critical-value, RIS/LIS, and package tags.
16. `references/rehab-clinical-db-metadata/` for Winning rehab clinical ecosystem source-system table metadata, field comments, data types, primary keys, not-null/default constraints, remarks, and source-side evidence for rehabilitation treatment, assessment, follow-up, scheduling, order, charging, and closed-loop tags.
17. `references/modifier-hdw-full-columns/` for modifier business expressions, target-field labels, and known target/source associations.
18. `references/tag-data-source-decision-plan/` for tag judgement standards, data source landing points, time anchors, and acquisition methods.
19. `references/hospital-review-2025-quality-indicators/` for regulatory definitions and dependency hints.

## ODS Schema Ownership Rule

- Before generating or repairing SQL, resolve every ODS table through `references/ods-table-manifest/ods_table_manifest.table_to_schema_index.json`.
- Always write the qualified table name with the manifest schema, for example `ods_wn_sm.th_busi_operation_info` instead of assuming `ods_win60.th_busi_operation_info`.
- If a SQL script references a table under a schema that is not listed for that table, treat it as a validation issue and fix the schema before delivery.
- If a table is absent from the manifest or appears under multiple schemas, do not guess. Use field metadata and source evidence; if unresolved, report the missing/ambiguous KB item.
- `references/ods-source-table-structure/` remains the field-level source metadata; the manifest is the table-to-schema ownership authority.

The modifier KB and tag decision-plan KB can define business meaning without an executable source field. In that case, do not invent SQL. Use them to explain the business standard and list the missing source metadata or NLP dependency.

## HDW FLAG Atomic Semantics Rule

- Before validating or repairing any `*_FLAG`, search `references/hdw-flag-atomic-semantics/hdw_flag_atomic_semantics.field_index.json` by `table.field`.
- Treat this KB as the standard semantic layer for the FLAG: business object, judgement topic, data source, judgement logic, time window, and script judgement pattern.
- If current SQL contradicts the atomic semantics, classify it as a logic issue even when the SQL is syntactically executable.
- If atomic semantics are clear but ODS/source metadata cannot confirm executable fields, report the gap as: FLAG standard semantics exists, ODS/source landing not confirmed.
- Do not use this KB alone as executable source evidence. It defines what should be judged; `ods-table-manifest`, `ods-source-table-structure`, source-system metadata, and database samples still decide how to execute it.

## Source-Lineage Selection Rule

- Before searching for a table that can implement a business judgement, read `references/source-lineage-selection-rules/`.
- Business judgement sources must come from source-system metadata, third-party business dictionaries/result tables, ODS manifest, ODS field structure, ODS samples, or already-proven DF source chains.
- Do not scan `HOSPITAL_HDW.public` to find business source tables. HDW `public` tables are target/result tables for output distribution, refresh validation, abnormal-write checks, and downstream indicator verification.
- Do not use a similar field name in a `public` result table as proof that the source system has that field or that the business logic is valid.
- If source-system/third-party/ODS evidence cannot confirm the source, report a KB gap instead of using `public` as a substitute.

## ETL Zero-Value Repair Rule

- When an indicator returns `HDW_VALUE=0`, a `*_FLAG` is all `98176`/NULL, or source records exist but the HDW label does not hit, read `references/etl-zero-value-repair-rules/` before changing SQL.
- Classify the problem as ETL mapping issue, knowledge-base gap, true business no-value, job not executed, abnormal write, or upstream dependency miss.
- Build a funnel count before repair: target cohort, candidate source records, target join coverage, structured/code hit, time-window hit, threshold/exclusion hit, final label hit.
- Do not widen keywords, loosen time windows, or manufacture positive labels just to make the result non-zero.
- If the repaired logic still returns zero after source fields, local-name mapping, time window, and join coverage are verified, report it as a legitimate business-data zero instead of an ETL failure.

## Hand-Anesthesia Source Metadata Rule

- For anesthesia, surgery, operating-room, PACU, and hand-anesthesia tags, search `references/shouma-db-metadata/shouma_db_metadata.fields.jsonl` and `shouma_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use field comments, `data_type`, nullability, primary keys, and table comments together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## ICU Source Metadata Rule

- For ICU, critical-care, intensive-care, vital-sign, nursing-record, scoring, and ICU quality-control tags, search `references/icu-db-metadata/icu_db_metadata.fields.jsonl` and `icu_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as ICU source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use field comments, `data_type`, nullability, primary keys, table comments, and relation metadata together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Clinical Lab Source Metadata Rule

- For clinical-lab, LIS, lab-report, specimen, critical-value, TAT, workload, and lab quality-control tags, search `references/clinical-lab-db-metadata/clinical_lab_db_metadata.fields.jsonl` and `clinical_lab_db_metadata.column_index.json` before declaring a source-system gap.
- For LIS quality-control FLAG validation or repair, also apply `references/clinical-lab-qctag-repair-rules/` before editing SQL. Reuse its patterns for `98175/98176` interpretation, hardcoded `98176` gap classification, report/sample quality tags, `EXISTS` detail-table checks, non-zero status flags, prefix-coded reason classification, composite flags, and `INSERT`/`SELECT` column-count alignment.
- Treat this KB as clinical-lab source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use field comments, `data_type`, nullability, primary keys, table comments, and source kind together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Transfusion Source Metadata Rule

- For transfusion, blood-bank, blood component, blood application, compatibility test, blood dispatch, transfusion record, adverse reaction, and transfusion quality-control tags, search `references/transfusion-db-metadata/transfusion_db_metadata.fields.jsonl` and `transfusion_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as transfusion source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use table comments, field comments, `data_type`, nullability, default values, and primary keys together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Infection-Control Source Metadata Rule

- For infection-control, hospital-acquired infection monitoring, environmental hygiene monitoring, hand hygiene, antimicrobial, microbiology, MDRO, suspected-case warning, and infection reporting tags, search `references/infection-control-db-metadata/infection_control_db_metadata.fields.jsonl` and `infection_control_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as Winning infection-control source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use table comments, field comments, `data_type`, nullability, and primary keys together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Imaging Source Metadata Rule

- For imaging, radiology, RIS, PACS, registration, appointment, scheduling, technician, report, quality-control, image processing, equipment maintenance, and consent-form tags, search `references/imaging-db-metadata/imaging_db_metadata.fields.jsonl` and `imaging_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as Winning imaging information source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use table comments, field comments, `data_type`, nullability, primary keys, and remarks together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Adverse-Event Source Metadata Rule

- For AERS, adverse-event, patient-safety, medical adverse event, nursing adverse event, drug adverse reaction, transfusion adverse reaction, fall, pressure injury, tube dislodgement, event reporting, review, forwarding, tracking, assessment, warning, and fishbone-analysis tags, search `references/adverse-event-db-metadata/adverse_event_db_metadata.fields.jsonl` and `adverse_event_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as Winning adverse-event management source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use table comments, field comments, `data_type`, nullability, primary keys, and remarks together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## WiNEX Physical-Exam Source Metadata Rule

- For physical-exam, health-check, PE report, PE package, guidance, PE critical-value, PE RIS/LIS, and PE order tags, search `references/winex-pe-db-metadata/winex_pe_db_metadata.fields.jsonl` and `winex_pe_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as WiNEX physical-exam source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use field comments, `data_type`, nullability, primary keys, table comments, and remarks together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Rehab Clinical Source Metadata Rule

- For rehabilitation, rehab treatment, rehab assessment, rehab follow-up, therapist scheduling, rehab order, charging-record, and rehab closed-loop tags, search `references/rehab-clinical-db-metadata/rehab_clinical_db_metadata.fields.jsonl` and `rehab_clinical_db_metadata.column_index.json` before declaring a source-system gap.
- Treat this KB as Winning rehab clinical ecosystem source-system evidence, not automatic executable ODS evidence. A field found here still needs ODS schema/table confirmation through `references/ods-table-manifest/` and `references/ods-source-table-structure/`.
- Use business domain, table comments, field comments, `data_type`, primary keys, not-null/default constraints, and remarks together. Do not create flag logic from a matching English field name alone.
- If this KB identifies a plausible source field but the ODS KB or database cannot confirm it, report the gap as: source system field exists, ODS landing/executable source not confirmed.

## Known KB Gaps

The following flags are intentionally conservative until more source metadata is supplied:

- `NULLIPARA_FLAG`: needs obstetric parity/pregnancy/delivery source metadata.
- `CLINIC_PATH_FLAG`: needs clinical pathway enrollment/exit/variance metadata.
- `PLAN_REOP_FLAG`: needs planned reoperation application/order/schedule metadata.
- Organ transplant flags and fields: need transplant registry, donor type, and graft function metadata.
- `INTRAOP_DEV_AE_FLAG`, `AIRT_SURG_FLAG`, `AIRT_CONV_FLAG`: need intraoperative adverse event/device event/airway procedure metadata.
