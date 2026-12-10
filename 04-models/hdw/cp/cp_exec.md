# cp_exec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_exec` |
| 对象类型 | TABLE |
| 表注释 | 临床路径执行 |
| 字段数 | 50 |
| 主键 | `cli_path_execution_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_path_execution_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inpat_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inpat_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `inpat_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inpat_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inpat_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `inpat_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `cli_path_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `clin_pathway_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `clin_pathway_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `inpat_cost_min` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 18 | `inpat_cost_max` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 19 | `inpat_std_days_max` | smallint | — | — | — | 否 | 否 | — | — |
| 20 | `inpat_std_days_min` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `cli_path_exec_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `cli_path_exec_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `cli_path_exec_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cli_path_start_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `cli_path_start_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cli_path_start_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `cli_path_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `cli_path_close_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `cli_path_close_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `cli_path_close_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `cli_path_close_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `cli_path_exit_reason_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `cli_path_exit_reason_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `cli_path_exit_reason_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `cli_path_exit_reason_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `cli_path_exit_reason_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `cli_path_exit_reason_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `cli_path_exit_reason_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 42 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 44 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 47 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；50 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
