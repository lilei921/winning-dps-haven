# ltx_qctag_surg_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ltx_qctag_surg_rpt` |
| 对象类型 | TABLE |
| 表注释 | 肝脏移植技术_手术执行报告 |
| 字段数 | 97 |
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
| 25 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `ltx_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `adult_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hcc_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `liv_benign_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `tum_single_le_5cm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `tum_multi_le3_le3cm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `cold_isch_hours` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 38 | `anhep_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 39 | `surg_hours` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 40 | `intraop_bld_loss_ml` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 41 | `compl_onset_dt` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `reject_onset_dt` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `infect_onset_dt` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `cold_isch_le6h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `cold_isch_6to12h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `cold_isch_gt12h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `anhep_le60min_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `anhep_60to120min_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `anhep_gt120min_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `surg_time_le6h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `surg_time_6to10h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `surg_time_gt10h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `intraop_bld_loss_ge2k_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `post_ead_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `unplan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `vasc_comp_1w_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `vasc_comp_1m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `vasc_comp_3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `reject_1w_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `reject_1m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `reject_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `reject_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `bil_comp_1m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `bil_comp_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `bil_comp_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `mdr_infect_1w_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `mdr_infect_1m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `mdr_infect_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `mdr_infect_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `death_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `upload_recv_org` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 78 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `upload_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `data_compl_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 81 | `case_auth_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 82 | `rpt_within_72h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 87 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 89 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 90 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 91 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 92 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 93 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 94 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 96 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；97 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
