# supply_dict_asset

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_dict_asset` |
| 对象类型 | TABLE |
| 表注释 | 字典物资规格 |
| 字段数 | 78 |
| 主键 | `asset_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `asset_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `asset_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `asset_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `asset_type_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `spec_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `brand_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `brand_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `primary_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `minimum_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `unit_coeff` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 11 | `pack_note` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `supplier_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `consume_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `consume_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `apportion_count` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `apportion_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `apportion_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `apportion_period` | integer | — | — | — | 否 | 否 | — | — |
| 20 | `ref_price` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 21 | `high_value_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `national_monitor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `barcode_manage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `barcode_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `hosp_barcode_manage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `barcode_type_code` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `barcode_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `barcode_prefix_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 29 | `barcode_seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `batch_no_m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `exp_date_m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `disinfect_m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `bill_m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `enable_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `enable_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `enable_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `req_multiple_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 42 | `control_cost_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `nation_standard_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `ref_sale_price` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 46 | `generate_card_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `accrued_depreciation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `service_life_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 49 | `net_salvage_rate` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 50 | `rating_workload_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 51 | `measure_instr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `depreciation_rule_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `depreciation_rule_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `fund_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `new_product_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `unique_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `seq_no_manage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `accept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `return_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 67 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 68 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `ref_retail_price` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 76 | `out_price` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 77 | `agree_price` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 78 | `price_ctrl_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；78 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
