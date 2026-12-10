# dws_outp_order_label_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_order_label_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医嘱(order)_门诊药品医嘱标签宽表 |
| 字段数 | 185 |
| 主键 | `cli_order_item_id`, `hosp_scope_soid`, `sys_soid`, `cli_order_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间 |
| 5 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识 |
| 6 | `cli_order_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱套标识 |
| 8 | `register_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记标识（挂号） |
| 9 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 10 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 11 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 12 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 13 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 14 | `cli_order_type_code` | character varying | 64 | — | — | 否 | 否 | — | 医嘱类型代码 |
| 15 | `cli_order_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医嘱类型编码(1,3,16) |
| 16 | `cli_order_type_name` | character varying | 128 | — | — | 否 | 否 | — | 医嘱类型名称 |
| 17 | `recipe_amount` | numeric | — | 19 | 6 | 否 | 否 | 0 | 处方金额 |
| 18 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键 |
| 19 | `prescribing_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 开立科室标识 |
| 20 | `prescribing_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编码 |
| 21 | `prescribing_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开立科室名称 |
| 22 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键 |
| 23 | `prescribing_doctor_by` | character varying | 64 | — | — | 否 | 否 | — | 开立医生标识 |
| 24 | `prescribing_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生编码 |
| 25 | `prescribing_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 开立医生名称 |
| 26 | `medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊疗组代理键 |
| 27 | `medical_group_no` | character varying | 64 | — | — | 否 | 否 | — | 诊疗组代码 |
| 28 | `medical_group_name` | character varying | 128 | — | — | 否 | 否 | — | 诊疗组名称 |
| 29 | `prescribing_doctor_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生所属科室编码 |
| 30 | `prescribing_doctor_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生所属科室编码 |
| 31 | `prescribing_doctor_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开立医生所属科室名称 |
| 32 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开立日期时间 |
| 33 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 结算日期 |
| 34 | `electronic_signature_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 电子签名标志 |
| 35 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 36 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 37 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 38 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 39 | `tcm_rx_qty` | integer | — | 32 | 0 | 否 | 否 | — | 处方帖数 |
| 40 | `rx_day_qty` | integer | — | 32 | 0 | 否 | 否 | — | 处方天数 |
| 41 | `drug_use_intention_code` | character varying | 64 | — | — | 否 | 否 | — | 用药目的代码 |
| 42 | `drug_use_intention_no` | character varying | 64 | — | — | 否 | 否 | — | 用药目的编码-冗 |
| 43 | `drug_use_intention_name` | character varying | 128 | — | — | 否 | 否 | — | 用药目的名称-冗 |
| 44 | `frequency_id` | character varying | 64 | — | — | 否 | 否 | — | 频次标识 |
| 45 | `frequency_no` | character varying | 64 | — | — | 否 | 否 | — | 频次编码 |
| 46 | `frequency_name` | character varying | 128 | — | — | 否 | 否 | — | 频次名称 |
| 47 | `drip_rate` | numeric | — | 16 | 0 | 否 | 否 | — | 滴速 |
| 48 | `drip_rate_unit_id` | character varying | 64 | — | — | 否 | 否 | — | 滴速单位ID |
| 49 | `drip_rate_unit_no` | character varying | 64 | — | — | 否 | 否 | — | 滴速单位编码 |
| 50 | `drip_rate_unit_name` | character varying | 128 | — | — | 否 | 否 | — | 滴速单位名称 |
| 51 | `drip_rate_desc` | character varying | 128 | — | — | 否 | 否 | — | 滴速说明 |
| 52 | `dosage_route_id` | character varying | 64 | — | — | 否 | 否 | — | 给药途径ID |
| 53 | `dosage_route_no` | character varying | 64 | — | — | 否 | 否 | — | 给药途径编码 |
| 54 | `dosage_route_name` | character varying | 128 | — | — | 否 | 否 | — | 给药途径名称 |
| 55 | `prescription_name_name` | character varying | 128 | — | — | 否 | 否 | — | 草药处方名称 |
| 56 | `prescription_rule_code` | character varying | 64 | — | — | 否 | 否 | — | 处方法则代码 |
| 57 | `prescription_rule_no` | character varying | 64 | — | — | 否 | 否 | — | 处方法则编码 |
| 58 | `prescription_rule_name` | character varying | 128 | — | — | 否 | 否 | — | 处方法则名称 |
| 59 | `start_use_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 服药日期 |
| 60 | `drug_usage_freq_days` | integer | — | 32 | 0 | 否 | 否 | — | 服药周期天数 |
| 61 | `drug_usage_freq_quantity` | integer | — | 32 | 0 | 否 | 否 | — | 服药周期付数 |
| 62 | `decoction_method_code` | character varying | 64 | — | — | 否 | 否 | — | 煎法代码 |
| 63 | `decoction_method_no` | character varying | 64 | — | — | 否 | 否 | — | 煎法编码 |
| 64 | `decoction_method_name` | character varying | 128 | — | — | 否 | 否 | — | 煎法名称 |
| 65 | `served_decoction_code` | character varying | 64 | — | — | 否 | 否 | — | 代煎方式代码 |
| 66 | `served_decoction_no` | character varying | 64 | — | — | 否 | 否 | — | 代煎方式编码 |
| 67 | `served_decoction_name` | character varying | 128 | — | — | 否 | 否 | — | 代煎方式名称 |
| 68 | `served_decoction_quantity` | integer | — | 32 | 0 | 否 | 否 | — | 代煎付数 |
| 69 | `processed_amount` | integer | — | 32 | 0 | 否 | 否 | — | 制出总量 |
| 70 | `processed_unit_id` | character varying | 64 | — | — | 否 | 否 | — | 制出单位ID |
| 71 | `processed_unit_no` | character varying | 64 | — | — | 否 | 否 | — | 制出单位编码 |
| 72 | `processed_unit_name` | character varying | 128 | — | — | 否 | 否 | — | 制出单位名称 |
| 73 | `medicine_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品商品代理键 |
| 74 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | 药品商品ID |
| 75 | `medicine_primary_no` | character varying | 64 | — | — | 否 | 否 | — | 药品商品主编码 |
| 76 | `medicine_name` | character varying | 128 | — | — | 否 | 否 | — | 药品商品名称 |
| 77 | `med_type_code` | character varying | 64 | — | — | 否 | 否 | — | 药品类型代码 |
| 78 | `med_type_no` | character varying | 64 | — | — | 否 | 否 | — | 药品类型编码 |
| 79 | `med_type_name` | character varying | 128 | — | — | 否 | 否 | — | 药品类型名称 |
| 80 | `pharmacy_id` | character varying | 64 | — | — | 否 | 否 | — | 药房ID |
| 81 | `pharmacy_no` | character varying | 64 | — | — | 否 | 否 | — | 药房编码 |
| 82 | `pharmacy_name` | character varying | 128 | — | — | 否 | 否 | — | 药房名称 |
| 83 | `medicine_spec` | character varying | 128 | — | — | 否 | 否 | — | 药品规格 |
| 84 | `retail_price` | character varying | 64 | — | — | 否 | 否 | — | 零售价 |
| 85 | `dose` | numeric | — | 16 | 4 | 否 | 否 | — | 剂量 |
| 86 | `dose_unit_id` | character varying | 64 | — | — | 否 | 否 | — | 剂量单位ID |
| 87 | `dose_unit_no` | character varying | 64 | — | — | 否 | 否 | — | 剂量单位编码 |
| 88 | `dose_unit_name` | character varying | 128 | — | — | 否 | 否 | — | 剂量单位名称 |
| 89 | `special_decoct_code` | character varying | 64 | — | — | 否 | 否 | — | 煎法要求代码 |
| 90 | `special_decoct_no` | character varying | 64 | — | — | 否 | 否 | — | 煎法要求编码 |
| 91 | `special_decoct_name` | character varying | 128 | — | — | 否 | 否 | — | 煎法要求名称 |
| 92 | `tcm_prescription_order_code` | character varying | 64 | — | — | 否 | 否 | — | 君臣佐使代码 |
| 93 | `tcm_prescription_order_no` | character varying | 64 | — | — | 否 | 否 | — | 君臣佐使编码 |
| 94 | `tcm_prescription_order_name` | character varying | 128 | — | — | 否 | 否 | — | 君臣佐使名称 |
| 95 | `antibactrl_level_code` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级代码(西成) |
| 96 | `antibactrl_level_no` | character varying | 16 | — | — | 否 | 否 | — | 抗菌药物等级编码(西成) |
| 97 | `antibactrl_level_name` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级名称(西成) |
| 98 | `antibact_therapy_class_no` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物治疗应用分类编码 |
| 99 | `antibact_therapy_class_name` | character varying | 128 | — | — | 否 | 否 | — | 抗菌药物治疗应用分类名称 |
| 100 | `antibact_prev_class_no` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物预防性应用分类编码 |
| 101 | `antibact_prev_class_name` | character varying | 128 | — | — | 否 | 否 | — | 抗菌药物预防性应用分类名称 |
| 102 | `antibact_surg_prev_class_no` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物手术预防性应用分类编码 |
| 103 | `antibact_surg_prev_class_name` | character varying | 128 | — | — | 否 | 否 | — | 抗菌药物手术预防性应用分类名称 |
| 104 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 |
| 105 | `surgical_incision_level_code` | character varying | 64 | — | — | 否 | 否 | — | 切口等级代码 |
| 106 | `surgical_incision_level_no` | character varying | 64 | — | — | 否 | 否 | — | 切口等级编码-冗 |
| 107 | `surgical_incision_level_name` | character varying | 128 | — | — | 否 | 否 | — | 切口等级名称-冗 |
| 108 | `emerg_med_admin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 紧急用药标志 |
| 109 | `drug_use_reason_no` | character varying | 64 | — | — | 否 | 否 | — | 用药原因编码 |
| 110 | `drug_use_reason_name` | character varying | 128 | — | — | 否 | 否 | — | 用药原因名称 |
| 111 | `medication_order_reason` | character varying | 1024 | — | — | 否 | 否 | — | 用药理由 |
| 112 | `self_provided_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自备药标志 |
| 113 | `dispensing_recipe_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 领药处方标志 |
| 114 | `major_psychosis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重性精神病标志 |
| 115 | `ast_free_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免试标志 |
| 116 | `reserved_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基数药标志 |
| 117 | `shared_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品分药标志 |
| 118 | `self_payment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自费标志 |
| 119 | `chronic_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢病标志 |
| 120 | `paediatrics_recipe_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科处方标志(西成) |
| 121 | `infusion_recipe_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输液处方标志(西成) |
| 122 | `ast_needed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮试标志(西成) |
| 123 | `self_administration_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自理药标志 |
| 124 | `herbal_extract_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 膏方标志(草) |
| 125 | `secret_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 保密方标志(草) |
| 126 | `external_processing_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 外送标志(草) |
| 127 | `express_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 快递标志(草) |
| 128 | `wpm_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西成药处方标志 |
| 129 | `herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 草药处方标志 |
| 130 | `small_package_herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 小包装草药(中药饮片)处方标志 |
| 131 | `bulk_herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 散装草药(中药饮片)处方标志 |
| 132 | `western_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西药处方标志 |
| 133 | `pcm_processing_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药处方标志 |
| 134 | `outp_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊标志 |
| 135 | `emergency_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊标志 |
| 136 | `anes_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉药品标志 |
| 137 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志 |
| 138 | `nres_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非限制级抗菌药物标志 |
| 139 | `res_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制级抗菌药物标志 |
| 140 | `spec_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊级抗菌药物标志 |
| 141 | `ess_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物标志 |
| 142 | `injection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 注射剂标志 |
| 143 | `tcmi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药注射剂标志（中药注射剂是指批准文号为国药准字“Z”开头的注射剂） |
| 144 | `ivgtt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉用药标志（静脉滴注和静脉推注） |
| 145 | `cd_of_ivgtt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉用药集中调配标志（发药药房是静脉中心） |
| 146 | `bid_winning_of_cp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 集中采购中标标志 |
| 147 | `large_sum_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 大额处方标志 |
| 148 | `over_7days_of_use` | numeric | — | 4 | 0 | 否 | 否 | — | 超7日处方标识 |
| 149 | `mixed_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 混合处方标志 |
| 150 | `tcm_gynecolo_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医妇科处方标志 |
| 151 | `tcm_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科室处方标志 |
| 152 | `standard_application_cpm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药规范应用处方标志 |
| 153 | `long_rx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 长处方标志 |
| 154 | `ext_rx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 延伸处方标志 |
| 155 | `infusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输液处方标志 |
| 156 | `uremia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 尿毒症标志 |
| 157 | `tcm_labor_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加收代煎费标志 |
| 158 | `pediatric_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科标志 |
| 159 | `chronic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢性病标志 |
| 160 | `senile_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 老年病标志（删除） |
| 161 | `excess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超量标志 |
| 162 | `herb_order_copying_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抄方标志 |
| 163 | `drgs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DRGS标志 |
| 164 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID(门诊临床医嘱) |
| 165 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID(门诊临床医嘱) |
| 166 | `is_del` | integer | — | 32 | 0 | 否 | 是 | — | 逻辑删除(门诊临床医嘱) |
| 167 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间(门诊临床医嘱) |
| 168 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间(门诊临床医嘱) |
| 169 | `granules_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 颗粒剂标志 |
| 170 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 171 | `retail_amount` | numeric | — | 19 | 4 | 否 | 否 | 0 | 价格 |
| 172 | `recipe_no` | character varying | 64 | — | — | 否 | 否 | — | 处方编号 |
| 173 | `charge_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 收费标志 |
| 174 | `special_tcm_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 特殊中药标志 |
| 175 | `convenient_purchase_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 便捷购药标志 |
| 176 | `antitumor_drug_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 抗肿瘤药物标志 |
| 177 | `antitumor_comm_drug_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 普通使用级抗肿瘤药物标志 |
| 178 | `antitumor_restricted_drug_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 限制使用级抗肿瘤药物标志 |
| 179 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 180 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 181 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 182 | `recipe_id` | character varying | 64 | — | — | 否 | 否 | — | 处方编码 |
| 183 | `vein_flag` | integer | — | 32 | 0 | 否 | 否 | — | 静脉置管标志 |
| 184 | `septic_shock_flag` | integer | — | 32 | 0 | 否 | 否 | — | 脓毒性休克标志 |
| 185 | `infect_shock_flag` | integer | — | 32 | 0 | 否 | 否 | — | 感染性休克标志 |
| 186 | `cent_vein_flag` | integer | — | 32 | 0 | 否 | 否 | — | 中心静脉置管标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；185 列，主键 cli_order_item_id, hosp_scope_soid, sys_soid, cli_order_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
