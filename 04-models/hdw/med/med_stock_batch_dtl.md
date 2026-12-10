# med_stock_batch_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_stock_batch_dtl` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-库存批次明细 |
| 字段数 | 30 |
| 主键 | `med_stock_batch_detail_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_stock_batch_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medicine_stock_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medicine_batch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 7 | `medicine_stock_batch_local_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 8 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 9 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 10 | `medicine_stock_batch_in_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 11 | `med_batch_local_frozen_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 12 | `medicine_stock_batch_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 13 | `medicine_batch_frozen_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 14 | `medicine_stock_create_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `sale_banned_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `description` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 18 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
