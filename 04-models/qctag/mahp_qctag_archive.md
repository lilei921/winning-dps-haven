# mahp_qctag_archive

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_qctag_archive` |
| 对象类型 | TABLE |
| 表注释 | 病案管理_首页归档汇总 |
| 字段数 | 126 |
| 主键 | `mahp_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 3 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `inpat_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `mahp_archived_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 13 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `mahp_archive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `admit_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `admit_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `admit_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `disch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `disch_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `disch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `primary_diag_name` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 30 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surgeon_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surgeon_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `ctmri_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `ctmri_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `path_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `path_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `bac_culture_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `bac_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `atb_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `atb_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `chemo_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `chemo_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `radio_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `radio_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `implant_mat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `implant_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `blood_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `blood_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `rescue_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `rescue_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `ic_sign_exists_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `ic_sign_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `surg_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `archive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `archive_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `dx_corr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `dx_cd_corr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `surg_corr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `surg_cd_corr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `malig_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `wr_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `cpy_err_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `grade_a_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `adm24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `surg_opr24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `dis24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `fp24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `arch2d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 72 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 74 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 75 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 77 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 78 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 79 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `fp_required_total_cnt` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `fp_required_filled_cnt` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `fp_required_full_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `fp_qual_excellent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `fp_cost_accurate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `fp_upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `day_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `inpat_outpat_diag_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `adm_dischg_diag_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `preop_postop_diag_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `cli_patho_diag_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `radia_patho_diag_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `vte_occ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `total_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 97 | `co_pay_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 98 | `self_pay_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 99 | `other_pay_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 100 | `medsvc_general_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 101 | `medsvc_general_treatoper_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 102 | `medsvc_nursing_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 103 | `medsvc_other_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 104 | `pathology_diagnosis_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 105 | `laboratory_diagnosis_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 106 | `imaging_diagnosis_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 107 | `clinical_diagnosis_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 108 | `none_oper_therapy_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 109 | `oper_therapy_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 110 | `rehabilitation_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 111 | `tcm_treatment_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 112 | `western_medicine_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 113 | `tcm_patent_medicine_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 114 | `tcm_herbal_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 115 | `blood_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 116 | `albumin_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 117 | `globulin_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 118 | `coagulation_factor_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 119 | `cell_factor_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 120 | `examination_material_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 121 | `treatment_material_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 122 | `operation_material_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 123 | `other_cost` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 124 | `first_grade_care_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 125 | `second_grade_care_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 126 | `third_grade_care_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；126 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
