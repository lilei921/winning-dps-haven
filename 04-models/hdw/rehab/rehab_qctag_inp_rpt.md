# rehab_qctag_inp_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rehab_qctag_inp_rpt` |
| 对象类型 | TABLE |
| 表注释 | 康复医学_患者出院业务表 |
| 字段数 | 63 |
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
| 25 | `primary_oper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `primary_oper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `rehab_disch_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `iv_infusion_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `vte_proph_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `vte_occur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `stroke_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `erh_stroke_rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `stroke_shoulder_prev_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `stroke_shoulder_pain_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `tka_hip_joint_op_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `tka_postop_func_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `erh_tka_rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `sci_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `sci_neuro_func_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `erh_sci_rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `sci_uti_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `neuro_bladder_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `intermittent_cath_impl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `motor_func_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `speech_func_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `swallow_func_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `adl_improve_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
