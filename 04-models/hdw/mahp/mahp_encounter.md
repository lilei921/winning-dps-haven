# mahp_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_encounter` |
| 对象类型 | TABLE |
| 表注释 | 首页患者就诊信息 |
| 字段数 | 88 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 6 | `card_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `card_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `card_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `health_card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `medical_insurance_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `age_years` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 14 | `age_months` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 15 | `age_months_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `age_days` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 17 | `neonatus_birth_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 18 | `neonatus1_birth_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 19 | `neonatus2_birth_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 20 | `neonatus3_birth_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 21 | `neonatus4_birth_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 22 | `neonatus5_birth_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 23 | `neonatus_admission_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 24 | `admission_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `admission_source_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `admission_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `drug_allergy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `drug_allergy_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `drug_allergy_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `drug_allergen` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `home_address_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `home_address_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `home_address_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `home_address_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `home_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `home_postal_code` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 37 | `work_address_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `work_address_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `work_address_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `work_address_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `company_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `company_postal_code` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 44 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `contact_relationship_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `contact_relationship_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `contact_relationship_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `contact_address_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `contact_address_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `contact_address_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `contact_address_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `contact_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `case_classification_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `case_classification_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `case_classification_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `diagnosed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `days_after_last_discharge` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `deceased_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `death_cause_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `death_cause_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `death_cause_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `death_cause_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `partial_diseases_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `partial_diseases_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `partial_diseases_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `cancer_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `cancer_patient_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 68 | `cancer_patient_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `training_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `referred_dept_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 71 | `tcm_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `tcm_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `tcm_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `outp_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `outp_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `outp_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 78 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 79 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 80 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 82 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 84 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 85 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 87 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；88 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
