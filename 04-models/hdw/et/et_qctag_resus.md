# et_qctag_resus

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_qctag_resus` |
| 对象类型 | TABLE |
| 表注释 | 急诊急救专项_急诊抢救记录 |
| 字段数 | 46 |
| 主键 | `et_resus_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `et_resus_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `resus_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `resus_leave_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `resus_stay_minutes` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 10 | `department_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `department_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `department_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cpr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `cpr_monitor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `prehosp_ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `resus_succ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `resus_coma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `ttm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `survive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `ecpr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `ecpr_dur_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `resus_adm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `resus_leave_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `cpr_exec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `ca_resus_succ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `survive_hour` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `survive_next_resus_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
| 44 | `ecpr_implement_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `fam_non_cpr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `non_death_exit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
