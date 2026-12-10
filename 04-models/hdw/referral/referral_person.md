# referral_person

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `referral_person` |
| 对象类型 | TABLE |
| 表注释 | 转诊对应患者信息 |
| 字段数 | 87 |
| 主键 | `referral_person_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `referral_person_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `referral_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `referral_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `person_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `req_hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `req_hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `payment_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `payment_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `med_record_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `patient_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `patient_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `marital_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 26 | `phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `email_address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `insur_per_acct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `insur_per_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `nationality_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `nationality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `stat_nationality_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `stat_nationality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `nation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `nation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `stat_nation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `stat_nation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `resident_population_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `hukou_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 43 | `hukou_addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `hukou_addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `hukou_addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hukou_addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `hukou_addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hukou_addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `hukou_addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `hukou_addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `hukou_addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `birth_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 53 | `birth_addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `birth_addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `birth_addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `birth_addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `birth_addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `birth_addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `birth_addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `birth_addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `birth_addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `resident_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 63 | `resident_addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `resident_addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `resident_addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `resident_addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `resident_addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `resident_addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `resident_addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `resident_addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `resident_addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 72 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `contact_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 74 | `contact_telephone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 76 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 77 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 78 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 79 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 81 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 83 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 84 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；87 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
