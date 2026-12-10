# person_address

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_address` |
| 对象类型 | TABLE |
| 表注释 | 患者地址信息 |
| 字段数 | 40 |
| 主键 | `personal_address_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `personal_address_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pat_scope_id` | smallint | — | — | — | 否 | 否 | 127 | — |
| 4 | `address_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `address_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `address_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `postal_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `postal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `postal_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `default_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 37 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；40 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
