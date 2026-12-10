# rad_impl_qctag_surg_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rad_impl_qctag_surg_rpt` |
| 对象类型 | TABLE |
| 表注释 | 放射性粒子技术_植入手术报告 |
| 字段数 | 84 |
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
| 25 | `procedure_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `treat_mode_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `treat_mode_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `treat_mode_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `bseed_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `tps_plan_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `tps_plan_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `target_volume_cm3` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `prescription_dose_gy` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `seed_activity_mbq` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 36 | `post_dosim_verify_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `post_dosim_verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `tum_max_dia_cm` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 39 | `meta_les_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 40 | `max_meta_dia_cm` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 41 | `kps_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 42 | `exp_surv_mon` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 43 | `complication_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `compl_occur_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `cmpl_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `cmpl_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `lung_soli_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `superf_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `bone_adj_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `pelv_soli_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `abd_org_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `intra_cra_tum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `interv_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `indic_corr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `pre_tps_fin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `post_dosi_veri_fin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `punc_main_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `punc_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `punc_bleed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `punc_pneu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `punc_nerve_inj_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `rad_main_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `rad_skin_ulc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `rad_pneu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `rad_myel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `rad_cyst_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `rad_enter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `rad_brain_nec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 74 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 76 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 77 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 79 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 80 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 81 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 82 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 83 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；84 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
