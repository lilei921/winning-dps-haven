# inp_qctag_cp

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_cp` |
| 对象类型 | TABLE |
| 表注释 | 住院临床路径事实记录表 |
| 字段数 | 43 |
| 主键 | `inp_cli_path_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_cli_path_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inp_cli_path_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `cli_path_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `clin_pathway_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `clin_pathway_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `inpat_cost_min` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 13 | `inpat_cost_max` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 14 | `inpat_std_days_max` | smallint | — | — | — | 否 | 否 | — | — |
| 15 | `inpat_std_days_min` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `cli_path_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `cli_path_close_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `cp_eligible_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `cp_entry_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `cp_variation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `cp_variation_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `cp_exit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `cli_path_exit_reason_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cli_path_exit_reason_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `cli_path_exit_reason_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `cp_complete_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `cure_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `improve_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 38 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；43 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
