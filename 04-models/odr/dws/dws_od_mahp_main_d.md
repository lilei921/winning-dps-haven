# dws_od_mahp_main_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_mahp_main_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_病案首页主表 |
| 字段数 | 114 |
| 主键 | `mahp_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying | 64 | — | — | 是 | 是 | — | 病案首页标识；数据库主键；粒度：一行一份病案首页 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一份病案首页 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一份病案首页 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期；数据库实际字段 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 15 | `age_days` | numeric | — | 19 | 0 | 否 | 否 | — | (年龄不足一周月)年龄(天)；数据库实际字段 |
| 16 | `actual_inpat_days` | numeric | — | 19 | 0 | 否 | 否 | — | 实际住院天数；数据库实际字段 |
| 17 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键；数据库实际字段 |
| 18 | `admitted_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 入院科室编码；数据库实际字段 |
| 19 | `admitted_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 入院科室名称；数据库实际字段 |
| 20 | `admitted_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病区代理键；数据库实际字段 |
| 21 | `admitted_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病区编码；数据库实际字段 |
| 22 | `admitted_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病区名称；数据库实际字段 |
| 23 | `admitted_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 入院床位号；数据库实际字段 |
| 24 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间；数据库实际字段 |
| 25 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键；数据库实际字段 |
| 26 | `discharged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 出院科室编码；数据库实际字段 |
| 27 | `discharged_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 出院科室名称；数据库实际字段 |
| 28 | `discharged_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院病区代理键；数据库实际字段 |
| 29 | `discharged_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病区编码；数据库实际字段 |
| 30 | `discharged_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 出院病区名称；数据库实际字段 |
| 31 | `discharged_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 出院床位号；数据库实际字段 |
| 32 | `day_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志；1:是,0:否 |
| 33 | `admitted_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 入院诊断代码；数据库实际字段 |
| 34 | `discharged_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 出院诊断代码；数据库实际字段 |
| 35 | `outp_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊诊断代码；数据库实际字段 |
| 36 | `home_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 家庭病床标志；1:是,0:否 |
| 37 | `inp_outp_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊与出院诊断符合标志；1:是,0:否 |
| 38 | `adm_dischg_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院与出院诊断符合标志；1:是,0:否 |
| 39 | `preoper_postoper_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前与术后诊断符合标志；1:是,0:否 |
| 40 | `clc_patho_diag_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床与病理诊断符合代码；1:是,0:否 |
| 41 | `day_oper_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术范围内手术患者标志；1:是,0:否 |
| 42 | `physician_ward_round_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医师查房标志；1:是,0:否 |
| 43 | `aft_diag_60min_impl_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 明确诊断60分钟内实施药物治疗标志；1:是,0:否 |
| 44 | `aft_diag_30min_impl_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 明确诊断30分钟内实施手术标志；1:是,0:否 |
| 45 | `total_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 总费用；数据库实际字段 |
| 46 | `co_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 自付金额；数据库实际字段 |
| 47 | `self_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 自费金额；数据库实际字段 |
| 48 | `other_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 其他支付；数据库实际字段 |
| 49 | `medsvc_general_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 一般医疗服务费；数据库实际字段 |
| 50 | `medsvc_tcm_difftreat_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医辨证论治费；数据库实际字段 |
| 51 | `medsvc_tcm_difftreat_cons_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医辨证论治会诊费；数据库实际字段 |
| 52 | `medsvc_general_treatoper_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 一般治疗操作费；数据库实际字段 |
| 53 | `medsvc_nursing_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 护理费；数据库实际字段 |
| 54 | `medsvc_other_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 综合医疗服务类其他费用；数据库实际字段 |
| 55 | `pathology_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 病理诊断费；数据库实际字段 |
| 56 | `laboratory_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 实验室诊断费；数据库实际字段 |
| 57 | `imaging_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 影像学诊断费；数据库实际字段 |
| 58 | `clinical_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 临床诊断项目费；数据库实际字段 |
| 59 | `none_oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 非手术治疗项目费；数据库实际字段 |
| 60 | `clinical_physical_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 临床物理治疗费；数据库实际字段 |
| 61 | `oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 手术治疗费；数据库实际字段 |
| 62 | `anaesthesia_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 麻醉费；数据库实际字段 |
| 63 | `operation_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 手术费；数据库实际字段 |
| 64 | `rehabilitation_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 康复费；数据库实际字段 |
| 65 | `tcm_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医诊断费；数据库实际字段 |
| 66 | `tcm_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医治疗费；数据库实际字段 |
| 67 | `tcm_external_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医外治费；数据库实际字段 |
| 68 | `tcm_bone_injury_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医骨伤费；数据库实际字段 |
| 69 | `tcm_acup_moxi_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医针刺与灸法费；数据库实际字段 |
| 70 | `tcm_massage_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医推拿治疗费；数据库实际字段 |
| 71 | `tcm_anorectal_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医肛肠治疗费；数据库实际字段 |
| 72 | `tcm_special_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医特殊治疗费；数据库实际字段 |
| 73 | `tcm_other_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医其他费；数据库实际字段 |
| 74 | `tcm_special_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医中药特殊调配加工费；数据库实际字段 |
| 75 | `tcm_diff_diet_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中医辨证施膳费；数据库实际字段 |
| 76 | `western_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 西药费；数据库实际字段 |
| 77 | `antibiotics_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 抗菌药物费；数据库实际字段 |
| 78 | `tcm_patent_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中成药费；数据库实际字段 |
| 79 | `tcm_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中药制剂费；数据库实际字段 |
| 80 | `tcm_herbal_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中草药费；数据库实际字段 |
| 81 | `blood_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 血费；数据库实际字段 |
| 82 | `albumin_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 白蛋白类制品费；数据库实际字段 |
| 83 | `globulin_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 球蛋白制品费；数据库实际字段 |
| 84 | `coagulation_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 凝血因子类制品费；数据库实际字段 |
| 85 | `cell_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 细胞因子类制品费；数据库实际字段 |
| 86 | `examination_material_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 检查用一次性医用材料费；数据库实际字段 |
| 87 | `treatment_material_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 治疗用一次性医用材料费；数据库实际字段 |
| 88 | `operation_material_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 手术用一次性医用材料费；数据库实际字段 |
| 89 | `other_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 其他费；数据库实际字段 |
| 90 | `bed_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 床位费；数据库实际字段 |
| 91 | `tcm_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 中药费；数据库实际字段 |
| 92 | `radiation_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 放射费；数据库实际字段 |
| 93 | `laboratory_test_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 化验费；数据库实际字段 |
| 94 | `oxygen_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 输氧费；数据库实际字段 |
| 95 | `diag_treat_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 诊疗费；数据库实际字段 |
| 96 | `midwifery_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 接生费；数据库实际字段 |
| 97 | `examination_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 检查费；数据库实际字段 |
| 98 | `infant_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 婴儿费；数据库实际字段 |
| 99 | `bedside_accompany_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 陪床费；数据库实际字段 |
| 100 | `implant_cost` | numeric | — | 19 | 4 | 否 | 否 | — | 种植体费；数据库实际字段 |
| 101 | `physician_ward_round_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医师查房记录完整标志；1:是,0:否 |
| 102 | `primary_diagnosis_rec_cor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页中主要诊断填写正确标志；1:是,0:否 |
| 103 | `primary_diagnosis_code_cor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页中主要诊断编码正确标志；1:是,0:否 |
| 104 | `pre_oper_inhosp_days` | numeric | — | 19 | 0 | 否 | 否 | — | 术前住院天数；数据库实际字段 |
| 105 | `discharged_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 出院诊断名称；数据库实际字段 |
| 106 | `premium_care_days` | numeric | — | 9 | 0 | 否 | 否 | — | 特级护理天数；数据库实际字段 |
| 107 | `first_grade_care_days` | numeric | — | 9 | 0 | 否 | 否 | — | 一级护理天数；数据库实际字段 |
| 108 | `inhosp_diag_vte_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院内确诊VTE标志；1:是,0:否 |
| 109 | `second_grade_care_days` | numeric | — | 19 | 0 | 否 | 否 | — | 二级护理天数；数据库实际字段 |
| 110 | `third_grade_care_days` | numeric | — | 19 | 0 | 否 | 否 | — | 三级护理天数；数据库实际字段 |
| 111 | `adm_dischg_diag_contrast_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院患者入院与出院诊断对照标志；1:是,0:否 |
| 112 | `radio_image_diag_conform_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射影像内诊断与病理或临床诊断符合标志；1:是,0:否 |
| 113 | `radio_image_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射影像诊断有对应病理或临床诊断标志；1:是,0:否 |
| 114 | `septic_infect_diag_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 诊断录入时间(脓毒性休克”或“感染性休克”)；数据库实际字段 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；114 列，主键 mahp_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
