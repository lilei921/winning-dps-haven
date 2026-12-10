# dws_mahp_main_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mahp_main_d` |
| 对象类型 | TABLE |
| 表注释 | dws_病案(mahp)_病案首页 |
| 字段数 | 347 |
| 主键 | `mahp_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `mahp_id` | character varying | 64 | — | — | 是 | 是 | — | 病案首页标识 |
| 6 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 7 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 8 | `inpat_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 住院流水号，接非6.0数据使用 |
| 9 | `mahp_archived_no` | character varying | 32 | — | — | 否 | 否 | — | 归档号 |
| 10 | `mahp_no` | character varying | 32 | — | — | 否 | 否 | — | 病案号 |
| 11 | `discharged_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 12 | `discharged_way_name` | character varying | 64 | — | — | 否 | 否 | — | 出院方式名称 |
| 13 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 14 | `gender_no` | character varying | 32 | — | — | 否 | 否 | — | 性别编码 |
| 15 | `gender_name` | character varying | 32 | — | — | 否 | 否 | — | 性别名称 |
| 16 | `age_years` | numeric | — | 19 | 0 | 否 | 否 | — | (年龄足1岁)年龄(年) |
| 17 | `age_months` | numeric | — | 10 | 2 | 否 | 否 | — | (年龄不足1周岁)年龄(月) |
| 18 | `age_days` | numeric | — | 19 | 0 | 否 | 否 | — | (年龄不足一周月)年龄(天) |
| 19 | `inpatient_count` | numeric | — | 19 | 0 | 否 | 否 | — | 住院次数 |
| 20 | `actual_inpat_days` | numeric | — | 19 | 0 | 否 | 否 | — | 实际住院天数 |
| 21 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 22 | `admitted_dept_key` | numeric | — | 8 | 0 | 否 | 否 | — | 入院科室代理键 |
| 23 | `admitted_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 入院科室编码 |
| 24 | `admitted_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 入院科室名称 |
| 25 | `admitted_ward_key` | numeric | — | 8 | 0 | 否 | 否 | — | 入院病区代理键 |
| 26 | `admitted_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病区编码 |
| 27 | `admitted_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病区名称 |
| 28 | `admitted_room_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病房编码 |
| 29 | `admitted_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 入院床位号 |
| 30 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间 |
| 31 | `discharged_dept_key` | numeric | — | 8 | 0 | 否 | 否 | — | 出院科室代理键 |
| 32 | `discharged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 出院科室编码 |
| 33 | `discharged_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 出院科室名称 |
| 34 | `discharged_ward_key` | numeric | — | 8 | 0 | 否 | 否 | — | 出院病区代理键 |
| 35 | `discharged_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病区编码 |
| 36 | `discharged_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 出院病区名称 |
| 37 | `discharged_room_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病房编码 |
| 38 | `discharged_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 出院床位号 |
| 39 | `oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术标志 |
| 40 | `day_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志 |
| 41 | `elect_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 择期手术标志 |
| 42 | `mini_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 微创手术标志 |
| 43 | `lvl3_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标志 |
| 44 | `lvl4_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标志 |
| 45 | `oper_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术并发症标志 |
| 46 | `type1_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一类手术标志 |
| 47 | `type1_oper_infct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一类手术感染标志 |
| 48 | `admitted_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 入院诊断代码 |
| 49 | `discharged_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 出院诊断代码 |
| 50 | `outp_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊诊断代码 |
| 51 | `crit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危重标志 |
| 52 | `premature_baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早产儿标志 |
| 53 | `mahp_archived_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案归档标志 |
| 54 | `mult_gestation_unnatural_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 多胎妊娠(非自然)标志 |
| 55 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡标志 |
| 56 | `home_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 家庭病床标志 |
| 57 | `plan_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划手术标志 |
| 58 | `emergency_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救标志 |
| 59 | `down_referred_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 下转标志 |
| 60 | `baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 婴儿标志 |
| 61 | `medinsur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保标志 |
| 62 | `type1_oper_inci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一类手术切口等级标志 |
| 63 | `prevent_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预防抗菌药物标志 |
| 64 | `treat_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治疗抗菌药物标志 |
| 65 | `restricted_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制类抗菌药物标志 |
| 66 | `special_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊抗菌药物使用标志 |
| 67 | `ohss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重度卵巢过度刺激综合症标志 |
| 68 | `in_hosp_infct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院内感染标志 |
| 69 | `oper_infct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术感染标志 |
| 70 | `complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 并发症标志 |
| 71 | `inp_outp_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊与出院诊断符合标志 |
| 72 | `adm_dischg_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院与出院诊断符合标志 |
| 73 | `preoper_postoper_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前与术后诊断符合标志 |
| 74 | `clc_patho_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床与病理诊断符合代码 |
| 75 | `match_down_referred_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 符合下转条件患者标志 |
| 76 | `day_oper_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术范围内手术患者标志 |
| 77 | `mat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 产妇标志 |
| 78 | `newborn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志 |
| 79 | `unexpected_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非预期标志 |
| 80 | `back0_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当日重复标志 |
| 81 | `back2_15flag` | numeric | — | 4 | 0 | 否 | 否 | — | 2到15天内重返标志 |
| 82 | `back16_31flag` | numeric | — | 4 | 0 | 否 | 否 | — | 16到31天内重返标志 |
| 83 | `back0_31flag` | numeric | — | 4 | 0 | 否 | 否 | — | 0到31日内重返标志 |
| 84 | `back7_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 7天重返标志 |
| 85 | `back15_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 15天重返标志 |
| 86 | `back30_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 30天重返标志 |
| 87 | `spec_inspctj_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本送检标志 |
| 88 | `antibiotic_combination_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物联合用药标志 |
| 89 | `tcm_product_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药产品标志 |
| 90 | `tcm_treatment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医治疗标志 |
| 91 | `perioperative_tcm_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 围手术期中医治疗标志 |
| 92 | `pmrm_consistent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 理法方药使用一致标志 |
| 93 | `icd10_low_risk_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICD10低风险病种标志 |
| 94 | `antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志 |
| 95 | `antibiotic_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物使用标志 |
| 96 | `antibiotic_inspect_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物检查符合标志 |
| 97 | `implant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物标志 |
| 98 | `implant_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物记录符合标志 |
| 99 | `rescue_record_timely_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救记录及时完成标志 |
| 100 | `archived_mrecords_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 归档病历内容完整标志 |
| 101 | `informed_consent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 知情同意书签署标志 |
| 102 | `befor_treat_clc_tnm_eva_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤治疗前临床TNM分期评估标志 |
| 103 | `tumor_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤患者标志 |
| 104 | `t1_inci_pre_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 1类切口预防抗菌药物使用标志 |
| 105 | `ectopic_pregnancy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异位妊娠标志 |
| 106 | `admitted_rec_24h_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院记录24h完成标志 |
| 107 | `oper_rec_24h_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术记录24h完成标志 |
| 108 | `discharged_rec_24h_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院记录24h完成标志 |
| 109 | `mahp_main_24h_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页24h完成标志 |
| 110 | `ct_mri_order_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT/MRI医嘱记录标志 |
| 111 | `ct_mri_rpt_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT/MRI报告单记录标志 |
| 112 | `ct_mri_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT/MRI电子病历记录标志 |
| 113 | `patho_ch_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理检查记录符合标志 |
| 114 | `patho_ck_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理检查标志 |
| 115 | `bacterial_culture_ck_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查标志 |
| 116 | `bacterial_culture_ck_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查符合标志 |
| 117 | `physician_ward_round_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医师查房标志 |
| 118 | `admitte_60min_cmpl_ris_lis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院60分钟内完成检验检查标志 |
| 119 | `aft_diag_60min_impl_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 明确诊断60分钟内实施药物治疗标志 |
| 120 | `aft_diag_30min_impl_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 明确诊断30分钟内实施手术标志 |
| 121 | `nrds_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿呼吸窘迫综合征标志 |
| 122 | `nrd_srt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿呼吸窘迫表面活性物质替代治疗标志 |
| 123 | `nas_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿呼吸窘迫气漏标志 |
| 124 | `nrd_da_open_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿呼吸窘迫动脉导管开放标志 |
| 125 | `nrd_cld_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿呼吸窘迫慢性肺部疾病标志 |
| 126 | `cap_child_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 社区获得性肺炎儿童标志 |
| 127 | `cap_patho_detect_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 社区获得性肺炎病原学检测标志 |
| 128 | `antibiotic_treat_4h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 4小时内接收抗菌药物治疗标志 |
| 129 | `aft_inhosp_abg_ana_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院24小时内吸氧气之前做动脉血气分析检查标志 |
| 130 | `aft_inhosp_cmpl_eva_60min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院60分钟内完成病情评估标志 |
| 131 | `intravenous_injection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉注射标志 |
| 132 | `tcm_intravenous_injection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药静脉注射标志 |
| 133 | `ppi_intravenous_injection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质子泵抑制药注射剂静脉标志 |
| 134 | `clin_pthwy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径标志 |
| 135 | `clin_pthwy_mutation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径变异标志 |
| 136 | `clin_pthwy_quit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径退出标志 |
| 137 | `clin_pthwy_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径完成标志 |
| 138 | `clin_pthwy_accord_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径符合标志 |
| 139 | `cure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治愈标志 |
| 140 | `turnaround_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 好转标志 |
| 141 | `auto_discharged_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自动出院标志 |
| 142 | `oper_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术死亡标志 |
| 143 | `observe_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 留观标志 |
| 144 | `common_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 常见并发症标志 |
| 145 | `important_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点患者标志 |
| 146 | `hospital_soid` | character varying | 32 | — | — | 否 | 是 | — | 医院SOID |
| 147 | `vaginal_delivery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阴道分娩标志 |
| 148 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 149 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 150 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 151 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 152 | `cesarean_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 剖宫产标志 |
| 153 | `mahp_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 病案例数 |
| 154 | `total_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 总费用 |
| 155 | `co_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 自付金额 |
| 156 | `self_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 自费金额 |
| 157 | `other_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 其他支付 |
| 158 | `medsvc_general_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 一般医疗服务费 |
| 159 | `medsvc_tcm_difftreat_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证论治费 |
| 160 | `medsvc_tcm_difftreat_cons_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证论治会诊费 |
| 161 | `medsvc_general_treatoper_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 一般治疗操作费 |
| 162 | `medsvc_nursing_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 护理费 |
| 163 | `medsvc_other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 综合医疗服务类其他费用 |
| 164 | `pathology_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 病理诊断费 |
| 165 | `laboratory_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 实验室诊断费 |
| 166 | `imaging_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 影像学诊断费 |
| 167 | `clinical_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 临床诊断项目费 |
| 168 | `none_oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 非手术治疗项目费 |
| 169 | `clinical_physical_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 临床物理治疗费 |
| 170 | `oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术治疗费 |
| 171 | `anaesthesia_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 麻醉费 |
| 172 | `operation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术费 |
| 173 | `rehabilitation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 康复费 |
| 174 | `tcm_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医诊断费 |
| 175 | `tcm_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医治疗费 |
| 176 | `tcm_external_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医外治费 |
| 177 | `tcm_bone_injury_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医骨伤费 |
| 178 | `tcm_acup_moxi_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医针刺与灸法费 |
| 179 | `tcm_massage_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医推拿治疗费 |
| 180 | `tcm_anorectal_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医肛肠治疗费 |
| 181 | `tcm_special_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医特殊治疗费 |
| 182 | `tcm_other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医其他费 |
| 183 | `tcm_special_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医中药特殊调配加工费 |
| 184 | `tcm_diff_diet_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证施膳费 |
| 185 | `western_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 西药费 |
| 186 | `antibiotics_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 抗菌药物费 |
| 187 | `tcm_patent_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中成药费 |
| 188 | `tcm_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中药制剂费 |
| 189 | `tcm_herbal_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中草药费 |
| 190 | `blood_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 血费 |
| 191 | `albumin_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 白蛋白类制品费 |
| 192 | `globulin_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 球蛋白制品费 |
| 193 | `coagulation_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 凝血因子类制品费 |
| 194 | `cell_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 细胞因子类制品费 |
| 195 | `examination_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查用一次性医用材料费 |
| 196 | `treatment_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 治疗用一次性医用材料费 |
| 197 | `operation_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术用一次性医用材料费 |
| 198 | `other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 其他费 |
| 199 | `bed_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 床位费 |
| 200 | `tcm_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中药费 |
| 201 | `radiation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 放射费 |
| 202 | `laboratory_test_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 化验费 |
| 203 | `oxygen_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 输氧费 |
| 204 | `diag_treat_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 诊疗费 |
| 205 | `midwifery_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 接生费 |
| 206 | `examination_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查费 |
| 207 | `infant_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 婴儿费 |
| 208 | `bedside_accompany_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 陪床费 |
| 209 | `implant_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 种植体费 |
| 210 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术代理键(主手术) |
| 211 | `oper_no` | character varying | 64 | — | — | 否 | 否 | — | 手术编码(主手术) |
| 212 | `oper_name` | character varying | 256 | — | — | 否 | 否 | — | 手术名称(主手术) |
| 213 | `hemodialysis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液透析标志 |
| 214 | `replantation_amput_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 再植和截肢标志 |
| 215 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 姓名 |
| 216 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 217 | `nation_name` | character varying | 64 | — | — | 否 | 否 | — | 民族名称 |
| 218 | `nationality_name` | character varying | 64 | — | — | 否 | 否 | — | 国籍名称 |
| 219 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件类别编码 |
| 220 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件号码 |
| 221 | `company_name` | character varying | 64 | — | — | 否 | 否 | — | 工作单位 |
| 222 | `home_address_name` | character varying | 128 | — | — | 否 | 否 | — | 家庭住址 |
| 223 | `contact_name` | character varying | 64 | — | — | 否 | 否 | — | 联系人 |
| 224 | `contact_idcardno` | character varying | 64 | — | — | 否 | 否 | — | 联系人身份证号码 |
| 225 | `phone` | character varying | 64 | — | — | 否 | 否 | — | 联系方式 |
| 226 | `fromhighriskarer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否来自中高风险地区 |
| 227 | `highriskarerhis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否有中高风险地区旅行史 |
| 228 | `highriskarer_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否有中高风险地区流行病学史 |
| 229 | `nuclein_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否作核酸检测 |
| 230 | `nuclein_result` | numeric | — | 4 | 0 | 否 | 否 | — | 核酸结果 |
| 231 | `nuclein_reason` | character varying | 64 | — | — | 否 | 否 | — | 没有作核酸检测的原因 |
| 232 | `oper_rpt_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术报告单记录标志 |
| 233 | `oper_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术电子病历记录标志 |
| 234 | `bacterial_order_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查医嘱记录标志 |
| 235 | `bacterial_rpt_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查报告单记录标志 |
| 236 | `bacterial_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查电子病历记录标志 |
| 237 | `antibiotic_order_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物使用医嘱记录标志 |
| 238 | `antibiotic_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物使用电子病历记录标志 |
| 239 | `malignant_tumor_order_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 恶性肿瘤化学治疗医嘱记录标志 |
| 240 | `malignant_tumor_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 恶性肿瘤化学治疗电子病历记录标志 |
| 241 | `malignant_tumor_radiate_order_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 恶性肿瘤放疗医嘱记录标志 |
| 242 | `malignant_tumor_radiate_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 恶性肿瘤放疗电子病历记录标志 |
| 243 | `oper_rec_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术相关记录完整标志 |
| 244 | `clc_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用血相关记录符合标志 |
| 245 | `clc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用血标志 |
| 246 | `physician_ward_round_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医师查房记录完整标志 |
| 247 | `mahp_archived_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 病案归档时间 |
| 248 | `primary_diagnosis_rec_cor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页中主要诊断填写正确标志 |
| 249 | `primary_diagnosis_code_cor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页中主要诊断编码正确标志 |
| 250 | `primary_operation_rec_cor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页中主要手术填写正确标志 |
| 251 | `primary_operation_code_cor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页中主要手术编码正确标志 |
| 252 | `unreasonable_copy_record_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出现不合理复制病历内容标志 |
| 253 | `informed_consent_standard_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 规范签署知情同意书标志 |
| 254 | `grade_a_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲级出院患者标志 |
| 255 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 256 | `unplanned_back0_31flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划内0-31天再入院标志 |
| 257 | `planned_back0_31flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划内0-31天再入院标志 |
| 258 | `enter_channel_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院途径代理键 |
| 259 | `enter_channel_no` | character varying | 32 | — | — | 否 | 否 | — | 入院途径编码 |
| 260 | `enter_channel_name` | character varying | 64 | — | — | 否 | 否 | — | 入院途径名称 |
| 261 | `pre_oper_inhosp_days` | numeric | — | 19 | 0 | 否 | 否 | — | 术前住院天数 |
| 262 | `discharged_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 出院诊断名称 |
| 263 | `discharged_way_no` | character varying | 32 | — | — | 否 | 否 | — | 出院方式编码 |
| 264 | `oper_patho_emr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术记录、病理检查报告单、病程记录相对应的住院患者病历标志 |
| 265 | `premium_care_days` | numeric | — | 9 | 0 | 否 | 否 | — | 特级护理天数 |
| 266 | `first_grade_care_days` | numeric | — | 9 | 0 | 否 | 否 | — | 一级护理天数 |
| 267 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区标识 |
| 268 | `inhosp_diag_vte_flag` | integer | — | 32 | 0 | 否 | 否 | 0 | 院内确诊VTE标志 |
| 269 | `unplanned_back0_1flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划内0-1天再入院标志 |
| 270 | `unplanned_back0_15flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划内0-15天再入院标志 |
| 271 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 272 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 273 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 274 | `second_grade_care_days` | numeric | — | 19 | 0 | 否 | 否 | — | 二级护理天数 |
| 275 | `third_grade_care_days` | numeric | — | 19 | 0 | 否 | 否 | — | 三级护理天数 |
| 276 | `flu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 流行性感冒标志 |
| 277 | `influ_virus_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗流感病毒药物标志 |
| 278 | `influ_positive_pathology_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 流感病原学诊断阳性标志 |
| 279 | `reporttime_less_drugtime_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验报告时间＜药品医嘱时间标志 |
| 280 | `vte_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受VTE风险评估的患者标记 |
| 281 | `five_viruses_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸道病毒五项+肺炎支援体IgM阳性标志 |
| 282 | `vte_mh_risk_ass_discharge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE风险评估为中高危标志 |
| 283 | `adm_dischg_diag_contrast_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院患者入院与出院诊断对照标志 |
| 284 | `flu_critical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 流行性感冒（重症）标志 |
| 285 | `infect_diar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性腹泻标志 |
| 286 | `lis_positive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验结果中血培养、粪便培养、粪便镜检、细菌、诊断、病毒、寄生虫任意一项阳性标志 |
| 287 | `ors_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用口服补液盐（ORS）治疗标志 |
| 288 | `fluid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 补液治疗标志 |
| 289 | `hcv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 丙型肝炎标志 |
| 290 | `first_hcv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次检出HCV抗体标志 |
| 291 | `hcv_positive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | HCV抗体阳性标志 |
| 292 | `anti_virus_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行抗病毒治疗标志 |
| 293 | `implant_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物手术标志 |
| 294 | `transplantation_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 移植手术标志 |
| 295 | `clinic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药标志 |
| 296 | `outp_referral_inp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊转住院标志 |
| 297 | `gyn_ca_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 妇科肿瘤患者标志 |
| 298 | `cca_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 宫颈癌患者标志 |
| 299 | `blood400up_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 输血超400ml患者标志 |
| 300 | `bc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌患者标志 |
| 301 | `lc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 肺癌患者标志 |
| 302 | `hcc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 肝细胞癌患者标志 |
| 303 | `icc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 肝内胆管癌患者标志 |
| 304 | `cc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 宫颈癌患者标志 |
| 305 | `gc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 胃癌患者标志 |
| 306 | `crc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 直肠癌患者标志 |
| 307 | `ec_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 食管癌患者标志 |
| 308 | `egjc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 食管胃交界部癌患者标志 |
| 309 | `tc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 甲状腺癌患者标志 |
| 310 | `pc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 前列腺癌患者标志 |
| 311 | `rcc_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 肾癌患者标志 |
| 312 | `bld_tran_pat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 输血患者标志 |
| 313 | `al_compl_flag` | numeric | — | 19 | 0 | 否 | 否 | — | C级吻合口瘘并发症发生标志 |
| 314 | `mahp_status_no` | character varying | 64 | — | — | 否 | 否 | — | 病案归档状态 |
| 315 | `adm_septic_shock_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院脓毒性休克标志 |
| 316 | `blood_culture_1hour_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 1小时内血培养标志 |
| 317 | `antibiotic_use_1hour_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 1小时内应用抗菌药物标志 |
| 318 | `resp_cardiac_arrest_cpr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院呼吸心脏骤停患儿行心肺复苏术标志 |
| 319 | `pediatric_rosc_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院患儿ROSC成功标志 |
| 320 | `radio_image_diag_conform_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射影像内诊断与病理或临床诊断符合标志 |
| 321 | `radio_image_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射影像诊断有对应病理或临床诊断标志 |
| 322 | `lvl4_multidisciplinary_discuss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级多学科讨论标志 |
| 323 | `septic_infect_diag_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 诊断录入时间(脓毒性休克”或“感染性休克”) |
| 324 | `infect_shock_flag` | integer | — | 32 | 0 | 否 | 否 | — | 感染性休克标志 |
| 325 | `payment_method_code` | character varying | 64 | — | — | 否 | 否 | — | 付款方式代码 |
| 326 | `payment_method_no` | character varying | 64 | — | — | 否 | 否 | — | 付款方式编码 |
| 327 | `payment_method_name` | character varying | 64 | — | — | 否 | 否 | — | 付款方式名称 |
| 328 | `age` | character varying | 64 | — | — | 否 | 否 | — | 年龄 |
| 329 | `is_rescued_no_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救24小时内没死亡 |
| 330 | `is_rescued_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救标记 |
| 331 | `unplanned_reoperation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划再次手术标识 |
| 332 | `same_disease_last_current_adm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 上一次住院与本次住院是否因同一疾病 |
| 333 | `pre_inp_time_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 距上一次住本院的时间当天或者2-15天的患者标识 |
| 334 | `difficult_case_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 对非计划再次住院/手术患者进行疑难病例讨论的标识 |
| 335 | `is_surg_cplx_case_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 对非计划再次住院/手术患者进行疑难病例讨论并将讨论结论记入病历的标识 |
| 336 | `emg_consult_timely_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急会诊及时到位标志 |
| 337 | `emg_consult_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急会诊标志 |
| 338 | `emg_consult_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急会诊有效标志 |
| 339 | `reg_consult_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通会诊标志 |
| 340 | `reg_consult_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通会诊及时到位标志 |
| 341 | `reg_consult_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通会诊有效标志 |
| 342 | `is_emr_death_dir_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡病例科主任参与标志 |
| 343 | `death_cas_disc_d5_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 5个工作日内完成死亡病例讨论标志 |
| 344 | `death_record_discuss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡病历讨论标志 |
| 345 | `preop_discuss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前讨论标志 |
| 346 | `nursing_g0_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特级护理标志 |
| 347 | `nursing_g1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | Ⅰ级护理标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；347 列，主键 mahp_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
