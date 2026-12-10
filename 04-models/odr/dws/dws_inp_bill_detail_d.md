# dws_inp_bill_detail_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_bill_detail_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(inp)住院费用_住院患者账单信息 |
| 字段数 | 243 |
| 主键 | `sys_soid`, `inpatient_bill_detail_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地时间戳 |
| 5 | `inpatient_bill_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 住院账单明细标识 |
| 6 | `inp_bill_detail_request_id` | character varying | 64 | — | — | 否 | 否 | — | 住院账单明细的请求标识 |
| 7 | `inpatient_bill_id` | character varying | 64 | — | — | 否 | 否 | — | 住院账单标识 |
| 8 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 9 | `produce_fee_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 产生费用的就诊标识 |
| 10 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床位标识 |
| 11 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位编码 |
| 12 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识 |
| 13 | `cli_order_item_qty` | numeric | — | 16 | 0 | 否 | 否 | — | 医嘱项(服务)数量 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 15 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 16 | `gender_no` | character varying | 32 | — | — | 否 | 否 | — | 性别编码 |
| 17 | `gender_name` | character varying | 24 | — | — | 否 | 否 | — | 性别名称 |
| 18 | `age` | integer | — | 32 | 0 | 否 | 否 | 0 | 年龄 |
| 19 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 20 | `prescribed_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 开立人代理键 |
| 21 | `prescribed_no` | character varying | 128 | — | — | 否 | 否 | — | 开立人编码 |
| 22 | `prescribed_name` | character varying | 64 | — | — | 否 | 否 | — | 开立人名称 |
| 23 | `prescribing_dept_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 开立科室代理键 |
| 24 | `prescribing_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 开立科室编码 |
| 25 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称 |
| 26 | `prescribing_ward_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 开立病区代理键 |
| 27 | `prescribing_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 开立病区编码 |
| 28 | `prescribing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 开立病区名称 |
| 29 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开立时间 |
| 30 | `exec_dept_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 执行科室代理键 |
| 31 | `exec_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 执行科室编码 |
| 32 | `exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 执行科室名称 |
| 33 | `billed_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 记账人代理键 |
| 34 | `billed_no` | character varying | 128 | — | — | 否 | 否 | — | 记账人编码 |
| 35 | `billed_name` | character varying | 64 | — | — | 否 | 否 | — | 记账人名称 |
| 36 | `billing_dept_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 记账科室代理键 |
| 37 | `billing_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 记账科室编码 |
| 38 | `billing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 记账科室名称 |
| 39 | `billing_ward_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 记账病区代理键 |
| 40 | `billing_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 记账病区编码 |
| 41 | `billing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 记账病区名称 |
| 42 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 记账时间 |
| 43 | `settled_status` | character varying | 64 | — | — | 否 | 否 | — | 结算状态 |
| 44 | `settled_status_no` | character varying | 16 | — | — | 否 | 否 | — | 结算状态编码 |
| 45 | `settled_status_name` | character varying | 64 | — | — | 否 | 否 | — | 结算状态名称 |
| 46 | `medical_group_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 诊疗组代理键 |
| 47 | `medical_group_no` | character varying | 64 | — | — | 否 | 否 | 0 | 诊疗组编码 |
| 48 | `medical_group_name` | character varying | 64 | — | — | 否 | 否 | 0 | 诊疗组名称 |
| 49 | `charging_item_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费大项目代理键 |
| 50 | `charging_item_category_no` | character varying | 64 | — | — | 否 | 否 | — | 收费大项目编码 |
| 51 | `charging_item_category_name` | character varying | 64 | — | — | 否 | 否 | — | 收费大项目名称 |
| 52 | `billing_strategy_setting_id` | character varying | 64 | — | — | 否 | 否 | — | 计费策略设置标识 |
| 53 | `billing_strategy_factor` | numeric | — | 16 | 0 | 否 | 否 | 1 | 计费策略系数 |
| 54 | `billing_resource_type_id` | character varying | 64 | — | — | 否 | 否 | — | 计费资源类型代码 |
| 55 | `billing_resource_type_no` | character varying | 128 | — | — | 否 | 否 | — | 计费资源类型编码 |
| 56 | `billing_resource_type_name` | character varying | 64 | — | — | 否 | 否 | — | 计费资源类型名称 |
| 57 | `billing_resource_id` | character varying | 128 | — | — | 否 | 否 | — | 计费资源标识 |
| 58 | `billing_resource_name` | character varying | 128 | — | — | 否 | 否 | — | 计费资源名称 |
| 59 | `billing_resource_unit_id` | character varying | 64 | — | — | 否 | 否 | — | 计费资源单位标识 |
| 60 | `billing_resource_unit` | character varying | 64 | — | — | 否 | 否 | — | 计费资源单位 |
| 61 | `retail_price` | numeric | — | 19 | 4 | 否 | 否 | 0 | 零售单价 |
| 62 | `retail_price_numerator` | numeric | — | 19 | 4 | 否 | 否 | — | 零售单价分子 |
| 63 | `retail_price_denominator` | numeric | — | 19 | 4 | 否 | 否 | — | 零售单价分母 |
| 64 | `retail_qty` | numeric | — | 16 | 0 | 否 | 否 | — | 零售数量 |
| 65 | `retail_amount` | numeric | — | 19 | 4 | 否 | 否 | 0 | 零售金额 |
| 66 | `refundable_retail_qty` | numeric | — | 16 | 0 | 否 | 否 | — | 未退零售数量 |
| 67 | `standard_price` | numeric | — | 19 | 4 | 否 | 否 | 0 | 标准单价 |
| 68 | `standard_price_id` | character varying | 64 | — | — | 否 | 否 | — | 标准单价标识 |
| 69 | `standard_amount` | numeric | — | 19 | 4 | 否 | 否 | 0 | 标准金额 |
| 70 | `rounding_amount` | numeric | — | 19 | 4 | 否 | 否 | 0 | 舍入金额 |
| 71 | `ms_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务标识 |
| 72 | `medicine_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品商品代理键 |
| 73 | `medicine_no` | character varying | 64 | — | — | 否 | 否 | — | 药品商品编码 |
| 74 | `medicine_name` | character varying | 256 | — | — | 否 | 否 | — | 药品商品名称 |
| 75 | `valid_period_in_month` | integer | — | 32 | 0 | 否 | 否 | — | 药品有效期（月） |
| 76 | `manufacturer_id` | character varying | 64 | — | — | 否 | 否 | — | 生产厂家标识 |
| 77 | `place_of_production_code` | character varying | 64 | — | — | 否 | 否 | — | 产地代码 |
| 78 | `medicine_source_code` | character varying | 64 | — | — | 否 | 否 | — | 药品来源代码 |
| 79 | `pack_spec` | character varying | 128 | — | — | 否 | 否 | — | 包装规格 |
| 80 | `basic_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 基本包装单位代码 |
| 81 | `retail_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 零售价包装单位代码 |
| 82 | `retail_pack_conv_factor` | numeric | — | 19 | 0 | 否 | 否 | — | 零售价包装系数 |
| 83 | `high_risk_medicine_level_code` | character varying | 64 | — | — | 否 | 否 | — | 高危药品级别代码 |
| 84 | `prov_basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 省基本药物目录标志 |
| 85 | `city_basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 市基本药物目录标志 |
| 86 | `prov_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 省重点监控药品标志 |
| 87 | `city_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 市重点监控药品标志 |
| 88 | `dual_channel_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 双通道药品标志 |
| 89 | `ext_prescription_med_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 延伸处方药品目录标志 |
| 90 | `gcp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | GCP药品标志 |
| 91 | `gmp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | GMP药品标志 |
| 92 | `ddd_value` | numeric | — | 25 | 0 | 否 | 否 | 0 | DDD值 |
| 93 | `ddd_unit_code` | character varying | 64 | — | — | 否 | 否 | — | DDD单位编码(最小单位) |
| 94 | `nedl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 国家基本药物目录标志 |
| 95 | `nation_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 国家重点监控药品标志 |
| 96 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志 |
| 97 | `antibactrl_level_code` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级代码 |
| 98 | `otc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OTC标志 |
| 99 | `light_avoid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 避光标志 |
| 100 | `ast_reqired_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需皮试标志 |
| 101 | `ast_free_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免试标志 |
| 102 | `outp_self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊自费标志 |
| 103 | `inp_self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院自费标志(医保) |
| 104 | `medinsur_high_price_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保高价药标志 |
| 105 | `desensitizat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 允许脱敏标志 |
| 106 | `allow_self_provided_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 允许自备标志 |
| 107 | `herbal_extract_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 膏方标志 |
| 108 | `selected_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中选药标志 |
| 109 | `allow_ext_provision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 允许外配标志 |
| 110 | `herb_falg` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药标识 |
| 111 | `targeted_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 靶向药标志 |
| 112 | `medicine_take_out_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可出院带药标志 |
| 113 | `negotiation_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 谈判药标志 |
| 114 | `ast_optional_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可选皮试标志 |
| 115 | `confusable_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 易混淆药品标志 |
| 116 | `medinsur_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保药品标志 |
| 117 | `solvent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 溶媒标志 |
| 118 | `adjuvant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 辅助用药标志 |
| 119 | `slow_release_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 缓释制剂标志 |
| 120 | `lactation_prudent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 哺乳期慎用标志 |
| 121 | `athlete_prohibited_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 运动员禁忌标志 |
| 122 | `biological_agents_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 生物制剂标志 |
| 123 | `compound_presc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复方标志 |
| 124 | `vaccine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疫苗标志 |
| 125 | `chemotherapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 化疗药标志 |
| 126 | `anticancer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗癌药标志 |
| 127 | `imported_medicines_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 进口药品标志 |
| 128 | `carbapenem_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 碳青霉烯类抗菌药使用标志 |
| 129 | `intravenous_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液药物使用标志 |
| 130 | `proton_pump_inhibitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质子泵抑制药使用标志 |
| 131 | `restricted_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制类抗菌药物使用标志 |
| 132 | `special_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊抗菌药物使用标志 |
| 133 | `antibacterial_combination_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物联合用药标志 |
| 134 | `g1g2_cephalosporins_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一二代头孢菌素标志 |
| 135 | `special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需标志 |
| 136 | `approach_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径患者费用标志 |
| 137 | `drug_dosage_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品剂型代理键 |
| 138 | `drug_dosage_no` | character varying | 64 | — | — | 否 | 否 | — | 药品剂型代码 |
| 139 | `drug_dosage_name` | character varying | 64 | — | — | 否 | 否 | — | 药品剂型名称 |
| 140 | `drug_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品大类代理键 |
| 141 | `drug_category_no` | character varying | 64 | — | — | 否 | 否 | — | 药品大类编码 |
| 142 | `drug_category_name` | character varying | 64 | — | — | 否 | 否 | — | 药品大类名称 |
| 143 | `bill_detail_qty` | integer | — | 32 | 0 | 否 | 否 | 0 | 账单详情数量 |
| 144 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID |
| 145 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 146 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 147 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 148 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 149 | `drug_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 药品标志（按大项目） |
| 150 | `mtrl_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 材料费标志 |
| 151 | `basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 基本药物目录标志 |
| 152 | `high_consumables_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 高值耗材标志 |
| 153 | `medical_service_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 医疗服务费用标志 |
| 154 | `tcm_prepared_slices_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药饮片标志 |
| 155 | `tcm_diag_tech_service_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 中医诊疗技术服务费用标志 |
| 156 | `implant_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 植入物费用标志 |
| 157 | `clc_diag_reagent_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 临床诊断试剂费用标志 |
| 158 | `labtest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验费标志 |
| 159 | `rdhy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 摄片费标志 |
| 160 | `scopy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 透视费标志 |
| 161 | `blo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血费标志 |
| 162 | `oxy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输氧费标志 |
| 163 | `wm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西药费标志 |
| 164 | `tcmpat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药费标志 |
| 165 | `tcmherb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药费标志 |
| 166 | `oth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他费用标志 |
| 167 | `focus_on_mhvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控高值耗材标志 |
| 168 | `focus_on_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控药品标志 |
| 169 | `focus_on_mcabp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控化学药品和生物制品标志 |
| 170 | `outoff_catalog_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 目录外药品标志 |
| 171 | `inp_times` | numeric | — | 19 | 0 | 否 | 否 | — | 住院次数（person_id+times 标记一次就诊） |
| 172 | `adm_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 173 | `imrn` | character varying | 24 | — | — | 否 | 否 | — | 病历号 |
| 174 | `qty_4n7_purch_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 4+7带量采购标志 |
| 175 | `all_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 检查费标志（检查+化验） |
| 176 | `valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效标志 |
| 177 | `retail_price_unit_factor` | numeric | — | 16 | 4 | 否 | 否 | — | 零售价单位系数 |
| 178 | `basic_pack_unit_no` | character varying | 64 | — | — | 否 | 否 | — | 基本包装单位编码 |
| 179 | `basic_pack_unit_name` | character varying | 128 | — | — | 否 | 否 | — | 基本包装单位名称 |
| 180 | `basic_pack_unit_qty` | numeric | — | 16 | 4 | 否 | 否 | — | 基本包装单位数量 |
| 181 | `basic_pack_unit_price` | numeric | — | 16 | 4 | 否 | 否 | 0 | 基本包装单位单价 |
| 182 | `basic_pack_unit_amount` | numeric | — | 16 | 4 | 否 | 否 | 0 | 基本包装单位金额 |
| 183 | `treat_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 治疗费标志 |
| 184 | `diag_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 诊疗费标志 |
| 185 | `nurs_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 护理费标志 |
| 186 | `oprn_matl_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 手术材料费标志 |
| 187 | `no_tcm_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 药品标志（不含饮片） |
| 188 | `oth_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 药品标志（另一种规则，计费类型） |
| 189 | `oprn_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 手术费标志 |
| 190 | `operating_room_mtrl_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 执行科室为手术室的材料费标志 |
| 191 | `operating_room_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 执行科室为手术室的药费标志 |
| 192 | `operating_room_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 执行科室为手术室的诊疗费标志 |
| 193 | `cu_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 执行科室监护室药费标志 |
| 194 | `cu_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 执行科室为监护室的诊疗费标志 |
| 195 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 196 | `encounter_type_no` | character varying | 16 | — | — | 否 | 否 | — | 就诊类型编码 |
| 197 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 198 | `ms_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务编码 |
| 199 | `ms_name` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务名称 |
| 200 | `source_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源创建日期时间 |
| 201 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 202 | `belonged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 患者所属科室代理健 |
| 203 | `belonged_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 患者所属科室标识 |
| 204 | `belonged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 患者所属科室编码 |
| 205 | `belonged_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 患者所属科室名称 |
| 207 | `non_drug_therapy_of_tcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医非药物疗法治疗标志 |
| 208 | `cumulative_ddd` | numeric | — | 19 | 0 | 否 | 否 | — | 累计DDD数 |
| 209 | `inp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院发票项目代理键 |
| 210 | `armymen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 军人标志 |
| 211 | `local_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 地方患者标志 |
| 212 | `prescribing_hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 开立院区标识 |
| 213 | `exec_hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 执行院区标识 |
| 214 | `billing_hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 记账院区标识 |
| 215 | `belonged_hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 所属院区标识 |
| 216 | `antitumor_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗肿瘤药物标志 |
| 217 | `antitumor_comm_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通使用级抗肿瘤药物标志 |
| 218 | `antitumor_restricted_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制使用级抗肿瘤药物标志 |
| 219 | `billing_apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 计费申请时间 |
| 220 | `herb_prepa_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 中药制剂标志 |
| 221 | `medical_ins_herb_prepa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗机构中药制剂标志 |
| 222 | `pte_diagnostic_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PTE行确诊检查标志(CT肺动脉造影或放射性核素肺通气灌注扫描或磁共振肺动脉造影或肺动脉造影中任一项) |
| 223 | `pte_vte_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PTE行深静脉血栓相关检查标志(静脉超声、CT静脉造影、放射性核素静脉显象、磁共振静脉造影、静脉造影中任一项) |
| 224 | `pte_image_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PTE行影像学检查标志(影像学检查包括超声心动图或CT肺动脉造影检查) |
| 225 | `pte_myocardium_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PTE心肌损伤标志物检测标志(心脏生物学标志物包括BNP/NT-proBNP、肌钙蛋白) |
| 226 | `pte_heart_failure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PTE心衰标志物检测标志(心脏生物学标志物包括BNP/NT-proBNP、肌钙蛋白) |
| 227 | `copd_blood_analysis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | COPD行动脉血气分析标志 |
| 228 | `copd_chest_image_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | COPD行胸部影像学检查标志 |
| 229 | `copd_ecg_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | COPD行心电图检查标志 |
| 230 | `copd_echocardiogram_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | COPD行超声心动图检查标志 |
| 231 | `pathogen_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 送病原学检验标志 |
| 232 | `copd_bronchodilator_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | COPD应用雾化吸入支气管扩张剂治疗标志 |
| 233 | `invasive_ventilate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有创机械通气治疗标志 |
| 234 | `non_invasive_ventilate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无创机械通气治疗标志 |
| 235 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 236 | `admitted_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院机构代理键 |
| 237 | `admitted_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院院区代理键 |
| 238 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 239 | `discharged_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院机构代理键 |
| 240 | `discharged_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院院区代理键 |
| 241 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 242 | `exec_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行机构代理键 |
| 243 | `exec_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行院区代理键 |
| 244 | `baby_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 新生儿标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；243 列，主键 sys_soid, inpatient_bill_detail_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
