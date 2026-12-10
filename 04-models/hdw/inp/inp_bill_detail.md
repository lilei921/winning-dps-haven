# inp_bill_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_bill_detail` |
| 对象类型 | TABLE |
| 表注释 | 住院账单明细 |
| 字段数 | 158 |
| 主键 | `inpatient_bill_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpatient_bill_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inp_bill_detail_request_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inpatient_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bill_creation_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `produce_fee_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `fee_encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `fee_encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `fee_encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `fee_inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `billed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `billed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `billed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `billing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `billing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `billing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `billing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `billing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `billing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `settled_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `settled_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `settled_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `settled_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `calculate_direction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `calculate_direction_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `calculate_direction_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `strategy_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `strategy_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `strategy_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `strategy_class_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `billing_strategy_setting_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `charging_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `charging_item_category_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `cli_order_item_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 55 | `billing_strategy_factor` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 56 | `billing_resource_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `billing_resource_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `billing_resource_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `billing_resource_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `billing_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `billing_resource_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `billing_resource_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `billing_resource_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `billing_resource_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `billing_resource_spec_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 66 | `standard_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 68 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 69 | `retail_price_numerator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 70 | `retail_price_denominator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 71 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 72 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 73 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 74 | `rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 75 | `fee_verified_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `fee_verified_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `fee_verified_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `fee_verified_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `refundable_retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 80 | `refund_inp_bill_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 84 | `linkage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `substance_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `substance_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `substance_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 88 | `substance_name_english` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 89 | `substance_stock_master_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 90 | `substance_stock_second_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 91 | `substance_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `charging_item_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `charging_item_group_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 94 | `commodity_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `commodity_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `commodity_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 97 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 100 | `retail_price_unit_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 101 | `insurance_limit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 102 | `insurance_limit_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 103 | `insur_reim_ratio` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 104 | `insur_reim_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `insur_reim_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `insur_reim_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 107 | `self_paying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 108 | `billing_ratio` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 109 | `timed_billing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 110 | `local_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `local_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 112 | `national_catalog_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `national_catalog_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 114 | `medical_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `medical_team_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 116 | `medical_team_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `belonged_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `belonged_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 119 | `belonged_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `belonged_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 121 | `belonged_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 122 | `belonged_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 123 | `exec_plan_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 124 | `planned_exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 125 | `billing_apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 126 | `prescribing_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `exec_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 128 | `billing_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 129 | `belonged_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `inp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 131 | `inp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 132 | `inp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `inp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 134 | `inp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 135 | `inp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 136 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 137 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 138 | `responsible_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 139 | `responsible_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 140 | `responsible_doctor_acc_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `responsible_doctor_acc_unit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 142 | `responsible_doctor_med_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 143 | `responsible_doctor_med_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 144 | `prescribed_med_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 145 | `prescribed_med_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 146 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 147 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 148 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 149 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 150 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 151 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 152 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 153 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 154 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 155 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 156 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 157 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 158 | `insur_fee_detail_sn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；158 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
