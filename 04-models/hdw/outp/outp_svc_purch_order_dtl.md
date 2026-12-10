# outp_svc_purch_order_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_svc_purch_order_dtl` |
| 对象类型 | TABLE |
| 表注释 | 门诊服务采购订单明细表 |
| 字段数 | 179 |
| 主键 | `service_purch_order_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `service_purch_order_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `service_purch_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `commodity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `commodity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `commodity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `commodity_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `commodity_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `commodity_name_chinese` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `commodity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `commodity_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `commodity_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `commodity_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `commodity_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `commodity_unit_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `commodity_spec` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `self_paying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `force_self_paying_season_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `force_self_paying_season_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `force_self_paying_season_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `force_self_paying_season_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `strategy_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `strategy_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `strategy_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `strategy_class_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `retail_price_unit_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 26 | `billing_strategy_setting_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `standard_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `retail_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `retail_price_numerator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 32 | `price_calc_ratio` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 33 | `prescribed_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `commodity_prescribed_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `retail_price_denominator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 36 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 37 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 39 | `retail_rounding_balance` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 40 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `pricing_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `pricing_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `pricing_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `pricing_class_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `pricing_class_setting_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `insurance_limit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 47 | `insurance_limit_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 48 | `insur_limit_rounding_balance` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 49 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `ms_biz_object_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `ms_biz_object_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `ms_biz_object_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `ms_biz_object_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `ms_biz_object_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `ms_biz_object_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 56 | `ms_biz_object_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `commodity_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `pricing_class_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `strategy_class_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `chronic_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `special_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `linkage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `price_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `price_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `price_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `price_class_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `price_definition_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `charging_item_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `charging_item_group_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 70 | `self_afford_ratio` | numeric(7,6) | — | 7 | 6 | 否 | 否 | — | — |
| 71 | `approval_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `approval_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `approval_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `approval_source_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `charging_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `charging_item_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 77 | `charge_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `medicine_pack_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `billing_ratio` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 81 | `dual_channel_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `self_provided_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `do_not_convert_insur_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `national_catalog_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `national_catalog_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 86 | `local_product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `local_product_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 88 | `insur_reim_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `insur_reim_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `insur_reim_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 91 | `insur_reim_level_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `insur_reim_ratio` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 93 | `ast_reqired_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `ast_result_check_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `drug_disp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `free_purch_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `free_purch_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `free_purch_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 99 | `free_purch_order_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 100 | `temporary_free_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `temporary_free_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `temporary_free_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 103 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 104 | `dosage_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `dosage_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `dosage_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 107 | `dosage_unit_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 108 | `dosage_unit_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 109 | `freq_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `freq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `freq_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 112 | `freq_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 113 | `dosage_form_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `dosage_form_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `dosage_form_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 116 | `supply_days_per_dispense` | smallint | — | — | — | 否 | 否 | — | — |
| 117 | `days_of_use` | smallint | — | — | — | 否 | 否 | — | — |
| 118 | `dosage_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 119 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 121 | `dosage_route_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 122 | `multi_dose_sharing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 123 | `min_pack_unit_conv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 124 | `min_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `min_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `min_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 127 | `ex_strategy_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 128 | `ex_strategy_class_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 129 | `ex_strategy_class_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `consumable_package_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 131 | `device_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 132 | `device_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `device_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 134 | `device_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 135 | `device_identifier` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 136 | `production_identifier` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 137 | `clinical_trial_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 138 | `clinical_trial_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 139 | `clinical_trial_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 140 | `clinical_trial_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 141 | `clinical_trial_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 142 | `before_sales_retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 143 | `before_sales_retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 144 | `insur_catalog_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 145 | `insur_catalog_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 146 | `insur_catalog_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 147 | `insur_catalog_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 148 | `linking_biz_object_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 149 | `linking_biz_object_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 150 | `linking_biz_object_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 151 | `linking_biz_object_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 152 | `resettle_price_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 153 | `outp_advice_free_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 154 | `internet_buy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 155 | `original_commodity_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 156 | `original_commodity_retail_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 157 | `original_commodity_retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 158 | `discount_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 159 | `discount_batch_serial_num` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 160 | `discount_process_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 161 | `discount_process_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 162 | `discount_process_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 163 | `rel_discount_order_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 164 | `self_pay_med_insur_apr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 165 | `purch_order_med_insur_aprvl_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 166 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 167 | `seq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 168 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 169 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 170 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 171 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 172 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 173 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 174 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 175 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 176 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 177 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 178 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 179 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；179 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
