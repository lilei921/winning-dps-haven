# outp_contact

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_contact` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊-联系人 |
| 字段数 | 54 |
| 主键 | `outpatient_contact_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outpatient_contact_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `medicine_picker_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `contact_relationship_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `contact_relationship_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `contact_relationship_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `contact_family_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `contact_given_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `contact_mid_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `contact_telephone_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `postal_code` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 49 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 51 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；54 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
