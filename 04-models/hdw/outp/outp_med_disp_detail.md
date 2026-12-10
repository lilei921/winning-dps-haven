# outp_med_disp_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_med_disp_detail` |
| 对象类型 | TABLE |
| 表注释 | 门诊发退药明细 |
| 字段数 | 84 |
| 主键 | `outp_med_disp_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_med_disp_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `disp_return_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `disp_return_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `drug_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `drug_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `drug_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `drug_storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `med_dispensed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `med_dispensed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `med_dispensed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `med_returned_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `med_returned_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `med_returned_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `med_returned_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `med_disp_req_recipe_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `outp_med_disp_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `outp_med_disp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `med_disp_req_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `rx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `clin_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `medicine_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `medicine_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `medicine_spec` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `outp_med_disp_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `outp_med_disp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `outp_med_disp_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `outp_med_ret_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `outp_med_ret_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `outp_med_ret_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `outp_med_disp_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 44 | `outp_med_disp_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 45 | `outp_med_disp_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `outp_med_disp_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `outp_med_disp_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `outp_med_disp_unit_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 49 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `wholesale_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 53 | `purchase_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 54 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 55 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `retail_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `retail_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `retail_pack_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 59 | `herb_disp_total_qty` | integer | — | — | — | 否 | 否 | — | — |
| 60 | `herb_disp_decoction_qty` | integer | — | — | — | 否 | 否 | — | — |
| 61 | `outp_med_refundable_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 62 | `outp_med_refundable_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `outp_med_refundable_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `outp_med_refundable_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `outp_med_refundable_unit_conv` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 66 | `outp_med_refundable_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 67 | `herb_disp_refundable_qty` | integer | — | — | — | 否 | 否 | — | — |
| 68 | `med_disp_prepare_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `med_disp_prepare_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `med_disp_prepare_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `outp_med_disp_prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `external_processing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 74 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 75 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 76 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 78 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 80 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 81 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 82 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 83 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；84 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
