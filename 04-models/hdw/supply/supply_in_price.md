# supply_in_price

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_in_price` |
| 对象类型 | TABLE |
| 表注释 | 入库单明细单价辅助表 |
| 字段数 | 31 |
| 主键 | `supply_in_price_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supply_in_price_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supply_in_dtl_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `asset_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `asset_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `asset_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `unit_price` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 8 | `refer_unit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 9 | `retail_unit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 10 | `retail_amt` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 11 | `discount_ratio` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 12 | `discount_unit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 13 | `discount_amt` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 14 | `price_before_tax` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 15 | `amt_before_tax` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 16 | `tax_rate` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 17 | `tax_amt` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 18 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 25 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 28 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；31 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
