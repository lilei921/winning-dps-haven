# inp_qctag_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_encounter` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊事实记录表 |
| 字段数 | 113 |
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
| 15 | `adm_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `adm_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `adm_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `adm_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `adm_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `adm_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `disch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `disch_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `disch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `disch_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `disch_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `disch_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `eicu_disch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `first_exam_ther_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `first_trans_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `mahp_upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `hqms_feed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 35 | `nursing_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `nursing_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `nursing_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `hqms_upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `oper_l3_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `oper_l3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `oper_l4_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `oper_l4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `inp_48h_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `icu_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `inp_8h_ord_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `sup_doc_round_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `oper_sched_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `unplan_op_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `unplan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `unplan_reop48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `unplan_reop31d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `unplan_readmit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `unplan_readmit31d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `disch_nur_lv1_spec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `diff_case_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `disc_conc_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `high_abn_cost_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `death_case_5d_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `med_org_death_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `med_dispute_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `dir_host_death_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `hqms_death_upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `death_upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `oper_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `intraop_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `autotrans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `airt_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `irrev_disch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `periop_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `sur_d0_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `post24h_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `post48h_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `low_risk_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `clinical_pathway_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `newborn_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 81 | `inp_day_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 82 | `actual_inpat_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 83 | `emerg_total_cnt` | smallint | — | — | — | 否 | 否 | — | — |
| 84 | `emerg_succ_cnt` | smallint | — | — | — | 否 | 否 | — | — |
| 85 | `tcm_main_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `critical_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `critically_ill_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 88 | `auto_disch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `cure_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `improve_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `ped_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 96 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 98 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 99 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 100 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 101 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 103 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 105 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `single_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 108 | `single_disease_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 109 | `single_disease_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `admitted_path_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `admitted_path_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 112 | `admitted_path_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `iv_comply_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；113 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
