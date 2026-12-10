# med_stock_batch_trc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_stock_batch_trc` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-库存批次变化 |
| 字段数 | 40 |
| 主键 | `med_stock_batch_trace_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_stock_batch_trace_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_stock_batch_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medicine_stock_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `drug_storage_cabinet_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `storage_location_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `storage_location_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `storage_location_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `med_biz_order_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `med_stock_order_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `med_stock_order_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `med_stock_order_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `med_stock_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `med_stock_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `med_stock_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `med_stock_order_in_out_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `med_stock_order_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `med_order_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `med_balance_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `med_balance_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `med_balance_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `medicine_stock_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `medicine_stock_batch_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `med_stock_modified_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 24 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 25 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 26 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `trace_memo` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 28 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
