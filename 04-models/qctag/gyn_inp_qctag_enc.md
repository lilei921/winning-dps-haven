# gyn_inp_qctag_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `gyn_inp_qctag_enc` |
| 对象类型 | TABLE |
| 表注释 | 妇科住院就诊事实表 |
| 字段数 | 67 |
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
| 28 | `gyn_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `gyn_pid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `gyn_pid_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `gyn_ec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `gyn_ec_conserv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `gyn_ec_complex_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `gyn_ec_complex_mdt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `gyn_ec_moltype_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `gyn_cc_init_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `gyn_cc_init_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `gyn_oc_nonsur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `gyn_oc_nonsur_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `gyn_aub_curet_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `gyn_aub_curet_ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `gyn_pfd_implant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `gyn_pfd_implant_sdm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `gyn_pfd_implant_reg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `gyn_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `gyn_endo_recur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `gyn_malig_lv4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `gyn_malig_lv4_mdt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `gyn_ec_sur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `gyn_ec_early_low_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `gyn_ec_early_low_sln_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `gyn_ec_figo2023_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 64 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；67 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
