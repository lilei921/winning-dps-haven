# dict_customer_type

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_customer_type` |
| 对象类型 | TABLE |
| 表注释 | 字典-客户类型信息 |
| 字段数 | 36 |
| 主键 | `customer_type_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `customer_type_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `customer_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `customer_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `customer_type_lv_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `customer_type_lv_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `customer_type_lv_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `customer_type_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `customer_type_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `customer_type_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `member_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `member_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `member_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `commercial_insurance_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `customer_kinsman_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `relevance_firm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `allow_sign_identity_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `font_color` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `back_ground_color` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `icon_base64` | text | — | — | — | 否 | 否 | — | — |
| 21 | `display_seq` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `display_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `display_mode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
