# outp_settlement_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_settlement_detail` |
| 对象类型 | TABLE |
| 表注释 | 门诊结算单明细 |
| 字段数 | 103 |
| 主键 | `settlement_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `service_purch_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bill_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `service_purch_order_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `commodity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `commodity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `commodity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `commodity_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `commodity_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `commodity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `commodity_pack_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `commodity_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `commodity_pack_unit_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `commodity_spec` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `self_paying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `retail_price_numerator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 25 | `retail_price_denominator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 26 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `standard_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `discount_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 32 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 33 | `discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 34 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `charging_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `charging_item_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `refund_settlement_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `cost_center_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `cost_center_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `cost_center_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `prescribing_doc_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `prescribing_doc_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `commodity_prescribed_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 50 | `total_quantity` | integer | — | — | — | 否 | 否 | — | — |
| 51 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `retail_price_unit_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 66 | `insurance_limit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 67 | `insurance_limit_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 68 | `local_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `local_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 70 | `national_catalog_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `national_catalog_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 72 | `insur_reim_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `insur_reim_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `insur_reim_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `insur_reim_ratio` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 76 | `min_pack_unit_conv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `prescribing_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `exec_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `cost_center_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `outp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `outp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `outp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `outp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `outp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `outp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `exec_dept_win_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `exec_dept_win_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 90 | `exec_dept_loc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `exec_dept_loc_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 93 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 94 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 95 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 96 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 97 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 99 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 100 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 101 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 102 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；103 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
