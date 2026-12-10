# medtech_ris_report_result

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_report_result` |
| 对象类型 | TABLE |
| 表注释 | 检查医技报告结果 |
| 字段数 | 39 |
| 主键 | `medtech_rpt_result_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_result_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_result_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medtech_rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `exam_position` | character varying(7000) | 7000 | — | — | 否 | 否 | — | — |
| 10 | `exam_position_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 1 | — |
| 11 | `exam_property_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `exam_findings` | character varying(7000) | 7000 | — | — | 否 | 否 | — | — |
| 13 | `exam_result` | character varying(7000) | 7000 | — | — | 否 | 否 | — | — |
| 14 | `exam_result_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `exam_result_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `exam_result_unit` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `exception_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `exam_img_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `exam_img_list` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 20 | `exam_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `exam_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `exam_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `exam_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `infectious_disease_rpt_info` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `infectious_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `infectious_disease_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
