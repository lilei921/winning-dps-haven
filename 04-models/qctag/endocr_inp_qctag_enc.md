# endocr_inp_qctag_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `endocr_inp_qctag_enc` |
| 对象类型 | TABLE |
| 表注释 | 内分泌科住院就诊事实表 |
| 字段数 | 68 |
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
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `first_exam_ther_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `first_trans_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `mahp_upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 20 | `inp_48h_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `inp_8h_ord_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `high_abn_cost_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `irrev_disch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `med_dispute_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `inp_day_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 28 | `main_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `main_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `main_dx_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `endo_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `endo_t2dm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `endo_gd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `endo_tao_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `endo_thca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `endo_rh_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `endo_acro_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `endo_cs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `endo_op_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `endo_t2dm_cv_scrn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `endo_t2dm_dr_scrn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `endo_t2dm_dkd_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `endo_t2dm_dpn_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `endo_t2dm_as_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `endo_t2dm_df_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `endo_t2dm_sevcomp_mdt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `endo_gd_trab_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `endo_tao_img_coll_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `endo_thca_cyto_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `endo_rh_arr_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `endo_acro_igf1_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `endo_cs_dex_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `endo_op_frax_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
