# ecmo_qctag_trt_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ecmo_qctag_trt_rpt` |
| 对象类型 | TABLE |
| 表注释 | ECMO治疗执行报告 |
| 字段数 | 63 |
| 主键 | `ecmo_run_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ecmo_run_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `ecmo_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ecmo_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `ecmo_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `ecmo_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `ecmo_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `ecmo_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `ecmo_dur_hr` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `ecmo_wean_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `ecmo_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `ecmo_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `va_ecmo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `vv_ecmo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `ecpr_mode_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `ecmo_ind_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ecmo_ind_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `wean_surv_48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `pump_stop_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `cann_acc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `compl_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `ecmo_wean_succ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `cir_air_ent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `pump_stop_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `cann_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `bleed_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `hemo_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `thromb_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `limb_isc_nec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `neuro_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `bld_str_inf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 56 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 58 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 60 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；63 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
