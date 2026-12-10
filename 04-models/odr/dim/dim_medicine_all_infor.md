# dim_medicine_all_infor

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medicine_all_infor` |
| 对象类型 | TABLE |
| 表注释 | dim_药事(med)_药品信息 |
| 字段数 | 212 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `medicine_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `med_ext_ref_id` | character varying | 64 | — | — | 否 | 否 | — | 外部系统唯一标识 |
| 6 | `medicine_key` | numeric | — | 19 | 0 | 否 | 是 | — | 药品代理键 |
| 7 | `medicine_id` | character varying | 64 | — | — | 是 | 是 | — | 药品标识 |
| 8 | `medicine_primary_no` | character varying | 64 | — | — | 否 | 否 | — | 药品商品主编码 |
| 9 | `medicine_standard_id` | character varying | 64 | — | — | 否 | 否 | — | 药品国标码 |
| 10 | `medicine_no` | character varying | 64 | — | — | 否 | 否 | — | 药品编码 |
| 11 | `medicine_name` | character varying | 256 | — | — | 否 | 否 | — | 药品名称(中文名称) |
| 12 | `comment_medicine_name` | character varying | 256 | — | — | 否 | 否 | — | 药品通用名称 |
| 13 | `medicine_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品类型代理键 |
| 14 | `cgg` | character varying | 64 | — | — | 否 | 否 | — | 浓度 |
| 15 | `weight` | numeric | — | 16 | 4 | 否 | 否 | — | 重量 |
| 16 | `weight_unit` | character varying | 16 | — | — | 否 | 否 | — | 重量单位 |
| 17 | `vol` | character varying | 64 | — | — | 否 | 否 | — | 体积 |
| 18 | `vol_unit` | character varying | 16 | — | — | 否 | 否 | — | 体积单位 |
| 19 | `pack_spec` | character varying | 128 | — | — | 否 | 否 | — | 包装规格 |
| 20 | `pack_spec_desc` | character varying | 128 | — | — | 否 | 否 | — | 包装规格说明 |
| 21 | `serial_no` | character varying | 64 | — | — | 否 | 否 | — | 包装序号(00,01,02) |
| 22 | `basic_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 基本包装单位代码 |
| 23 | `retail_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 零售价包装单位代码 |
| 24 | `retail_pack_conv_factor` | numeric | — | 19 | 4 | 否 | 否 | — | 零售价包装系数 |
| 25 | `medicine_type_no` | character varying | 64 | — | — | 否 | 否 | — | 药品类型代码 |
| 26 | `medicine_type_name` | character varying | 64 | — | — | 否 | 否 | — | 药品类型名称 |
| 27 | `medicine_mgt_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品管理分类代理键 |
| 28 | `medicine_mgt_class_id` | character varying | 64 | — | — | 否 | 否 | — | 药品管理分类编码 |
| 29 | `medicine_mgt_class_no` | character varying | 64 | — | — | 否 | 否 | — | 药品管理分类编码 |
| 30 | `medicine_mgt_class_name` | character varying | 64 | — | — | 否 | 否 | — | 药品管理分类名称 |
| 31 | `medicine_ledger_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品账目类别代理键 |
| 32 | `medicine_ledger_type_no` | character varying | 64 | — | — | 否 | 否 | — | 药品账目类别编码 |
| 33 | `medicine_ledger_type_name` | character varying | 64 | — | — | 否 | 否 | — | 药品账目类别名称 |
| 34 | `medicine_ledger_type_code` | character varying | 64 | — | — | 否 | 否 | — | 药品账目类别代码 |
| 35 | `outp_medicine_ledger_type_no` | character varying | 64 | — | — | 否 | 否 | — | 住院药品账目类别编码 |
| 36 | `outp_medicine_ledger_type_name` | character varying | 64 | — | — | 否 | 否 | — | 住院药品账目类别名称 |
| 37 | `inp_medicine_ledger_type_no` | character varying | 64 | — | — | 否 | 否 | — | 住院药品账目类别编码 |
| 38 | `inp_medicine_ledger_type_name` | character varying | 64 | — | — | 否 | 否 | — | 住院药品账目类别名称 |
| 39 | `outp_item_type_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊项目类别编码 |
| 40 | `outp_item_type_name` | character varying | 64 | — | — | 否 | 否 | — | 门诊项目类别名称 |
| 41 | `inp_item_type_code` | character varying | 64 | — | — | 否 | 否 | — | 住院项目类别编码 |
| 42 | `inp_item_type_name` | character varying | 64 | — | — | 否 | 否 | — | 住院项目类别名称 |
| 43 | `medicine_source_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品来源代理健 |
| 44 | `medicine_source_no` | character varying | 64 | — | — | 否 | 否 | — | 药品来源代码 |
| 45 | `medicine_source_name` | character varying | 64 | — | — | 否 | 否 | — | 药品来源名称 |
| 46 | `account_code` | character varying | 64 | — | — | 否 | 否 | — | 会计码 |
| 47 | `supplier_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品供应商代理键 |
| 48 | `supplier_no` | character varying | 128 | — | — | 否 | 否 | — | 药品供应商代码 |
| 49 | `supplier_name` | character varying | 512 | — | — | 否 | 否 | — | 药品供应商名称 |
| 50 | `manufacturer_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品生产厂家代理键 |
| 51 | `manufacturer_id` | character varying | 64 | — | — | 否 | 否 | — | 药品生产厂家标识 |
| 52 | `manufacturer_no` | character varying | 128 | — | — | 否 | 否 | — | 药品生产厂家代码 |
| 53 | `manufacturer_name` | character varying | 256 | — | — | 否 | 否 | — | 药品生产厂家名称 |
| 54 | `brand_no` | character varying | 128 | — | — | 否 | 否 | — | 品牌代码 |
| 55 | `brand_name` | character varying | 512 | — | — | 否 | 否 | — | 品牌名称 |
| 56 | `antibiotic_grade_key` | numeric | — | 4 | 0 | 否 | 否 | — | 抗生素级别代理键(DIM_MEDICINE_ANTIBIOTIC_GRADE) |
| 57 | `antibiotic_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级编码(DIM_MEDICINE_ANTIBIOTIC_GRADE) |
| 58 | `antibiotic_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级名称(DIM_MEDICINE_ANTIBIOTIC_GRADE) |
| 59 | `valid_period_in_month` | integer | — | 32 | 0 | 否 | 否 | — | 药品有效期（月） |
| 60 | `ddd_value` | numeric | — | 25 | 4 | 否 | 否 | — | DDD值 |
| 61 | `ddd_unit_code` | character varying | 64 | — | — | 否 | 否 | ''::character varying | DDD单位编码 |
| 62 | `enable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志 |
| 63 | `high_risk_medicine_level_code` | character varying | 64 | — | — | 否 | 否 | — | 高危药品级别代码 |
| 64 | `manufact_type_code` | character varying | 64 | — | — | 否 | 否 | — | 制造分类代码 |
| 65 | `wholesale_price` | numeric | — | 16 | 4 | 否 | 否 | — | 批发价 |
| 66 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | 拼音码 |
| 67 | `custom_no` | character varying | 64 | — | — | 否 | 否 | — | 自定义码 |
| 68 | `purchase_price` | numeric | — | 16 | 4 | 否 | 否 | — | 进价 |
| 69 | `retail_price` | numeric | — | 16 | 4 | 否 | 否 | — | 零售价 |
| 70 | `price_calc_mode_code` | character varying | 64 | — | — | 否 | 否 | — | 售价计算模式代码 |
| 71 | `retail_price2` | character varying | 64 | — | — | 否 | 否 | — | 零售价2 |
| 72 | `price_addition` | numeric | — | 19 | 4 | 否 | 否 | — | 售价加成率 |
| 73 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 74 | `city_basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 市基本药物目录标志 |
| 75 | `prov_basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 省基本药物目录标志 |
| 76 | `commodity_discontinued_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 商品停发标志 |
| 77 | `commodity_stop_pre_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 商品停开标志 |
| 78 | `prov_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 省重点监控药品标志 |
| 79 | `city_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 市重点监控药品标志 |
| 80 | `dual_channel_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 双通道药品标志 |
| 81 | `ext_prescription_med_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 延伸处方药品目录标志 |
| 82 | `gcp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | GCP药品标志 |
| 83 | `gmp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | GMP药品标志 |
| 84 | `nedl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 国家基本药物目录标志 |
| 85 | `nation_monitored_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 国家重点监控药品标志 |
| 86 | `nedl_name` | character varying | 64 | — | — | 否 | 否 | — | 基本药物目录 |
| 87 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标识 |
| 88 | `otc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OTC标志 |
| 89 | `light_avoid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 避光标志 |
| 90 | `ast_reqired_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需皮试标志 |
| 91 | `ast_free_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免试标志 |
| 92 | `desensitizat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 允许脱敏标志 |
| 93 | `allow_self_provided_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 允许自备标志 |
| 94 | `herbal_extract_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 膏方标志 |
| 95 | `selected_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中选药标志 |
| 96 | `allow_ext_provision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 允许外配标志 |
| 97 | `herb_falg` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药标志(废弃) |
| 98 | `targeted_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 靶向药标志 |
| 99 | `medicine_take_out_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可出院带药标志 |
| 100 | `negotiation_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 谈判药标志 |
| 101 | `ast_optional_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可选皮试标志 |
| 102 | `confusable_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 易混淆药品标志 |
| 103 | `medinsur_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保药品标识 |
| 104 | `solvent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 溶媒标志 |
| 105 | `adjuvant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 辅助用药标志 |
| 106 | `slow_release_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 缓释制剂标志 |
| 107 | `lactation_prudent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 哺乳期慎用标志 |
| 108 | `athlete_prohibited_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 运动员禁忌标志 |
| 109 | `biological_agents_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 生物制剂标志 |
| 110 | `compound_presc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复方标志 |
| 111 | `vaccine_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 疫苗类型代理键 |
| 112 | `vaccine_type_no` | character varying | 64 | — | — | 否 | 否 | — | 疫苗类型编码 |
| 113 | `vaccine_type_name` | character varying | 64 | — | — | 否 | 否 | — | 疫苗类型名称 |
| 114 | `vaccine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疫苗标识 |
| 115 | `chemotherapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 化疗药标志 |
| 116 | `anticancer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗癌药标志 |
| 117 | `imported_medicines_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 进口药品标志 |
| 118 | `carbapenem_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 碳青霉烯类抗菌药使用标志 |
| 119 | `proton_pump_inhibitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质子泵抑制药使用标志 |
| 120 | `restricted_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制类抗菌药物使用标志 |
| 121 | `special_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊抗菌药物使用标志 |
| 122 | `special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需标志 |
| 123 | `ant_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗栓药物标志 |
| 124 | `hi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 激素或免疫抑制剂标志 |
| 125 | `g1g2_cephalosporins_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一二代头孢菌素标志 |
| 126 | `ras_blocker_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RAS阻断剂标志 |
| 127 | `gcs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 糖皮质激素标志 |
| 128 | `anti_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗癫痫药物标志 |
| 129 | `statin_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 他汀药物标志 |
| 130 | `act_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗凝药物标志 |
| 131 | `hypo_drug_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 降糖药物标志 |
| 132 | `step_down_medic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 降压药物标志 |
| 133 | `ah_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 哮喘激素标志 |
| 134 | `laba_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 支气管扩张剂标志 |
| 135 | `anti_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗血小板药物标志 |
| 136 | `tici_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 溶栓治疗标志 |
| 137 | `narcotic_drugs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉药物标志 |
| 138 | `approach_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径患者费用标志 |
| 139 | `tcmi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药注射剂标志（中药注射剂是指批准文号为国药准字Z开头的注射剂） |
| 140 | `outp_self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊自费标志 |
| 141 | `hosp_self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院自费标志 |
| 142 | `self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自费标志 |
| 143 | `separate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单列标志 |
| 144 | `valuable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 贵重药品标志 |
| 145 | `poision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 毒麻药品标志 |
| 146 | `infusion_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 大输液标志 |
| 147 | `divide_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分装标志 |
| 148 | `dosage_route_code` | character varying | 64 | — | — | 否 | 否 | — | 常用给药方式 |
| 149 | `freq_code` | character varying | 64 | — | — | 否 | 否 | — | 频次码 |
| 150 | `inp_dosage_route_code` | character varying | 64 | — | — | 否 | 否 | — | 住院常用给药方式 |
| 151 | `inp_freq_code` | character varying | 64 | — | — | 否 | 否 | — | 住院频次码 |
| 152 | `dose` | character varying | 19 | — | — | 否 | 否 | ''::character varying | 常用剂量 |
| 153 | `dose_unit_name` | character varying | 16 | — | — | 否 | 否 | — | 常用剂量单位 |
| 154 | `lowdosage_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 最低剂量标志 |
| 155 | `print_name` | character varying | 256 | — | — | 否 | 否 | — | 打印名称 |
| 156 | `approval_no` | character varying | 256 | — | — | 否 | 否 | — | 批准文号 |
| 157 | `pharm_lv1_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 一级药理类别代理健-保留字段-未赋值 |
| 158 | `pharm_lv1_class_no` | character varying | 64 | — | — | 否 | 否 | — | 一级药理类别代码-保留字段-未赋值 |
| 159 | `pharm_lv1_class_name` | character varying | 64 | — | — | 否 | 否 | — | 一级药理类别名称-保留字段-未赋值 |
| 160 | `pharm_lv2_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 二级药理类别代理健-保留字段-未赋值 |
| 161 | `pharm_lv2_class_no` | character varying | 64 | — | — | 否 | 否 | — | 二级药理类别代码-保留字段-未赋值 |
| 162 | `pharm_lv2_class_name` | character varying | 64 | — | — | 否 | 否 | — | 二级药理类别名称-保留字段-未赋值 |
| 163 | `pharm_lv3_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 三级药理类别代理健-保留字段-未赋值 |
| 164 | `pharm_lv3_class_no` | character varying | 64 | — | — | 否 | 否 | — | 三级药理类别代码-保留字段-未赋值 |
| 165 | `pharm_lv3_class_name` | character varying | 64 | — | — | 否 | 否 | — | 三级药理类别名称-保留字段-未赋值 |
| 166 | `medicine_dosage_form_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品剂型代理健 |
| 167 | `medicine_dosage_form_no` | character varying | 64 | — | — | 否 | 否 | — | 药品剂型代码 |
| 168 | `medicine_dosage_form_name` | character varying | 64 | — | — | 否 | 否 | — | 药品剂型名称 |
| 169 | `medicine_dtl` | numeric | — | 19 | 0 | 否 | 否 | — | 皮试标志 |
| 170 | `tcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药饮片标志 |
| 171 | `qty_4n7_purch_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 4+7带量采购标志 |
| 172 | `ddd_unit_name` | character varying | 255 | — | — | 否 | 否 | — | ddd单位名称 |
| 173 | `retail_pack_unit_desc` | character varying | 255 | — | — | 否 | 否 | — | 零售价包装单位描述 |
| 174 | `pack_no` | character varying | 100 | — | — | 否 | 否 | — | 规格序号 |
| 175 | `pharm_lv4_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 四级药理类别代理健-保留字段-未赋值 |
| 176 | `pharm_lv4_class_no` | character varying | 64 | — | — | 否 | 否 | — | 四级药理类别代码-保留字段-未赋值 |
| 177 | `pharm_lv4_class_name` | character varying | 64 | — | — | 否 | 否 | — | 四级药理类别名称-保留字段-未赋值 |
| 178 | `basic_spec` | character varying | 255 | — | — | 否 | 否 | — | 基本规格 |
| 179 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 180 | `intravenous_flag` | numeric | — | 12 | 0 | 否 | 否 | — | 静脉治疗标志 |
| 181 | `pharmacology_class_no` | character varying | 64 | — | — | 否 | 否 | — | 药理分类 |
| 182 | `herb_attr_type_code` | character varying | 128 | — | — | 否 | 否 | — | 草药属性类型代码 |
| 183 | `herb_attr_type_no` | character varying | 128 | — | — | 否 | 否 | — | 草药属性类型编码 |
| 184 | `herb_attr_type_name` | character varying | 128 | — | — | 否 | 否 | — | 草药属性类型名称 |
| 185 | `stat_standard_medicine_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 186 | `stat_standard_medicine_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 187 | `stat_standard_medicine_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 188 | `granules_flag` | numeric | — | 12 | 0 | 否 | 否 | — | 颗粒剂标志 |
| 189 | `small_package_herb_flag` | numeric | — | 12 | 0 | 否 | 否 | — | 小包装标志 |
| 190 | `manufact_type_no` | character varying | 64 | — | — | 否 | 否 | — | 制造分类编码 |
| 191 | `outp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊发票项目代理键 |
| 192 | `outp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊发票项目代码 |
| 193 | `outp_invoice_item_name` | text | — | — | — | 否 | 否 | — | 门诊发票项目名称 |
| 194 | `inp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院发票项目代理键 |
| 195 | `inp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院发票项目代码 |
| 196 | `inp_invoice_item_name` | text | — | — | — | 否 | 否 | — | 住院发票项目名称 |
| 197 | `antitumor_hosp_mgt_level_code` | character varying | 64 | — | — | 否 | 否 | — | 抗肿瘤药物医院管理级别代码 |
| 198 | `antiemetics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 止吐剂标志 |
| 199 | `tpn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃肠外营养液标志 |
| 200 | `cpds_flag` | numeric | — | 12 | 0 | 否 | 否 | — | 按中成药统计标志 |
| 201 | `separate_account_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单独核算药品标志 |
| 202 | `med_adn_id` | character varying | 64 | — | — | 否 | 否 | — | 药品通用ID |
| 203 | `medicine_id_source` | numeric | — | 19 | 0 | 否 | 否 | — | 药品标识 |
| 204 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 205 | `traceability_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可溯源标志 |
| 206 | `medicine_no_f5` | character varying | 128 | — | — | 否 | 否 | — | 药品编码[标化结果] |
| 207 | `source_medicine_no` | character varying | 64 | — | — | 否 | 否 | — | 原药品编码 |
| 208 | `herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药标志 |
| 209 | `ciidl_medic_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 创新药应用指导目录标志 |
| 210 | `rdd_medic_flag` | numeric | — | — | — | 否 | 否 | — | 获批或医保认可罕见病药品标志 |
| 211 | `bulk_herb_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 散装药品标志 |
| 212 | `herb_prepa_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 中药制剂药品标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；212 列，主键 hosp_scope_soid, sys_soid, medicine_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
