# icu_patient

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `icu_patient` |
| 对象类型 | TABLE |
| 表注释 | ICU病人信息 |
| 字段数 | 68 |
| 主键 | `icu_patient_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `icu_patient_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `icu_entry_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `icu_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `attending_doc_by_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `attending_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `attending_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `icu_entry_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `icu_entry_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `icu_entry_dx_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `icu_entry_dx_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `bundle_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `bundle_1h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `bundle_3h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `bundle_6h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `icu_dvt_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `icu_unplan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `icu_back_24h_or_48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `vap_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `vent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `dead_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `pi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `restraint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `pre_antibact_speci_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `antibact_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `fatal_index` | numeric(6,4) | — | 6 | 4 | 否 | 否 | — | — |
| 42 | `apache` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 43 | `ards_prone_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `ards_prone_acc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `analgesia_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `sedative_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `abi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `abi_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `icu_entry_out48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `icu_en_in48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `shock_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `sp_initiated_hm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `ccuse_1h_ss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `ms_ards_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `ppv_initiated_sbi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `ppv_initiated_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
