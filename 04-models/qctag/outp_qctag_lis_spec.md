# outp_qctag_lis_spec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_qctag_lis_spec` |
| 对象类型 | TABLE |
| 表注释 | 门诊专项_检验标本业务表 |
| 字段数 | 39 |
| 主键 | `lis_spec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `lis_spec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `lis_spec_barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `collect_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `collect_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `collect_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `collect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `collect_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `collect_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `collect_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `spec_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `spec_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `spec_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `iv_spec_collect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `spec_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
