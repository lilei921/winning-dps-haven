# dict_hospital

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_hospital` |
| 对象类型 | TABLE |
| 表注释 | 字典-医院 |
| 字段数 | 52 |
| 主键 | `hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_hospital_serial_no_seq'::regclass) | — |
| 2 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `hospital_abbr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `org_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `superior_org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `superior_org_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `province_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `city_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `district_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `district_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `org_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `org_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `org_subclass_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `org_subclass_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hospital_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `hospital_level_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `hospital_grad_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `hospital_grad_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `institutional_nature_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `institutional_nature_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hospital_district_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `public_hospital_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `county_medical_community_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `grassroots_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `medical_consortium_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `medical_consortium_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `county_medical_community_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `county_medical_community_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 46 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `main_campus_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `branch_campus_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `active_campus_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；52 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
