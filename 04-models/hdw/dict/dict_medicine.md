# dict_medicine

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_medicine` |
| 对象类型 | TABLE |
| 表注释 | 字典-药品商品 |
| 字段数 | 119 |
| 主键 | `medicine_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_medicine_serial_no_seq'::regclass) | — |
| 2 | `medicine_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `commodity_name_english` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `alias` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `valid_period_in_month` | integer | — | — | — | 否 | 否 | — | — |
| 10 | `med_adn_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `med_adn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `med_adn_chinese_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `med_adn_english_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `med_chemical_formula` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `cs_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cs_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `cs_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `med_pharm_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `med_pharm_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `med_pharm_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `med_dosage_form_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `med_dosage_form_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `med_dosage_form_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `med_dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `med_dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `med_dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `medicine_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `retail_pack_conv_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 35 | `retail_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `retail_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `retail_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `manufact_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `manufact_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `manufact_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `medicine_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `medicine_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `medicine_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `high_risk_medicine_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `high_risk_medicine_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `high_risk_medicine_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `drug_mfr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `drug_mfr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `drug_mfr_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `drug_supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `drug_supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `drug_supplier_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `manufacturer_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `manufacturer_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `brand_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `brand_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `approval_license_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `approval_license_expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `medicine_bar_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `herb_attr_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `herb_attr_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `herb_attr_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `psychotropics_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `psychotropics_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `psychotropics_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `antibactrl_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `antibactrl_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `antibactrl_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `solvent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `compound_presc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `slow_release_prep_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `biologic_agent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `injection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `lactation_prudent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `ddd_value` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 76 | `ddd_dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 77 | `ddd_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `ddd_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `ddd_unit_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 80 | `otc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `otc_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `otc_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `otc_class_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 84 | `light_avoid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `ast_reqired_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `ast_free_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `ast_valid_period` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 88 | `ast_valid_period_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `ast_valid_period_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `ast_valid_period_unit_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 91 | `cinid_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 92 | `medicine_menu_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 93 | `pkg_desc_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 94 | `storage_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 95 | `custom_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `medicine_presc_auth_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `medicine_presc_auth_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `medicine_presc_auth_type_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 99 | `antitumor_hosp_mgt_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `antitumor_hosp_mgt_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `antitumor_hosp_mgt_level_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 102 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 104 | `national_med_insur_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 105 | `has_occurred_business_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 106 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 109 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 110 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 111 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 112 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 113 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 115 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 116 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 117 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 118 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 119 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；119 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
