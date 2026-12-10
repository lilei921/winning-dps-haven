# outp_emr_trtip

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_emr_trtip` |
| 对象类型 | TABLE |
| 表注释 | 门急诊诊疗信息页 |
| 字段数 | 89 |
| 主键 | `outp_emr_trtip_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_emr_trtip_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_emr_trtip_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `trtip_title` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `trtip_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `trtip_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `emergency_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `social_credit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `mahp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 22 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `marital_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `nationality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `nationality_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `nationality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `nation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `nation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `nation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `address_telephone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `drug_allergy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `drug_allergen` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `non_medicine_allergy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `non_medicine_allergen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `enc_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `visited_doctor_expertise_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `visited_doctor_expertise_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `visited_doctor_expertise_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `encounter_expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `encounter_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `specific_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `triage_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `triage_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `patient_direction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `patient_direction_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `inpat_amd_issued_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `chief_complaint` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 70 | `format_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 71 | `format_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 72 | `content_desc` | text | — | — | — | 否 | 否 | — | — |
| 73 | `pdf_release_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 74 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `hospital_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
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
| 89 | `encounter_signed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；89 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
