# dim_medicine_all_infor_bak

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medicine_all_infor_bak` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 201 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `med_ext_ref_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 6 | `medicine_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 7 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 8 | `medicine_primary_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 9 | `medicine_standard_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 10 | `medicine_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 11 | `medicine_name` | character varying | 256 | — | — | 否 | 否 | — | — |
| 12 | `comment_medicine_name` | character varying | 256 | — | — | 否 | 否 | — | — |
| 13 | `medicine_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 14 | `cgg` | character varying | 64 | — | — | 否 | 否 | — | — |
| 15 | `weight` | numeric | — | 16 | 4 | 否 | 否 | — | — |
| 16 | `weight_unit` | character varying | 16 | — | — | 否 | 否 | — | — |
| 17 | `vol` | character varying | 64 | — | — | 否 | 否 | — | — |
| 18 | `vol_unit` | character varying | 16 | — | — | 否 | 否 | — | — |
| 19 | `pack_spec` | character varying | 128 | — | — | 否 | 否 | — | — |
| 20 | `pack_spec_desc` | character varying | 128 | — | — | 否 | 否 | — | — |
| 21 | `serial_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 22 | `basic_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 23 | `retail_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 24 | `retail_pack_conv_factor` | numeric | — | 19 | 4 | 否 | 否 | — | — |
| 25 | `medicine_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 26 | `medicine_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 27 | `medicine_mgt_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 28 | `medicine_mgt_class_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 29 | `medicine_mgt_class_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 30 | `medicine_mgt_class_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 31 | `medicine_ledger_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 32 | `medicine_ledger_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 33 | `medicine_ledger_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 34 | `medicine_ledger_type_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 35 | `outp_medicine_ledger_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 36 | `outp_medicine_ledger_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 37 | `inp_medicine_ledger_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 38 | `inp_medicine_ledger_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 39 | `outp_item_type_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 40 | `outp_item_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 41 | `inp_item_type_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 42 | `inp_item_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 43 | `medicine_source_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 44 | `medicine_source_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 45 | `medicine_source_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 46 | `account_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 47 | `supplier_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 48 | `supplier_no` | character varying | 128 | — | — | 否 | 否 | — | — |
| 49 | `supplier_name` | character varying | 512 | — | — | 否 | 否 | — | — |
| 50 | `manufacturer_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 51 | `manufacturer_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 63 | `high_risk_medicine_level_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 64 | `manufact_type_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 65 | `wholesale_price` | numeric | — | 16 | 4 | 否 | 否 | — | — |
| 66 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | — |
| 67 | `custom_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 68 | `purchase_price` | numeric | — | 16 | 4 | 否 | 否 | — | — |
| 69 | `retail_price` | numeric | — | 16 | 4 | 否 | 否 | — | — |
| 70 | `price_calc_mode_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 71 | `retail_price2` | character varying | 64 | — | — | 否 | 否 | — | — |
| 72 | `price_addition` | numeric | — | 19 | 4 | 否 | 否 | — | — |
| 73 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 74 | `city_basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 75 | `prov_basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 76 | `commodity_discontinued_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 77 | `commodity_stop_pre_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 78 | `prov_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 79 | `city_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 80 | `dual_channel_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 81 | `ext_prescription_med_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 82 | `gcp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 83 | `gmp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 84 | `nedl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 85 | `nation_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 86 | `nedl_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 87 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 88 | `otc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 89 | `light_avoid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 90 | `ast_reqired_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 91 | `ast_free_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 92 | `desensitizat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 93 | `allow_self_provided_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 94 | `herbal_extract_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 95 | `selected_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 96 | `allow_ext_provision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 97 | `herb_falg` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 98 | `targeted_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 99 | `medicine_take_out_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 100 | `negotiation_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 101 | `ast_optional_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 102 | `confusable_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 103 | `medinsur_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 104 | `solvent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 105 | `adjuvant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 106 | `slow_release_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 107 | `lactation_prudent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 108 | `athlete_prohibited_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 109 | `biological_agents_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 110 | `compound_presc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 111 | `vaccine_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 112 | `vaccine_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 113 | `vaccine_type_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 114 | `vaccine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 115 | `chemotherapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 116 | `anticancer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 117 | `imported_medicines_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 118 | `carbapenem_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 119 | `proton_pump_inhibitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 120 | `restricted_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 121 | `special_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 122 | `special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 123 | `ant_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 124 | `hi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 125 | `g1g2_cephalosporins_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 126 | `ras_blocker_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 127 | `gcs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 128 | `anti_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 129 | `statin_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 130 | `act_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 131 | `hypo_drug_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 132 | `step_down_medic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 133 | `ah_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 134 | `laba_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 135 | `anti_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 136 | `tici_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 137 | `narcotic_drugs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 138 | `approach_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 139 | `tcmi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 140 | `outp_self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 141 | `hosp_self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 142 | `self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 143 | `separate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 144 | `valuable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 145 | `poision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 146 | `infusion_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 147 | `divide_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 148 | `dosage_route_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 149 | `freq_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 150 | `inp_dosage_route_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 151 | `inp_freq_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 152 | `dose` | character varying | 19 | — | — | 否 | 否 | — | — |
| 153 | `dose_unit_name` | character varying | 16 | — | — | 否 | 否 | — | — |
| 154 | `lowdosage_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 155 | `print_name` | character varying | 256 | — | — | 否 | 否 | — | — |
| 156 | `approval_no` | character varying | 256 | — | — | 否 | 否 | — | — |
| 157 | `pharm_lv1_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 158 | `pharm_lv1_class_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 159 | `pharm_lv1_class_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 160 | `pharm_lv2_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 161 | `pharm_lv2_class_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 162 | `pharm_lv2_class_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 163 | `pharm_lv3_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 164 | `pharm_lv3_class_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 165 | `pharm_lv3_class_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 166 | `medicine_dosage_form_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 167 | `medicine_dosage_form_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 168 | `medicine_dosage_form_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 169 | `medicine_dtl` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 170 | `tcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 171 | `qty_4n7_purch_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 172 | `ddd_unit_name` | character varying | 255 | — | — | 否 | 否 | — | — |
| 173 | `retail_pack_unit_desc` | character varying | 255 | — | — | 否 | 否 | — | — |
| 174 | `pack_no` | character varying | 100 | — | — | 否 | 否 | — | — |
| 175 | `pharm_lv4_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 176 | `pharm_lv4_class_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 177 | `pharm_lv4_class_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 178 | `basic_spec` | character varying | 255 | — | — | 否 | 否 | — | — |
| 179 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 180 | `intravenous_flag` | numeric | — | 12 | 0 | 否 | 否 | — | — |
| 181 | `pharmacology_class_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 182 | `herb_attr_type_code` | character varying | 128 | — | — | 否 | 否 | — | — |
| 183 | `herb_attr_type_no` | character varying | 128 | — | — | 否 | 否 | — | — |
| 184 | `herb_attr_type_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 185 | `stat_standard_medicine_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 186 | `stat_standard_medicine_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 187 | `stat_standard_medicine_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 188 | `granules_flag` | numeric | — | 12 | 0 | 否 | 否 | — | — |
| 189 | `small_package_herb_flag` | numeric | — | 12 | 0 | 否 | 否 | — | — |
| 190 | `manufact_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 191 | `outp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 192 | `outp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 193 | `outp_invoice_item_name` | text | — | — | — | 否 | 否 | — | — |
| 194 | `inp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 195 | `inp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 196 | `inp_invoice_item_name` | text | — | — | — | 否 | 否 | — | — |
| 197 | `antitumor_hosp_mgt_level_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 198 | `antiemetics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 199 | `tpn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 200 | `cpds_flag` | numeric | — | 12 | 0 | 否 | 否 | — | — |
| 201 | `separate_account_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 202 | `med_adn_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 203 | `medicine_id_source` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 204 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 205 | `traceability_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 206 | `medicine_no_f5` | character varying | 128 | — | — | 否 | 否 | — | — |
| 207 | `source_medicine_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 208 | `herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |
| 209 | `ciidl_medic_flag` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 210 | `rdd_medic_flag` | numeric | — | — | — | 否 | 否 | — | — |
| 211 | `bulk_herb_flag` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 212 | `herb_prepa_flag` | numeric | — | 19 | 0 | 否 | 否 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；201 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
