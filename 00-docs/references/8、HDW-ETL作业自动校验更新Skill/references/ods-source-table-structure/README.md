# ODS 数据源表结构知识库

来源文件：`ODS数据源表结构说明.csv`  
生成时间：`2026-06-12T21:48:40`

## 文件说明

- `ods_source_table_structure.fields.jsonl`：逐字段知识库，一行一个 ODS 字段记录，最适合模型按行检索。
- `ods_source_table_structure.table_index.json`：按 `ods_name + table_name` 聚合的表级索引。
- `ods_source_table_structure.relation_index.json`：直接关联字段索引，记录源字段到目标 ODS/表/字段。
- `metadata.json`：来源、生成时间、字段规模和列说明。

## 数据规模

- 字段记录数：14414
- ODS 数量：6
- 表数量：273
- 直接关联字段数：798

## JSONL 字段说明

核心字段：

- `ods_name`：ODS 数据源/库名。
- `table_name` / `table_comment`：源表名和表中文说明。
- `column_order` / `column_name` / `column_comment`：字段序号、字段名、字段中文说明。
- `data_type`：字段类型。
- `is_primary_key`：是否主键。
- `is_nullable`：是否可为空。
- `default_value`：默认值。
- `has_direct_relation`：是否直接关联字段。
- `direct_target_ods` / `direct_target_table` / `direct_target_column`：直接关联目标。
- `direct_relation_type` / `direct_relation_comment`：关联类型和关系说明。
- `source_script`：来源脚本。
- `table_definition_line` / `column_definition_line`：表定义和字段定义行号。
- `is_ai_generated_column_comment`：字段中文名是否 AI 生成。

## 建议检索方式

1. 查某张表结构：先读 `table_index.json`，按 `ods_name + table_name` 精确匹配。
2. 查字段明细：用 `rg '"table_name":"表名"' ods_source_table_structure.fields.jsonl`。
3. 查字段出现位置：用 `rg '"column_name":"字段名"' ods_source_table_structure.fields.jsonl`。
4. 查直接关联：优先读 `relation_index.json`，或筛选 `has_direct_relation=true`。

## ODS 分布

| ODS | 字段记录数 |
|---|---:|
| ods_win60 | 8497 |
| ods_wn_lis | 2049 |
| ods_blsj | 1824 |
| ods_wn_sm | 1216 |
| ods_wn_icu | 655 |
| ods_nms | 173 |

## 字段数最多的表 Top 20

| ODS | 表名 | 表中文说明 | 字段数 | 主键 |
|---|---|---|---:|---|
| ods_blsj | aers_event | 事件主表 | 754 | id |
| ods_blsj | aers_ywbl_hl_ddzc | 跌倒事件 | 304 | eventid |
| ods_win60 | mahp_dmts_clinical_operation |  | 286 | mahp_dmts_clini_operation_id |
| ods_win60 | mahp_dmts_icd_operation |  | 286 | mahp_dmts_icd_operation_id |
| ods_wn_sm | th_busi_doc_anaes_rec | 麻醉记录单 | 216 | anarecordid |
| ods_win60 | cis_outpatient_encounter | 门急诊就诊 | 214 | encounter_id |
| ods_wn_lis | lis_list |  | 200 | applyno |
| ods_blsj | aers_ywblsj_hl |  | 187 | eventid |
| ods_wn_sm | th_busi_operation_info | 手术信息表 | 183 | regoptid |
| ods_wn_lis | mis_sample |  | 181 | applyno |
| ods_wn_lis | lis_ordermaster |  | 175 | orderno |
| ods_win60 | mahp_dmts_main |  | 169 | mahp_dmts_id |
| ods_wn_lis | dv_qt_sample_list |  | 158 | serialno |
| ods_wn_sm | th_busi_doc_anaes_pacu_rec | 复苏室记录单 | 150 | id |
| ods_win60 | inp_cli_order_item | 新住院医嘱项 | 144 | cli_order_item_id |
| ods_wn_lis | lis_instrument |  | 142 | instid |
| ods_win60 | inp_cli_order | 新住院医嘱 | 137 | cli_order_id |
| ods_wn_lis | dv_qt_report_list |  | 136 | serialno |
| ods_win60 | inpatient_bill_detail | 住院账单明细 | 133 | inpatient_bill_detail_id |
| ods_win60 | inpatient_rhb_record | 住院病历簿 | 131 | inp_rhb_record_id |

## Schema Ownership

Table schema ownership is maintained separately in `references/ods-table-manifest/`.
When generating or repairing SQL, first resolve the table name with
`references/ods-table-manifest/ods_table_manifest.table_to_schema_index.json`,
then use this field-level KB to choose columns and joins.
