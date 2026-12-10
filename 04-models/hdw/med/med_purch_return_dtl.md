# med_purch_return_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_purch_return_dtl` |
| 对象类型 | TABLE |
| 表注释 | 药品采购退药明细 |
| 字段数 | 47 |
| 主键 | `med_purch_return_req_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_purch_return_req_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medicine_stock_batch_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `med_purchase_stock_bill_det_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_purch_return_reqn_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `purch_return_detail_quality_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `approval_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `medicine_mfr_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `manufacturer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `manufacturer_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `manufacturer_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `medicine_mfr_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `medicine_expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `med_purch_return_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 18 | `purch_return_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 19 | `med_purch_return_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 20 | `med_purch_return_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `med_purch_return_unit_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `med_purch_return_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `basic_pack_unit_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `retail_pack_unit_desc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `retail_pack_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 28 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 32 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 33 | `wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 34 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 35 | `invoice_arrived_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
