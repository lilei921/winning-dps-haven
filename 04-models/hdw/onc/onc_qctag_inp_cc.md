# onc_qctag_inp_cc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `onc_qctag_inp_cc` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤专业_宫颈癌报告表 |
| 字段数 | 123 |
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
| 17 | `clin_tnm_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `clin_tnm_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `path_tnm_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `path_tnm_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `post_tnm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `clin_figo_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `clin_figo_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `pe_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `alt_inform_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `tb_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `std_mr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `no_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `case_sum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `clin_rsc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `hpv_vacc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `lt45_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `gt45_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `first_tnm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `mol_need_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `mol_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `mol_info_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `path_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `path_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `mdt_need_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `mdt_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `first_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `first_trt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `first_tumor_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `first_tumor_drug_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `onc_surg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `surg_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `radchm_imm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `rt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `erly_rh_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `rt_qual_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `surg_ind_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `peval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `srcd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `abx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `abx_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `mg_neg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `mg_neg_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `lt2b_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `upgrd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `pt1b1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `pt1b1n0_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `pt1b1n0_rchm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `ln_neg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `t1_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `ln_stg_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `step_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `fert_wish_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `fert_impl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `fert_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `fert_com_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `ib1_fert_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `ib1_fert_com_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `fert_elig_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `posttx_type` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `vte_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `vte_hi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `bleed_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `vte_prev_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `vte_occ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `fup2y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `fup30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `fistula_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `pedu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `ib1_mg_neg_fup2y_recur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `recur2y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `fup5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `fup5y_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `rt_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `surg_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `onc_qc_002_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `onc_qc_003_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `onc_qc_004_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `onc_qc_005_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `onc_qc_006_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `onc_qc_008_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 98 | `onc_qc_009_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `onc_qc_010_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `onc_qc_011_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 101 | `onc_qc_012_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 102 | `onc_qc_013_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 103 | `onc_qc_014_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 104 | `onc_qc_015_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 105 | `onc_qc_016_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 106 | `onc_qc_017_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 107 | `onc_qc_018_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 108 | `onc_qc_019_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 109 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 113 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 115 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 116 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 117 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 118 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 119 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 120 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 121 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 122 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 123 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；123 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
