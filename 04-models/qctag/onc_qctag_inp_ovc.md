# onc_qctag_inp_ovc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `onc_qctag_inp_ovc` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤专业_卵巢癌报告表 |
| 字段数 | 82 |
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
| 17 | `no_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `path_tnm_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `path_tnm_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `clin_figo_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `clin_figo_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `post_figo_tnm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `ovc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `ovc_figo1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `ovc_figo34_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `nact_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `nact_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `pre_nact_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `nonsurg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `pre_nonsurg_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `mol_brca_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `preop_mdt_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `peval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `lv4_surgeon_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `first_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `ovc_crs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `pds_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `adv_comorb_morg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `r0_resection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `ovc_op_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `ovc_path_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `peri_abx_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `peri_abx_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `fert_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `fert_com_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `first_adj_tx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `first_adj_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `first_adj_ae_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `first_maint_tx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `first_maint_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `post_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `fu_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `los_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 55 | `genetic_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `fu_edu_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `post_fu_edu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `fu30d_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `post30d_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `post2y_recur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `fu2y_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `fu2y_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `fu5y_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `fu5y_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；82 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
