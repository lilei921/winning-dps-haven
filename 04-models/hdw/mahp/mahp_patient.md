# mahp_patient

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_patient` |
| 对象类型 | TABLE |
| 表注释 | 首页患者个人信息 |
| 字段数 | 102 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `armymen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `armymen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 14 | `nationality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `nationality_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `nationality_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `birth_place_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `birth_place_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `birth_place_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `native_place_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `native_place_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `native_place_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `ethnic_group_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `ethnic_group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `ethnic_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `abo_blood_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `abo_blood_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `abo_blood_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `rh_blood_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `rh_blood_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `rh_blood_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `occupation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `occupation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `occupation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `marital_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `marital_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `reg_addr_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `reg_addr_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `reg_addr_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `reg_addr_detail` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `reg_addr_postal_code` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 43 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `idcard_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `idcard_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `idcard_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `idcard_unknown_reason_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `idcard_unknown_reason_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `idcard_unknown_reason_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `idcard_unknown_reason_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `father_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `father_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `mother_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `mother_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `birth_place_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `birth_place_province_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `birth_place_province_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `birth_place_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `birth_place_city_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 60 | `birth_place_city_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `birth_place_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `birth_place_county_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `birth_place_county_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `birth_place_street_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `birth_place_street_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `birth_place_street_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `native_place_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `native_place_province_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 69 | `native_place_province_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `native_place_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `native_place_city_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 72 | `native_place_city_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `native_place_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `native_place_county_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `native_place_county_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `native_place_street_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `native_place_street_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 78 | `native_place_street_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `reg_addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `reg_addr_province_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 81 | `reg_addr_province_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `reg_addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `reg_addr_city_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 84 | `reg_addr_city_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `reg_addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `reg_addr_county_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 87 | `reg_addr_county_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `reg_addr_street_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `reg_addr_street_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `reg_addr_street_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 92 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 93 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 94 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 96 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 98 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 99 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 100 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 101 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；102 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
