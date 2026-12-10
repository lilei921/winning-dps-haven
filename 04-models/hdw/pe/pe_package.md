# pe_package

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_package` |
| 对象类型 | TABLE |
| 表注释 | 体检套餐 |
| 字段数 | 37 |
| 主键 | `pe_package_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_package_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pe_package_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pe_package_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `pe_package_prompt` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 5 | `pe_package_desc` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 6 | `age_min` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `age_max` | smallint | — | — | — | 否 | 否 | — | — |
| 8 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `activated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `deactivated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 14 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 15 | `discount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 16 | `cost_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 17 | `min_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 18 | `min_discount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 19 | `discount_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `edit_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `add_item_min_discount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `add_item_default_discount` | numeric(12,5) | — | 12 | 5 | 否 | 否 | — | — |
| 23 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `gender_limit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
