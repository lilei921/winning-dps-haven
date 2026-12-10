# inp_med_disp_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_med_disp_detail` |
| 对象类型 | TABLE |
| 表注释 | 住院发退药明细 |
| 字段数 | 104 |
| 主键 | `inp_med_disp_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_med_disp_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inp_med_disp_req_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inp_med_disp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inp_med_disp_plan_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `disp_return_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `disp_return_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `drug_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `drug_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `drug_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `drug_storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `med_dispensed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `med_dispensed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `med_dispensed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `med_returned_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `med_returned_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `med_returned_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `med_returned_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `rx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `clin_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `medicine_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `medicine_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `medicine_spec` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 27 | `medicine_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `inp_med_disp_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `inp_med_disp_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `inp_med_disp_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `inp_med_ret_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `inp_med_ret_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `inp_med_ret_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `inp_med_disp_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 43 | `inp_med_disp_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 44 | `inp_med_disp_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `inp_med_disp_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `inp_med_disp_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `inp_med_disp_dose` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 48 | `inp_med_disp_dose_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `inp_med_disp_dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `inp_med_disp_dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `inp_med_disp_unit_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 52 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 56 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 57 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 58 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `retail_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `retail_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `retail_pack_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 62 | `herb_disp_total_qty` | integer | — | — | — | 否 | 否 | — | — |
| 63 | `herb_disp_decoction_qty` | integer | — | — | — | 否 | 否 | — | — |
| 64 | `requesting_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `requesting_org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `requesting_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `inp_med_refundable_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 68 | `inp_med_refundable_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `inp_med_refundable_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `inp_med_refundable_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `inp_med_refundable_unit_conv` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 72 | `inp_med_refundable_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 73 | `herb_disp_refundable_qty` | integer | — | — | — | 否 | 否 | — | — |
| 74 | `inp_med_disp_prepare_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `inp_med_disp_prepare_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `inp_med_disp_prepare_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `med_disp_prepare_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `med_disp_prepare_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `med_disp_prepare_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 80 | `inp_med_disp_prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `inp_med_disp_billed_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `inp_med_disp_receipted_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `inp_med_disp_receipted_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `inp_med_disp_receipted_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `storage_location_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `storage_location_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `storage_location_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 88 | `drug_storage_cabinet_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `inp_med_disp_ext_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `inp_med_disp_req_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `inp_med_disp_req_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `inp_med_disp_req_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 93 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 94 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 95 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 96 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 97 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 98 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 100 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 101 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 102 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 103 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；104 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
