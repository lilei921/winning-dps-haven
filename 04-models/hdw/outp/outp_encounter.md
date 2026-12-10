# outp_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_encounter` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊 |
| 字段数 | 99 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_cause` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `armymen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `armymen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `age` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 21 | `med_insti_insur_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `encounter_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `encounter_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `encounter_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `mat_high_risk_assess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `biz_resource_pool_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `encounter_register_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `encounter_register_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `encounter_register_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `encounter_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `encounter_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `ess_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `enc_doc_reception_shift_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `enc_doc_reception_shift_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `enc_doc_reception_shift_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `scheduled_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `scheduled_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `scheduled_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `scheduled_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `scheduled_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 55 | `scheduled_time_period` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 56 | `scheduled_appointed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `day_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `enc_schedule_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `first_visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `first_visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `first_visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `shift_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `shift_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `shift_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `deferred_payment_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `drug_observation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `visited_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `visited_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 69 | `visited_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `clinic_area_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 72 | `clinic_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `first_visited_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `first_visited_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `first_visited_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `first_visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `first_finish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `last_finish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 80 | `omrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 81 | `gcp_project_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `gcp_project_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 83 | `bld_donation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `encounter_ext_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `secrecy_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `secrecy_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 89 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 91 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 92 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 93 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 94 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 95 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 96 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 97 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 98 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；99 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
