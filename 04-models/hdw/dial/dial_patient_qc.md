# dial_patient_qc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_patient_qc` |
| 对象类型 | TABLE |
| 表注释 | 透析患者质控 |
| 字段数 | 75 |
| 主键 | `dial_patient_qc_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_patient_qc_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_patient_qc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `dial_main_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `schedule_at` | date | — | — | — | 否 | 否 | — | — |
| 5 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `schedule_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `schedule_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `schedule_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `check_in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `nurse_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `nurse_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `nurse_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `encounter_type_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `sex_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `sex_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sex_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `age` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 29 | `age_unit` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `med_insur_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `med_insur_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `med_insur_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `pat_record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `first_dial_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `new_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `dial_type` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `test_hbv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `test_hcv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `test_syphilis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `test_hiv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `new_pat_test_bbi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `test_bbi_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `hbv_hcv_turn_positive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `spktv_urr_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `ktv_ccr_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `test_b2mg_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `weight_gain_ratio` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 48 | `weight_gain_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `avf_used_time` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 50 | `avf_used_for_ltime_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `test_pet_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `sign_out_pd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `pd_treat_time` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 54 | `test_cbc_e3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `test_crp_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `bp_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `renal_anemia_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `ckd_mbd_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `serum_albumin_control_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `test_bld_biochemistry_e3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `test_ipth_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `test_sf_ts_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `test_pa_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 66 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 67 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 69 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 71 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 72 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；75 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
