# inp_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_record` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊基本档案 |
| 字段数 | 96 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `family_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `given_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `mid_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `contact_family_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `contact_given_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `contact_mid_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `age_segment_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `age_segment_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `nationality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `nationality_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `nationality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `nation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `nation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `nation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `religion_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `religion_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `religion_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `marital_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `telephone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `postal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 64 | `special_care_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `special_care_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `special_care_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `poverty_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `poverty_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `poverty_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `employee_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `patient_secret_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `patient_secret_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 74 | `patient_secret_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `fam_plan_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `fam_plan_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `fam_plan_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 78 | `fam_plan_op_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `fam_plan_op_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `fam_plan_op_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 81 | `bld_donation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `nurs_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `nurs_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 84 | `nurs_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 86 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 88 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 89 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 90 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 91 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 92 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 93 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 94 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；96 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
