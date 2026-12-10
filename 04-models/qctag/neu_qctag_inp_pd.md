# neu_qctag_inp_pd

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `neu_qctag_inp_pd` |
| 对象类型 | TABLE |
| 表注释 | 神经系统专项_帕金森病 |
| 字段数 | 58 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `hoehn_yahr_stage` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `updrs_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `mmse_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `moca_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 29 | `pd_stddx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `pd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `pd_mrict_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `pd_ldopa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `pd_hyst_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `pd_updrs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `pd_mcscr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `pd_cogscr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `pd_ohscr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `pd_mc_dbs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `pd_mc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `pd_rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `pd_adscr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；58 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
