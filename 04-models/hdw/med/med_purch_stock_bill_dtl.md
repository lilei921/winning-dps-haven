# med_purch_stock_bill_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_purch_stock_bill_dtl` |
| 对象类型 | TABLE |
| 表注释 | 药品采购入库账单明细 |
| 字段数 | 44 |
| 主键 | `med_purchase_stock_bill_det_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_purchase_stock_bill_det_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_purchase_stock_in_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 4 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `approval_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `medicine_mfr_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `manufacturer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `manufacturer_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `manufacturer_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `medicine_mfr_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `medicine_expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `med_purch_stock_in_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 16 | `med_purch_stock_in_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `med_purch_stock_in_unit_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `med_purch_stock_in_unit_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 19 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `basic_pack_unit_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `retail_pack_unit_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `retail_pack_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 24 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 25 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 26 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `price_addition` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `invoice_arrived_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 41 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；44 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
