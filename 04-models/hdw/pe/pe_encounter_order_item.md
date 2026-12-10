# pe_encounter_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_encounter_order_item` |
| 对象类型 | TABLE |
| 表注释 | 体检就诊服务项目 |
| 字段数 | 45 |
| 主键 | `pe_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pe_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `pe_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `pe_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `pe_item_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `pe_item_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `pe_item_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `pe_item_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `pe_item_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `pe_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pe_item_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pe_item_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `pe_item_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `pe_item_complete_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `exam_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `exam_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `exam_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `exam_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `review_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `review_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `review_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `review_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `postive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pe_comment` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 27 | `medtech_report_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `pe_ris_report_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `labtest_barcode_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `medtech_rpt_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `medtech_rpt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
