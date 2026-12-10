# hsct_qctag_surg_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hsct_qctag_surg_rpt` |
| 对象类型 | TABLE |
| 表注释 | 异基因造血干细胞移植技术_手术执行报告 |
| 字段数 | 74 |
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
| 11 | `transplant_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `admit_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `admit_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `admit_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `disch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `disch_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `disch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `ahsct_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hospital_stay_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `disch_occ_bed_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 35 | `inp_total_fee_amt` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 36 | `inp_drug_fee_amt` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 37 | `indic_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `indic_eval_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `indic_eval_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `indic_unfit_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `engraftment_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `anc_count_val` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 43 | `plt_count_val` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 44 | `blood_stb_day` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 45 | `agvhd_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `agvhd_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `agvhd_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `agvhd_onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `cgvhd_diagnosis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `indication_ok_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `engraft_100d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `sev_agvhd_100d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `cgvhd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `nrm_100d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `death_cause_cls_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `death_cause_cls_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `death_cause_cls_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 64 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 66 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 67 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 69 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 71 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；74 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
