# child_archive

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `child_archive` |
| 对象类型 | TABLE |
| 表注释 | 儿童档案 |
| 字段数 | 62 |
| 主键 | `child_document_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `child_document_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `child_care_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `mother_care_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `child_med_card_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `out_hosp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `identity_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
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
| 31 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `contact_addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `contact_addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `contact_addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `contact_addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `contact_addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `contact_addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `contact_addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `contact_addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `contact_addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `contact_addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `contact_addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `contact_addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `contact_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 45 | `residence_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `residence_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `residence_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `residence_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `residence_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `residence_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；62 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
