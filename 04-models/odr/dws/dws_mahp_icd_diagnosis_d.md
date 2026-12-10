# dws_mahp_icd_diagnosis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mahp_icd_diagnosis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_病案(mahp)_病案诊断信息 |
| 字段数 | 128 |
| 主键 | `hosp_scope_soid`, `mahp_icd_diag_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID |
| 6 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 7 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 10 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 11 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 12 | `admitted_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编码 |
| 13 | `admitted_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 入院科室名称 |
| 14 | `admitted_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病区代理键 |
| 15 | `admitted_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 入院病区编码 |
| 16 | `admitted_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病区名称 |
| 17 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间 |
| 18 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 19 | `discharged_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 20 | `discharged_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 出院科室名称 |
| 21 | `discharged_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院病区代理键 |
| 22 | `discharged_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 出院病区编码 |
| 23 | `discharged_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 出院病区名称 |
| 24 | `diag_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断类型 1门急诊诊断 2入院诊断 3损伤中毒 4病理诊断 待定？ |
| 25 | `diag_type_no` | character varying | 32 | — | — | 否 | 否 | — | 诊断类型编码 |
| 26 | `diag_type_name` | character varying | 64 | — | — | 否 | 否 | — | 诊断类型名称 |
| 27 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断代码代理键 |
| 28 | `diag_no` | character varying | 32 | — | — | 否 | 否 | — | 诊断编码 |
| 29 | `diag_name` | character varying | 64 | — | — | 否 | 否 | — | 诊断名称 |
| 30 | `doctor_diagnosis_desc` | character varying | 2000 | — | — | 否 | 否 | — | 医生诊断描述 |
| 31 | `additional_icd_key` | numeric | — | 19 | 0 | 否 | 否 | — | 附页诊断代码代理键 |
| 32 | `additional_icd_no` | character varying | 32 | — | — | 否 | 否 | — | 附页诊断编码 |
| 33 | `additional_icd_name` | character varying | 64 | — | — | 否 | 否 | — | 附页诊断名称 |
| 34 | `admission_condition_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病情代码代理键 |
| 35 | `admission_condition_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病情编码 |
| 36 | `admission_condition_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病情名称 |
| 37 | `discharge_condition_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院病情代码代理键 |
| 38 | `discharge_condition_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病情编码 |
| 39 | `discharge_condition_name` | character varying | 64 | — | — | 否 | 否 | — | 出院病情名称 |
| 40 | `diagnosis_evidence_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断依据代码代理键 |
| 41 | `diagnosis_evidence_no` | character varying | 32 | — | — | 否 | 否 | — | 诊断依据编码 |
| 42 | `diagnosis_evidence_name` | character varying | 64 | — | — | 否 | 否 | — | 诊断依据名称 |
| 43 | `pathology_no` | character varying | 64 | — | — | 否 | 否 | — | 病理号 |
| 44 | `pathology_diagnosis_desc` | character varying | 2000 | — | — | 否 | 否 | — | 病理诊断描述 |
| 45 | `seq_no` | integer | — | 32 | 0 | 否 | 否 | — | 排序序号 |
| 46 | `lung_infection_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺部感染并发症标志 |
| 47 | `artificial_airway_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工气道脱出并发症标志 |
| 48 | `open_wound_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 伤口裂开并发症标志 |
| 49 | `pneumothorax_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医源性气胸 |
| 50 | `pulmonary_embolism_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺栓塞 |
| 51 | `deep_vein_thrombosis_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 深静脉血栓 |
| 52 | `bleeding_hematoma_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出血或者血肿 |
| 53 | `hip_fracture_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 髋关节骨折 |
| 54 | `metabolic_disorder_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 代谢生理紊乱 |
| 55 | `respiratory_failure_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸衰竭 |
| 56 | `septicemia_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 败血症 |
| 57 | `birth_injury_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 产伤 |
| 58 | `sudden_death_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 猝死 |
| 59 | `anesthesia_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉并发症 |
| 60 | `pneumonia_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺炎 |
| 61 | `shock_cardiac_arrest_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 休克/心脏骤停 |
| 62 | `digestive_bleeding_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化道出血/急性溃疡 |
| 63 | `fracture_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 骨折 |
| 64 | `other_surgical_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他手术或操作后并发症 |
| 65 | `new_birth_injury_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿产伤 |
| 66 | `vaginal_delivery_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阴道分娩产妇产程和分娩并发症 |
| 67 | `cesarean_delivery_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 剖宫产分娩产妇产程和分娩并发症 |
| 68 | `stage2_press_injury_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 2期及以上院内压力性损伤 |
| 69 | `infusion_reaction_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输注反应发生 |
| 70 | `blood_transfusion_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血反应发生 |
| 71 | `falls_hip_fractures_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院患者医院内跌倒/坠床所致髋部骨折 |
| 72 | `ventilator_pneumonia_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院ICU患者呼吸机相关性肺炎 |
| 73 | `vascular_catheter_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院ICU患者血管导管相关性感染 |
| 74 | `urinary_catheter_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院ICU患者导尿管相关性尿路感染 |
| 75 | `systemic_antibiotics_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-全身性抗菌药物的有害效应 |
| 76 | `hypoglycemic_drugs_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-降血糖药物的有害效应 |
| 77 | `antineoplastic_drugs_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-抗肿瘤药物的有害效应 |
| 78 | `anticoagulants_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-抗凝剂的有害效应 |
| 79 | `ana_antipyretic_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-镇痛药和解热药的有害效应 |
| 80 | `cardiovascular_drug_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-心血管系统用药的有害效应 |
| 81 | `xray_contrast_media_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应（不良事件）-.X 线造影剂及其他诊断性制剂的有害效应 |
| 82 | `hemodialysis_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液透析所致并发症发生 |
| 83 | `post_oper_pe_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后肺栓塞 |
| 84 | `post_oper_dvt_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后深静脉血栓 |
| 85 | `post_oper_septicemia_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后败血症 |
| 86 | `post_oper_bh_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后出血或血肿 |
| 87 | `post_oper_opwound_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术伤口裂开 |
| 88 | `post_oper_sdeath_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后猝死 |
| 89 | `post_oper_rfailure_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后呼吸衰竭 |
| 90 | `post_oper_mdisorder_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者手术后生理/代谢紊乱 |
| 91 | `oper_foreign_left_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术过程中异物遗留 |
| 92 | `oper_infections_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 与手术/操作相关感染 |
| 93 | `oper_anesthesia_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者麻醉并发症 |
| 94 | `oper_lung_infect_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者肺部感染与肺机能不全 |
| 95 | `oper_puncture_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术意外穿刺伤或撕裂伤 |
| 96 | `post_oper_kf_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术后急性肾衰竭 |
| 97 | `post_oper_so_digest_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-消化 |
| 98 | `post_oper_so_cycle_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-循环 |
| 99 | `post_oper_so_nerve_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-神经 |
| 100 | `post_oper_so_eye_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-眼和附器 |
| 101 | `post_oper_so_ear_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-耳和乳突 |
| 102 | `post_oper_so_muscle_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-肌肉骨骼 |
| 103 | `post_oper_so_urogen_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-泌尿生殖 |
| 104 | `post_oper_so_oralca_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 各系统/器官术后并发症-口腔 |
| 105 | `implants_heart_blood_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物的并发症（不包括脓毒症）--心脏和血管 |
| 106 | `implants_urogen_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物的并发症（不包括脓毒症）--泌尿生殖道 |
| 107 | `implants_orthopedics_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物的并发症（不包括脓毒症）--骨科 |
| 108 | `implants_other_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物的并发症（不包括脓毒症）--其他 |
| 109 | `transplant_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 移植的并发症 |
| 110 | `replantation_amput_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 再植和截肢的并发症 |
| 111 | `interventional_other_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 介入操作与手术后患者其他并发症 |
| 112 | `doctor_diagnosis_str` | character varying | 128 | — | — | 否 | 否 | — | 医生诊断编码 |
| 113 | `mahp_icd_diag_id` | character varying | 64 | — | — | 是 | 是 | — | 病案诊断标识 |
| 114 | `mahp_id` | character varying | 64 | — | — | 否 | 是 | — | 病案首页标识 |
| 115 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 116 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 117 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 118 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 119 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 120 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 121 | `pte_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性肺血栓栓塞症标志 |
| 122 | `copd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢阻肺急性加重标志 |
| 123 | `cap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 社区获得性肺炎标志 |
| 124 | `rectal_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 直肠损伤标志 |
| 125 | `identified_within_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后48小时内准确识别标志 |
| 126 | `flap_vascular_crisis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮瓣血管危象标志 |
| 127 | `early_folliculitis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期毛囊炎标志 |
| 128 | `mahp_status_no` | character varying | 64 | — | — | 否 | 否 | — | 病案归档状态 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；128 列，主键 hosp_scope_soid, mahp_icd_diag_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
