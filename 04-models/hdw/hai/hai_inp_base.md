# hai_inp_base

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_base` |
| 对象类型 | TABLE |
| 表注释 | 住院患者基本信息表 |
| 字段数 | 59 |
| 主键 | `inp_base_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_base_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `biz_role_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `biz_role_sex_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `biz_role_sex_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `biz_role_nation_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `biz_role_nation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `biz_role_mar_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `biz_role_mar_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `nation_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `nation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `biz_role_province_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `biz_role_province_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `biz_role_city_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `biz_role_city_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `biz_role_area_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `biz_role_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `biz_role_road_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `biz_role_road_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `biz_role_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `biz_role_birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `biz_role_id_card_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `biz_role_id_card_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `biz_role_id_card` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `card_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `card_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `card_num` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `biz_role_education_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `biz_role_education_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `biz_role_occupation_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `biz_role_occupation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `biz_role_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `biz_role_work_place` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `cost_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `cost_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `contact_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `contact_relation_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `contact_relation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `contact_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `contact_birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `contact_age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `contact_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 43 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `has_used_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 45 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 46 | `third_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `current_record_at` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 56 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；59 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
