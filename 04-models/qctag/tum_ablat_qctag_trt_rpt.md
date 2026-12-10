# tum_ablat_qctag_trt_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `tum_ablat_qctag_trt_rpt` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤消融治疗_执行记录 |
| 字段数 | 70 |
| 主键 | `procedure_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `procedure_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `treat_mode_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `treat_mode_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `treat_mode_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 13 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `trt_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `trt_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `trt_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `ablat_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `first_ablt_proc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `last_ablt_proc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `hospital_stay_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 31 | `ablt_proc_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 32 | `ablt_enc_anchor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `ablt_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ablt_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ablt_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `ablt_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `ablt_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `ablt_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `plan_lesion_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 40 | `compl_les_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 41 | `tum_max_dia_cm` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 42 | `pta_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 43 | `org_dysf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `child_pugh_grade` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 45 | `ecog_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 46 | `asa_grade` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 47 | `thy_beni_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `thy_mali_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `ablt_ind_ok_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `ablt_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `ablt_bleed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `ablt_pneu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `ablt_org_inj_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `ablt_sev_inf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `tum_lt_2cm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
