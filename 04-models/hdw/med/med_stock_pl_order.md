# med_stock_pl_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_stock_pl_order` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-损溢单 |
| 字段数 | 45 |
| 主键 | `med_stock_pl_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_stock_pl_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_stock_pl_order_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 3 | `med_stock_pl_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_stock_pl_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `med_stock_pl_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `med_stock_pl_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `reqn_stock_order_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `med_stock_pl_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `med_stock_pl_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `med_stock_pl_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `med_stock_pl_exec_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `med_stock_pl_exec_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `med_stock_pl_exec_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `reqn_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `reqn_storage_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `reqn_storage_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `reqn_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `reqn_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `reqn_storage_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `reqn_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `reqn_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `reqn_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `standing_book_kept_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `standing_book_keeper_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `standing_book_keeper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `standing_book_keeper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `total_purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 28 | `total_wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `total_retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 32 | `printed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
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
