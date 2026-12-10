# med_purch_stock_bill

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_purch_stock_bill` |
| 对象类型 | TABLE |
| 表注释 | 药品采购入库账单 |
| 字段数 | 36 |
| 主键 | `med_purchase_stock_in_bill_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_purchase_stock_in_bill_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_purchase_stock_in_bill_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 3 | `med_purchase_stock_in_bill_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `med_purch_stock_rcv_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `med_purch_stock_rcv_type_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `drug_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `drug_storage_type_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `drug_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `med_purch_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `med_purch_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `med_purch_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 13 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 14 | `wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 15 | `med_purch_stock_in_bill_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `standing_book_keeper_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `standing_book_keeper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `standing_book_keeper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `standing_book_kept_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `standing_book_kept_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 23 | `printed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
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
