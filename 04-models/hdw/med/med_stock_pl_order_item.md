# med_stock_pl_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_stock_pl_order_item` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-损溢单明细 |
| 字段数 | 42 |
| 主键 | `med_stock_pl_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_stock_pl_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_stock_pl_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 4 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `approval_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `medicine_mfr_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `manufacturer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `manufacturer_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `manufacturer_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `medicine_mfr_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `medicine_expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `med_stock_pl_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 16 | `stock_pl_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `stock_pl_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `stock_pl_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `stock_pl_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 20 | `purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 21 | `wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `retail_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `retail_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `retail_pack_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
