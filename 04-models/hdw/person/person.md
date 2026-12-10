# person

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person` |
| 对象类型 | TABLE |
| 表注释 | 患者信息 |
| 字段数 | 106 |
| 主键 | `person_id`、`pat_scope_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `person_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pat_scope_id` | smallint | — | — | — | 是 | 是 | 127 | — |
| 4 | `family_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `given_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `mid_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `identity_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 16 | `busi_insur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `armymen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `armymen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 24 | `birth_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 25 | `native_prov_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `native_prov_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `native_prov_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `native_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `native_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `native_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `nationality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `nationality_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `nationality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `nation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `nation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `nation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `marital_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `marriage_date` | date | — | — | — | 否 | 否 | — | — |
| 41 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `education_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `education_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `education_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `degree_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `degree_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `degree_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `religion_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `religion_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `religion_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `residence_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `residence_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `residence_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `occupation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `occupation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `occupation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `professional_title_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `professional_title_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `professional_title_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `special_care_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `special_care_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `special_care_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 64 | `poverty_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `poverty_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `poverty_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `portrait_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 68 | `document_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `document_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `document_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `source_hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `real_name_auth_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `real_name_auth_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `real_name_auth_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `personnel_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `personnel_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `personnel_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 78 | `resident_population_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `residential_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `residential_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `residential_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `economic_factor_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `economic_factor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `economic_factor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 85 | `omrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 86 | `imrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 87 | `case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 88 | `empi_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `return_patient_identity_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `return_patient_identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `return_patient_identity_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 93 | `secrecy_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `secrecy_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 96 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 97 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 98 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 99 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 100 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 103 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 105 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；106 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
