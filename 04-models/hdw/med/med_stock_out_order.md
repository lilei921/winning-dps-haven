# med_stock_out_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_stock_out_order` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-出库单 |
| 字段数 | 55 |
| 主键 | `med_stock_out_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_stock_out_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_stock_out_order_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 3 | `med_stock_out_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_stock_out_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `med_stock_out_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `med_stock_out_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `reqn_stock_order_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `med_ext_ref_stock_out_order_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `med_stock_out_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `med_stock_out_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `med_stock_out_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `med_stock_out_exec_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `med_stock_out_exec_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `med_stock_out_exec_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `send_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `send_storage_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `send_storage_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `send_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `send_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `send_storage_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `send_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `send_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `send_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `reiceive_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `reiceive_storage_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `reiceive_storage_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `reiceive_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `reiceive_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `reiceive_storage_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `reiceive_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `reiceive_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `reiceive_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `standing_book_kept_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `standing_book_keeper_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `standing_book_keeper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `standing_book_keeper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `total_purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `total_wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 39 | `total_retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 40 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 42 | `printed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 49 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 52 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；55 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
