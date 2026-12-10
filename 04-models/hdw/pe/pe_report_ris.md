# pe_report_ris

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_report_ris` |
| 对象类型 | TABLE |
| 表注释 | 体检报告(检查) |
| 字段数 | 37 |
| 主键 | `pe_ris_report_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_ris_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pe_ris_report_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medtech_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `exam_position` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `exam_position_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 1 | — |
| 8 | `exam_findings` | text | — | — | — | 否 | 否 | — | — |
| 9 | `exam_result` | text | — | — | — | 否 | 否 | — | — |
| 10 | `exam_data_record` | text | — | — | — | 否 | 否 | — | — |
| 11 | `exam_purpose` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `inspection_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `inspection_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `inspection_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `review_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `review_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `review_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `review_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `released_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `medtech_rpt_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `medtech_rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `medtech_rpt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `import_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `postive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
