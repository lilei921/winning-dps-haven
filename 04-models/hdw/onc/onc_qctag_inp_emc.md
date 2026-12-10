# onc_qctag_inp_emc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `onc_qctag_inp_emc` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤专业_子宫内膜癌报告表 |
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
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `clin_figo_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `clin_figo_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `figo_stg1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `los_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 22 | `emc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `rt_qual_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `cplx_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `preop_mdt_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `peval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `abd_lav_samp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `erl_emc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `erl_typ2_emc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `erl_hrmr_emc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `nt_rmv_samp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `mis_surg_suc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `sub_tc_omt_op_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `ln_stg_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `sln_bio_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `sln_ultstg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `mol_need_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `mol_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `adj_ind_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `adj_trt_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `emc_op_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `emc_path_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `peri_abx_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `peri_abx_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `sae_occ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `sae_disc_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `fert_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `fert_com_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `fu_edu_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `fu30d_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `post30d_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `post2y_recur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `fu2y_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `fu2y_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `fu5y_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `fu5y_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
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
