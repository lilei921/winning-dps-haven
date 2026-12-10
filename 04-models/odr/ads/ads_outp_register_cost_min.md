# ads_outp_register_cost_min

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_register_cost_min` |
| 对象类型 | TABLE |
| 表注释 | ads_门诊(outp)门诊就诊_门诊就诊费用业务量(实时) |
| 字段数 | 64 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 20 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `hospital_soid` | character varying | 32 | — | — | 否 | 否 | — | 医院SOID |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 6 | `time_key` | date | — | — | — | 否 | 否 | — | 时间代理键 |
| 7 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类别代理键 |
| 10 | `medinsur_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类型代理键 |
| 11 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保分类代理键 |
| 12 | `register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号类别代理键 |
| 13 | `apnt_channel_key` | numeric | — | 19 | 0 | 否 | 否 | — | 预约方式代理键 |
| 14 | `icd10_key` | numeric | — | 19 | 0 | 否 | 否 | — | ICD10诊断亚目代理键 |
| 15 | `register_charge_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号收费方式代理键 |
| 16 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断代理键 |
| 17 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 18 | `age_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄段代理键 |
| 19 | `operator_key` | numeric | — | 19 | 0 | 否 | 否 | — | 操作员代理键 |
| 20 | `first_visit_key` | numeric | — | 19 | 0 | 否 | 否 | — | 初复诊代理键 |
| 21 | `disease_downward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 下转病种代理键 |
| 22 | `drug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 药品人次 |
| 23 | `ess_drug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 基本药物使用人次 |
| 24 | `nos_ess_drug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 基本药物使用人次（不包含仅作为溶媒的基药） |
| 25 | `slo_drug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 注射类药物使用人次 |
| 26 | `china_patent_drug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 中成药人次 |
| 27 | `sol_china_patendrug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用中药注射剂药物人次 |
| 28 | `non_drug_therapy_of_tcm_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 中医非药物疗法治疗人次 |
| 29 | `combined_therapy_of_tcm_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 中医药综合治疗人次 |
| 30 | `prevent_health_care_of_tcm_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 中医预防保健服务人次 |
| 31 | `ivgtt_drug_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 静脉输液药物使用人次 |
| 32 | `ivgtt_glucocorticoid_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 静脉使用糖皮质激素人次 |
| 33 | `consumables_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 耗材使用人次 |
| 34 | `special_dats_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 特需诊疗服务人次 |
| 35 | `large_expenses_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 大额费用人次 |
| 36 | `hit_for_asthma_children_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 儿童哮喘激素吸入治疗例数 |
| 37 | `as_for_asthma_children_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 儿童哮喘激素全身给药例数 |
| 38 | `prescription_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 开处方患者人次 |
| 39 | `antibiotic_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药人次 |
| 40 | `nres_antibiotic_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用非限制级抗菌药物人次 |
| 41 | `res_antibiotic_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用限制级抗菌药物人次 |
| 42 | `spec_antibiotic_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用特殊级抗菌药物人次 |
| 43 | `ivgtt_antibiotic_person_qt` | numeric | — | 19 | 0 | 否 | 否 | — | 静脉输液抗菌药物使用人次 |
| 44 | `slo_antibiotic_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 注射类抗菌药物使用人次 |
| 45 | `combined_used_antibiotic_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 联合使用抗菌药物人次 |
| 46 | `drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用药品品种数累计 |
| 47 | `antibiotic_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物品种数累计 |
| 48 | `slo_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用注射剂药物品种数累计 |
| 49 | `ivgtt_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用静脉补液药物品种数累计 |
| 50 | `spec_antibiotic_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用特殊级抗菌药物品种数累计 |
| 51 | `res_antibiotic_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用限制级抗菌药物品种数累计 |
| 52 | `nr_antibiotic_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用非限制级抗菌药物品种数累计 |
| 53 | `only_drug_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 仅药品使用人次 |
| 54 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统id |
| 55 | `register_person_not_nacid_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 门急诊人次不含核酸 |
| 56 | `lv2_register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 二级挂号类别代理键 |
| 57 | `medtech_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 检查人次 |
| 58 | `labtest_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 检验人次 |
| 59 | `tcmtct_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用中药饮片人次 |
| 60 | `ess_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用基本药物品种数 |
| 61 | `medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊疗组 |
| 62 | `regi_person_not_enc_nacid_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 门急诊人次(剔除未就诊、剔除核酸) |
| 63 | `hour_key` | numeric | — | 19 | 0 | 否 | 否 | — | 小时代理键 |
| 64 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；64 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
