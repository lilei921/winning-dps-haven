# inp_settlement_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_settlement_detail` |
| 对象类型 | TABLE |
| 表注释 | 住院结算单明细 |
| 字段数 | 132 |
| 主键 | `inpatient_settlement_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpatient_settlement_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inpatient_bill_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inpatient_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `bill_creation_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `billed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `billed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `billed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `billing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `billing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `billing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `billing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `billing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `billing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `settled_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `settled_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `settled_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `settled_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `calculate_direction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `calculate_direction_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `calculate_direction_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `strategy_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `strategy_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `strategy_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `strategy_class_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `billing_strategy_setting_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `charging_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `charging_item_category_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `cli_order_item_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 48 | `billing_strategy_factor` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 49 | `billing_resource_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `billing_resource_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `billing_resource_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `billing_resource_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `billing_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `billing_resource_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `billing_resource_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `billing_resource_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `billing_resource_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `billing_resource_spec_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 59 | `standard_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 61 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 62 | `retail_price_numerator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 63 | `retail_price_denominator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 64 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 65 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 66 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 67 | `rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 68 | `fee_verified_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `fee_verified_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `fee_verified_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `fee_verified_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `refundable_retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 73 | `refund_inp_bill_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `charging_item_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `charging_item_group_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 79 | `commodity_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `commodity_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `commodity_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 85 | `retail_price_unit_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 86 | `insurance_limit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 87 | `insurance_limit_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 88 | `insur_reim_ratio` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 89 | `insur_reim_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `insur_reim_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `insur_reim_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `self_paying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `medicine_take_out_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `local_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `local_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 96 | `national_catalog_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `national_catalog_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 98 | `belonged_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `belonged_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 100 | `belonged_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `belonged_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `belonged_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 103 | `belonged_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `prescribing_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `exec_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `belonged_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `inp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `inp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `inp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `inp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `inp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `inp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `responsible_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 116 | `responsible_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `responsible_doctor_med_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `responsible_doctor_med_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 119 | `prescribed_med_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `prescribed_med_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 121 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 122 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 123 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 124 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 125 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 126 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 128 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 129 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 130 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 131 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 132 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；132 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
