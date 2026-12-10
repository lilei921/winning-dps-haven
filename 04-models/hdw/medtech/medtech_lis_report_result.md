# medtech_lis_report_result

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lis_report_result` |
| 对象类型 | TABLE |
| 表注释 | 检验医技报告结果 |
| 字段数 | 47 |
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
| 9 | `labtest_index_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `labtest_index_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `labtest_index_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `labtest_index_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `labtest_index_abbr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `labtest_result` | character varying(8000) | 8000 | — | — | 否 | 否 | — | — |
| 15 | `labtest_result_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `labtest_result_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `labtest_result_unit` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `labtest_result_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `labtest_result_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `labtest_result_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `labtest_ref_value` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 22 | `labtest_result_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `labtest_result_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `labtest_result_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `lab_exam_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `lab_exam_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `lab_exam_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `critical_value` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 29 | `critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `cv_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `color_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `infectious_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `infectious_disease_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `print_serial_number` | integer | — | — | — | 否 | 否 | — | — |
| 35 | `print_group_number` | integer | — | — | — | 否 | 否 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
