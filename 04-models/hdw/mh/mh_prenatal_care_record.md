# mh_prenatal_care_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_prenatal_care_record` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇产检主记录 |
| 字段数 | 86 |
| 主键 | `prenatal_care_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `prenatal_care_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `prenatal_care_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `first_enc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `first_enc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `doc_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `doc_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `mh_exam_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `date_of_birth` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `rp_expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `pregnancy_wks` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `native_prov_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `occupation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `occupation_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `residence_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `residence_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `hh_reg_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `hh_reg_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `arrival_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `arrival_prenatal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `education_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `education_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `telephone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `addr_town_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `addr_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `home_addr_town_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `home_addr_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `recup_addr_town_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `recup_addr_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `rdsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `husb_full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `husb_age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `husb_idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `husb_idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `husb_idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `husb_idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `husb_occupation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `husb_occupation_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `husb_health_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `husb_health_status_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `husb_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `husb_abo_bld_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `husb_abo_bld_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `husb_rh_bld_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `husb_rh_bld_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `husb_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `prenatal_class_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `marriage_age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `menarche_age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `lmp_date` | date | — | — | — | 否 | 否 | — | — |
| 58 | `revised_due_date` | date | — | — | — | 否 | 否 | — | — |
| 59 | `revised_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 60 | `d_of_m_from` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 61 | `d_of_m_to` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 62 | `cycle_days_from` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 63 | `cycle_days_to` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 64 | `quickening_days` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 65 | `ob_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `ob_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `ob_encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `ob_encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `symptoms_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `symptoms_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 71 | `chief_complaint` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 72 | `bas_sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 73 | `bas_dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 74 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 76 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 77 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 78 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 80 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 82 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 83 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 84 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；86 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
