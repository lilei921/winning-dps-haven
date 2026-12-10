# med_pur_stock_in_bill_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_pur_stock_in_bill_dtl` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-采购入库账单明细 |
| 字段数 | 87 |
| 主键 | `med_purchase_stock_bill_det_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_purchase_stock_bill_det_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_purchase_stock_in_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `med_purch_bill_det_ext_ref_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_stock_ext_ref_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `med_purch_delivery_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `med_purch_receipt_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `medicine_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `medicine_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `medicine_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `commodity_name_chinese` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `pack_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `med_purch_stock_in_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `med_purch_stock_in_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `med_purch_stock_in_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `med_purch_stock_in_unit_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 21 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `retail_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `retail_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `retail_pack_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 25 | `med_purch_unit_platform_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 26 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 28 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `subpkg_theory_in_basic_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `med_purch_stock_in_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `purchase_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 32 | `price_addition` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 34 | `wholesale_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 35 | `med_purch_platform_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 36 | `med_discount_rate` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 37 | `purchase_discounted_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `purchase_nature_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `purchase_nature_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `purchase_nature_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `price_risk_color_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `price_risk_color_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `price_risk_color_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `manufacturer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `approval_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `medicine_mfr_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `place_of_production_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `place_of_production_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `place_of_production_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `herb_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `herb_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `herb_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `med_herb_national_std_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 54 | `med_herb_tracing_code_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `medicine_mfr_date` | date | — | — | — | 否 | 否 | — | — |
| 56 | `medicine_expiry_date` | date | — | — | — | 否 | 否 | — | — |
| 57 | `medicine_blind_state_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `negotiation_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `nation_centralized_purch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `centralize_purchase_batch` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `default_supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `last_supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `med_invoice_accept_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `med_inv_accept_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `med_inv_accept_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `med_invoice_input_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `med_inv_input_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `med_inv_input_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `smpaa_invoice_reviewed_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `smpaa_inv_reviewed_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `smpaa_inv_reviewed_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 72 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `seq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 74 | `memo` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 75 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 77 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 79 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 80 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 82 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 83 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 84 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；87 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
