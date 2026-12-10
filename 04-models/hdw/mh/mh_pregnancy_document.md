# mh_pregnancy_document

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_pregnancy_document` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇怀孕建档信息 |
| 字段数 | 118 |
| 主键 | `pregnancy_document_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `telephone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `preg_residence_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `preg_residence_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `preg_residence_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `postal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `document_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `document_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `document_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `creating_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `creating_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `creating_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `document_org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `document_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `our_hospital_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `initial_gestation_week` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `initial_gestation_day` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `create_doc_reason` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 40 | `appointing_date` | date | — | — | — | 否 | 否 | — | — |
| 41 | `document_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `document_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `document_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `document_pdf_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 45 | `pregnancy_confirmation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `pregnancy_confirmation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `pregnancy_confirmation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `gravidity` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `parity` | smallint | — | — | — | 否 | 否 | — | — |
| 50 | `last_menses_date` | date | — | — | — | 否 | 否 | — | — |
| 51 | `infertile_over_two_year_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `bad_birth_history_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `conception_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `conception_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `conception_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `diagnosed_date` | date | — | — | — | 否 | 否 | — | — |
| 57 | `diagnosed_gestation_week` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `diagnosed_gestation_day` | smallint | — | — | — | 否 | 否 | — | — |
| 59 | `estimated_delivery_date` | date | — | — | — | 否 | 否 | — | — |
| 60 | `platform_lmp_date` | date | — | — | — | 否 | 否 | — | — |
| 61 | `verified_last_menstr_date` | date | — | — | — | 否 | 否 | — | — |
| 62 | `verified_pregnancy_due_date` | date | — | — | — | 否 | 否 | — | — |
| 63 | `due_date_modify_reason` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 64 | `follow_up_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `follow_up_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `follow_up_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `follow_up_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `follow_up_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `follow_up_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `next_follow_up_date` | date | — | — | — | 否 | 否 | — | — |
| 71 | `planned_delivery_hosp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `planned_delivery_hosp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `pre_pregnancy_exam_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `pre_pregnancy_exam_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `pre_pregnancy_exam_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 76 | `mat_high_risk_level` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `mat_high_risk_rank` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `free_pre_pregnancy_exam_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `health_handbook_use_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `health_handbook_download_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `assisted_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `demand_room_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `demand_room_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `demand_room_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 85 | `deliver_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `deliver_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `deliver_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 88 | `delivery_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `create_doc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `create_doc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `create_doc_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `create_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `create_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `create_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 95 | `create_doc_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 96 | `group_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 97 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 100 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 101 | `hbv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 102 | `sstrslt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 103 | `syphilis` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 104 | `hiv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 105 | `hiv` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 106 | `rec_status` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 107 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 108 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 109 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 110 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 111 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 112 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 114 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 115 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 116 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 117 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；118 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
