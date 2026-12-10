# person_contact

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_contact` |
| 对象类型 | TABLE |
| 表注释 | 患者联系方式 |
| 字段数 | 45 |
| 主键 | `personal_telecom_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `personal_telecom_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pat_scope_id` | smallint | — | — | — | 否 | 否 | 127 | — |
| 4 | `contact_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `contact_relationship_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `contact_relationship_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `contact_relationship_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `postal_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `postal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `postal_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `addr_detail` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 29 | `contact_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `contact_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `contact_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `default_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
