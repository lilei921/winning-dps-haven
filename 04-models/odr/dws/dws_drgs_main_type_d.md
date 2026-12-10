# dws_drgs_main_type_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_drgs_main_type_d` |
| 对象类型 | TABLE |
| 表注释 | dws_诊断相关分组(drgs)_drgs首页分类信息 |
| 字段数 | 123 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `drgs_main_type_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `drg_grouped_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DRG入组标志 |
| 2 | `drg_lowrisk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DRG低风险组标志 |
| 3 | `drg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DRG入组出院标志 |
| 4 | `drg_value` | numeric | — | 18 | 4 | 否 | 否 | — | DRG入组病例出院占床日值 |
| 5 | `drg_lowrisk_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DRGs低风险组住院患者死亡标志 |
| 6 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 8 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 9 | `mahp_no` | character varying | 32 | — | — | 否 | 否 | — | 病案号 |
| 10 | `mahp_id` | character varying | 64 | — | — | 否 | 否 | — | 病案首页标识 |
| 11 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 13 | `discharged_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代码 |
| 14 | `discharged_way_no` | character varying | 32 | — | — | 否 | 否 | — | 出院方式编码 |
| 15 | `discharged_way_name` | character varying | 64 | — | — | 否 | 否 | — | 出院方式名称 |
| 16 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 17 | `gender_no` | character varying | 32 | — | — | 否 | 否 | — | 性别编码 |
| 18 | `gender_name` | character varying | 32 | — | — | 否 | 否 | — | 性别名称 |
| 19 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 20 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 21 | `admitted_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 入院科室编码 |
| 22 | `admitted_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 入院科室名称 |
| 23 | `admitted_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病区代理键 |
| 24 | `admitted_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病区编码 |
| 25 | `admitted_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病区名称 |
| 26 | `admitted_room_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病房编码 |
| 27 | `admitted_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 入院床位号 |
| 28 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间 |
| 29 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 30 | `discharged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 出院科室编码 |
| 31 | `discharged_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 出院科室名称 |
| 32 | `discharged_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院病区代理键 |
| 33 | `discharged_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病区编码 |
| 34 | `discharged_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 出院病区名称 |
| 35 | `discharged_room_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病房编码 |
| 36 | `discharged_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 出院床位号 |
| 37 | `admitted_diag_no` | character varying | 128 | — | — | 否 | 否 | — | 入院诊断代码 |
| 38 | `admitted_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 入院诊断名称 |
| 39 | `discharged_diag_no` | character varying | 128 | — | — | 否 | 否 | — | 出院诊断代码 |
| 40 | `discharged_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 出院诊断名称 |
| 41 | `outp_diag_no` | character varying | 128 | — | — | 否 | 否 | — | 门诊诊断代码 |
| 42 | `outp_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 门诊诊断名称 |
| 43 | `drgs_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | drgs分类代理健 |
| 44 | `drgs_type_no` | character varying | 64 | — | — | 否 | 否 | — | drgs分类代码 |
| 45 | `drgs_type_name` | character varying | 256 | — | — | 否 | 否 | — | drgs分类名称 |
| 46 | `weight` | character varying | 64 | — | — | 否 | 否 | — | 权重 |
| 47 | `risk_assess_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 风险评估等级代理健 |
| 48 | `risk_assess_level_code` | character varying | 64 | — | — | 否 | 否 | — | 风险评估等级 |
| 49 | `risk_assess_level_name` | character varying | 64 | — | — | 否 | 否 | — | 风险评估等级名称 |
| 50 | `inp_day_count` | numeric | — | 5 | 1 | 否 | 否 | — | 住院天数 |
| 51 | `inp_total_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 住院总费用 |
| 52 | `co_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 自付金额 |
| 53 | `self_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 自费金额 |
| 54 | `other_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 其他支付 |
| 55 | `medsvc_general_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 一般医疗服务费 |
| 56 | `medsvc_tcm_difftreat_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证论治费 |
| 57 | `medsvc_tcm_difftreat_cons_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证论治会诊费 |
| 58 | `medsvc_general_treatoper_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 一般治疗操作费 |
| 59 | `medsvc_nursing_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 护理费 |
| 60 | `medsvc_other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 综合医疗服务类其他费用 |
| 61 | `pathology_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 病理诊断费 |
| 62 | `laboratory_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 实验室诊断费 |
| 63 | `imaging_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 影像学诊断费 |
| 64 | `clinical_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 临床诊断项目费 |
| 65 | `none_oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 非手术治疗项目费 |
| 66 | `clinical_physical_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 临床物理治疗费 |
| 67 | `oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术治疗费 |
| 68 | `anaesthesia_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 麻醉费 |
| 69 | `operation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术费 |
| 70 | `rehabilitation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 康复费 |
| 71 | `tcm_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医诊断费 |
| 72 | `tcm_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医治疗费 |
| 73 | `tcm_external_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医外治费 |
| 74 | `tcm_bone_injury_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医骨伤费 |
| 75 | `tcm_acup_moxi_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医针刺与灸法费 |
| 76 | `tcm_massage_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医推拿治疗费 |
| 77 | `tcm_anorectal_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医肛肠治疗费 |
| 78 | `tcm_special_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医特殊治疗费 |
| 79 | `tcm_other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医其他费 |
| 80 | `tcm_special_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医中药特殊调配加工费 |
| 81 | `tcm_diff_diet_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证施膳费 |
| 82 | `western_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 西药费 |
| 83 | `antibiotics_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 抗菌药物费 |
| 84 | `tcm_patent_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中成药费 |
| 85 | `tcm_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中药制剂费 |
| 86 | `tcm_herbal_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中草药费 |
| 87 | `blood_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 血费 |
| 88 | `albumin_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 白蛋白类制品费 |
| 89 | `globulin_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 球蛋白制品费 |
| 90 | `coagulation_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 凝血因子类制品费 |
| 91 | `cell_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 细胞因子类制品费 |
| 92 | `examination_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查用一次性医用材料费 |
| 93 | `treatment_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 治疗用一次性医用材料费 |
| 94 | `operation_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术用一次性医用材料费 |
| 95 | `other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 其他费 |
| 96 | `bed_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 床位费 |
| 97 | `tcm_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中药费 |
| 98 | `radiation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 放射费 |
| 99 | `laboratory_test_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 化验费 |
| 100 | `oxygen_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 输氧费 |
| 101 | `diag_treat_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 诊疗费 |
| 102 | `midwifery_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 接生费 |
| 103 | `examination_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查费 |
| 104 | `infant_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 婴儿费 |
| 105 | `bedside_accompany_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 陪床费 |
| 106 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 107 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 108 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 109 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 110 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 111 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 112 | `gh_dept_key` | integer | — | 32 | 0 | 否 | 否 | 0 | 挂号科室key(测试新加) |
| 113 | `drgs_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | DRGS例数 |
| 114 | `row_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 行数量 |
| 115 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 116 | `training_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 战创伤训练伤特勤伤病救治标志 |
| 117 | `training_injury_drg_rw` | numeric | — | 19 | 4 | 否 | 否 | — | 战创伤训练伤特勤伤病各DRG病组权重RW |
| 118 | `drgs_main_type_id` | character varying | 64 | — | — | 是 | 是 | — | drgs分类 |
| 119 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 120 | `insur_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保患者标志 |
| 121 | `inp_std_cost` | numeric | — | 19 | 6 | 否 | 否 | — | 标准住院费用 |
| 122 | `inp_std_day_count` | numeric | — | 9 | 2 | 否 | 否 | — | 标准住院天数 |
| 123 | `cmi_value` | numeric | — | 18 | 4 | 否 | 否 | — | DRG 病例组合指数值（CMI） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；123 列，主键 hosp_scope_soid, sys_soid, drgs_main_type_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
