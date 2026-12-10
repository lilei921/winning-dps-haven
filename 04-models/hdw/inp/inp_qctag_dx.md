# inp_qctag_dx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_dx` |
| 对象类型 | TABLE |
| 表注释 | 住院诊断事实记录表 |
| 字段数 | 93 |
| 主键 | `diagnosis_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `diagnosis_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `diagnosis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `admit_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `admit_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `admit_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `disch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `disch_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `disch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `admission_condition_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `no_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `op_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `post_pe_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `post_dvt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `post_sepsis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `post_hemor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `post_dehisc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `post_sudden_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `post_resp_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `post_metab_dis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `op_rel_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `op_foreign_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `anes_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `post_pulm_dis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `op_punct_inj_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `post_aki_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `post_digest_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `post_circ_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `post_neuro_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `post_eye_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `post_ear_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `post_musc_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `post_uro_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `post_oral_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `impl_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `cv_impl_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `gu_impl_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `ort_impl_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `oth_impl_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `trans_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `replamp_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `oth_op_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `neonat_trauma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `vag_deliv_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `cs_deliv_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `press_inj_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `infus_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `trfus_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `iatro_ptx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `fall_hip_fract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `icu_vap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `icu_clabsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `icu_cauti_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `drug_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `abx_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `antidiab_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `chemo_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `anticoag_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `analg_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `cardiovas_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `contrast_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 83 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 85 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 86 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 87 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 88 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 89 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 90 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 91 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 92 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；93 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
