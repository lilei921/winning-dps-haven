# outer_medtech_lis_result

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outer_medtech_lis_result` |
| 对象类型 | TABLE |
| 表注释 | 外院检验结果 |
| 字段数 | 39 |
| 主键 | `outer_medtech_lis_result_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outer_medtech_lis_result_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outer_medtech_report_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `index_flow_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `labtest_item_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `labtest_item_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `labtest_index_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `labtest_index_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `labtest_index_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `test_method` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `labtest_result` | text | — | — | — | 否 | 否 | — | — |
| 11 | `reference_value_range` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `labtest_result_unit` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `labtest_result_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `labtest_result_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `labtest_result_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `labtest_ref_value` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `labtest_result_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `labtest_result_qualitative` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `abnormal_prompt` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 20 | `project_mutual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `project_mutual_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `print_serial_number` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `recognition_status_no` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `reason` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 25 | `his_item_code_out` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `trust_item_code_out` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
