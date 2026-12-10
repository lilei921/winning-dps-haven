# icu_qctag_adm

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `icu_qctag_adm` |
| 对象类型 | TABLE |
| 表注释 | 重症医学专项_入区就诊记录 |
| 字段数 | 71 |
| 主键 | `icu_patient_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `icu_patient_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `icu_admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `icu_discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `icu_los_hours` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `adm_src_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `adm_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `is_surgery_adm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `et_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `apache_diag_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 18 | `gcs_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `sofa_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 20 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `apache_ii_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 22 | `apache_ii_score_gt15_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `icu_unplan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `icu_entry_out48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `icu_back_24h_or_48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `shock_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `sepsis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `bundle_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `bundle_1h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `bundle_3h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `bundle_6h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `dead_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `brain_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `fatal_index` | numeric(6,4) | — | 6 | 4 | 否 | 否 | — | — |
| 35 | `analgesia_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `sedative_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `consc_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `icu_en_in48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `sp_initiated_hm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `ccuse_1h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `vent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `vap_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `antibact_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `pre_antibact_speci_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `ms_ards_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `ards_prone_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `ards_prone_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `abi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `abi_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `ppv_initiated_sbi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `ppv_initiated_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `restraint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `pi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `icu_dvt_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `organ_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `vessel_cath_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `catheter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `apache_ii_24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
