# ads_drgs_busi_ana_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_drgs_busi_ana_d` |
| 对象类型 | TABLE |
| 表注释 | ads_诊断相关分组(drgs)_诊断相关分组业务分析 |
| 字段数 | 91 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `drg_lowrisk_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DRGs低风险组住院患者死亡病例数 |
| 2 | `drg_lowrisk_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DRGs低风险组出院患者病例总数 |
| 3 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 4 | `discharged_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | 离院方式维度键 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 7 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 8 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 9 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 10 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 12 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 13 | `drgs_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | drgs分类代理健 |
| 14 | `risk_assess_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 风险评估等级代理健 |
| 15 | `weight` | numeric | — | 19 | 4 | 否 | 否 | — | 权重 |
| 16 | `drg_enrolled_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 入组例数 |
| 17 | `drg_oper_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 手术例数(多次手术算1次) |
| 18 | `drg_death_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 死亡例数 |
| 19 | `std_total_fee` | numeric | — | 19 | 4 | 否 | 否 | 0 | 标准总费用 |
| 20 | `std_inp_total_days` | numeric | — | 19 | 0 | 否 | 否 | — | 标准总住院天数 |
| 21 | `actual_total_fee` | numeric | — | 19 | 4 | 否 | 否 | 0 | 实际总费用 |
| 22 | `actual_inp_total_days` | numeric | — | 19 | 0 | 否 | 否 | — | 实际总住院天数 |
| 23 | `drg_avg_fee` | numeric | — | 19 | 4 | 否 | 否 | 0 | DRG组内的例均费用 |
| 24 | `avg_fee` | numeric | — | 19 | 4 | 否 | 否 | 0 | 全体病例的例均费用 |
| 25 | `co_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 自付金额 |
| 26 | `self_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 自费金额 |
| 27 | `other_pay_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 其他支付 |
| 28 | `medsvc_general_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 一般医疗服务费 |
| 29 | `medsvc_tcm_difftreat_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证论治费 |
| 30 | `medsvc_tcm_difftreat_cons_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证论治会诊费 |
| 31 | `medsvc_general_treatoper_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 一般治疗操作费 |
| 32 | `medsvc_nursing_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 护理费 |
| 33 | `medsvc_other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 综合医疗服务类其他费用 |
| 34 | `pathology_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 病理诊断费 |
| 35 | `laboratory_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 实验室诊断费 |
| 36 | `imaging_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 影像学诊断费 |
| 37 | `clinical_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 临床诊断项目费 |
| 38 | `none_oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 非手术治疗项目费 |
| 39 | `clinical_physical_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 临床物理治疗费 |
| 40 | `oper_therapy_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术治疗费 |
| 41 | `anaesthesia_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 麻醉费 |
| 42 | `operation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术费 |
| 43 | `rehabilitation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 康复费 |
| 44 | `tcm_diagnosis_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医诊断费 |
| 45 | `tcm_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医治疗费 |
| 46 | `tcm_external_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医外治费 |
| 47 | `tcm_bone_injury_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医骨伤费 |
| 48 | `tcm_acup_moxi_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医针刺与灸法费 |
| 49 | `tcm_massage_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医推拿治疗费 |
| 50 | `tcm_anorectal_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医肛肠治疗费 |
| 51 | `tcm_special_treatment_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医特殊治疗费 |
| 52 | `tcm_other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医其他费 |
| 53 | `tcm_special_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医中药特殊调配加工费 |
| 54 | `tcm_diff_diet_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中医辨证施膳费 |
| 55 | `western_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 西药费 |
| 56 | `antibiotics_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 抗菌药物费 |
| 57 | `tcm_patent_medicine_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中成药费 |
| 58 | `tcm_preparation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中药制剂费 |
| 59 | `tcm_herbal_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中草药费 |
| 60 | `blood_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 血费 |
| 61 | `albumin_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 白蛋白类制品费 |
| 62 | `globulin_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 球蛋白制品费 |
| 63 | `coagulation_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 凝血因子类制品费 |
| 64 | `cell_factor_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 细胞因子类制品费 |
| 65 | `examination_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查用一次性医用材料费 |
| 66 | `treatment_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 治疗用一次性医用材料费 |
| 67 | `operation_material_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 手术用一次性医用材料费 |
| 68 | `other_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 其他费 |
| 69 | `bed_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 床位费 |
| 70 | `tcm_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 中药费 |
| 71 | `radiation_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 放射费 |
| 72 | `laboratory_test_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 化验费 |
| 73 | `oxygen_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 输氧费 |
| 74 | `diag_treat_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 诊疗费 |
| 75 | `midwifery_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 接生费 |
| 76 | `examination_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查费 |
| 77 | `infant_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 婴儿费 |
| 78 | `bedside_accompany_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 陪床费 |
| 79 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 80 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统id |
| 81 | `discharge_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 出院人次 |
| 82 | `drug_cost` | numeric | — | 19 | 4 | 否 | 否 | 0 | 药品费 |
| 83 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断代理键 |
| 84 | `inp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院发票项目代理键 |
| 85 | `training_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 战创伤训练伤特勤伤病救治标志 |
| 86 | `training_injury_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 战创伤训练伤特勤伤病救治数量 |
| 87 | `training_injury_drg_rw` | numeric | — | 19 | 4 | 否 | 否 | — | 战创伤训练伤特勤伤病各DRG病组权重RW |
| 88 | `training_injury_drg_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 战创伤训练伤特勤伤病入组病例总数 |
| 89 | `insur_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 按病种付费（DRG、DIP、单病种）的住院参保人员数 |
| 90 | `pat_perf_idx` | numeric | — | 19 | 4 | 否 | 否 | — | 绩效指数 |
| 91 | `cmi_idx` | numeric | — | 19 | 4 | 否 | 否 | — | CMI指数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；91 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
