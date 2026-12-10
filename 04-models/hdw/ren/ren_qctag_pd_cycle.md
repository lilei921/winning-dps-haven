# ren_qctag_pd_cycle

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ren_qctag_pd_cycle` |
| 对象类型 | TABLE |
| 表注释 | 肾病专业_腹膜透析周期记录 |
| 字段数 | 42 |
| 主键 | `pd_cycle_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pd_cycle_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 5 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `pd_cycle_no` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `pd_exec_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `pd_exec_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pd_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `last_pd_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `pd_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `pd_exit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `exit_reason_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `exit_reason_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `pd_shift_hd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `pd_shift_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `pd_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `pd_abandon_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `pd_peri_happen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `pd_cath_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pd_ultra_failure_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `pd_treat_mons` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 37 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
