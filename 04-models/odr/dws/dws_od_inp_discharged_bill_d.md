# dws_od_inp_discharged_bill_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_discharged_bill_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_住院出院用药费用标签宽表 |
| 字段数 | 72 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一次出院 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一次出院 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次出院 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 14 | `drug_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品使用标志；1:是,0:否 |
| 15 | `ess_drug_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物使用标志；1:是,0:否 |
| 16 | `nos_ess_drug_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物使用标志（不包含仅作为溶媒的基药）；1:是,0:否 |
| 17 | `tcm_herbal_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药饮片使用标志；1:是,0:否 |
| 18 | `china_patent_drug_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药使用标志；1:是,0:否 |
| 19 | `sol_china_patendrug_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用中药注射剂药物标志；1:是,0:否 |
| 20 | `non_drug_therapy_of_tcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医非药物疗法治疗标志(中医诊疗技术)；1:是,0:否 |
| 21 | `combined_therapy_of_tcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医药综合治疗标志；1:是,0:否 |
| 22 | `prevent_health_care_of_tcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医预防保健服务标志；1:是,0:否 |
| 23 | `tcm_nursing_technology_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医预防保健服务标志；1:是,0:否 |
| 24 | `planning_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划手术标志；1:是,0:否 |
| 25 | `consumables_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 耗材使用标志；1:是,0:否 |
| 26 | `special_dats_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需诊疗服务标志；1:是,0:否 |
| 27 | `antimicrobial_use_day` | numeric | — | 19 | 0 | 否 | 否 | — | 抗菌药物使用天数 |
| 28 | `antibiotic_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药使用标志；1:是,0:否 |
| 29 | `nres_antibiotic_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非限制级抗菌药物使用标志；1:是,0:否 |
| 30 | `res_antibiotic_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制级抗菌药物使用标志；1:是,0:否 |
| 31 | `spec_antibiotic_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊级抗菌药物使用标志；1:是,0:否 |
| 32 | `combined_used_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 联合使用抗菌药物标志；1:是,0:否 |
| 33 | `drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用药品品种数累计 |
| 34 | `antibiotic_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物品种数累计 |
| 35 | `slo_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用注射剂药物品种数累计 |
| 36 | `ivgtt_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用静脉补液药物品种数累计 |
| 37 | `spec_antibiotic_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用特殊级抗菌药物品种数累计 |
| 38 | `carbapenem_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 碳青霉烯类抗菌药使用标志；1:是,0:否 |
| 39 | `ppi_suppression_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质子泵抑制药使用标志；1:是,0:否 |
| 40 | `res_antibiotic_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用限制级抗菌药物品种数累计 |
| 41 | `nr_antibiotic_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用非限制级抗菌药物品种数累计 |
| 42 | `ddds` | numeric | — | 19 | 0 | 否 | 否 | — | 累计DDD值 |
| 43 | `usage_of_antibacterial_drugs` | numeric | — | 19 | 0 | 否 | 否 | — | 抗菌药物使用量 |
| 44 | `sample_submission_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本送检标志；1:是,0:否 |
| 45 | `g1g2_cephalosporins_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一二代头孢菌素标志；1:是,0:否 |
| 46 | `aids_drugs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 艾滋病病毒用药标志；1:是,0:否 |
| 47 | `syphilis_medication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 梅毒感染用药标志；1:是,0:否 |
| 48 | `hepatitis_b_ig_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乙肝免疫球蛋白使用标志；1:是,0:否 |
| 49 | `detection_of_aids_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 艾滋病检测标志；1:是,0:否 |
| 50 | `detection_of_syphilis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 梅毒检测标志；1:是,0:否 |
| 51 | `detection_of_hepatitis_b_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乙肝检测标志；1:是,0:否 |
| 52 | `discharge_with_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院带药患者标志；1:是,0:否 |
| 53 | `simple_cag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单纯冠脉造影手术患者标志；1:是,0:否 |
| 54 | `consult_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 会诊标志；1:是,0:否 |
| 55 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志；1:是,0:否 |
| 56 | `ess_drug_varieties_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 使用基本药物品种数累计 |
| 57 | `ivgtt_drug_flag` | numeric | — | 6 | 0 | 否 | 否 | — | 静脉输液药物使用标志；1:是,0:否 |
| 58 | `ivgtt_drug_retail_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者静脉输液使用总量（袋/瓶） |
| 59 | `ivgtt_drug_retail_unlimit_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者静脉输液使用总量（袋/瓶）（无限制条件） |
| 60 | `bed_cost_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 床位费数量 |
| 61 | `ivgtt_drug_usage_volume` | numeric | — | 19 | 4 | 否 | 否 | — | 住院患者静脉输液使用总体积(毫升) |
| 62 | `admitted_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院机构代理键 |
| 63 | `admitted_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院院区代理键 |
| 64 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 65 | `discharged_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院机构代理键 |
| 66 | `discharged_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院院区代理键 |
| 67 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 68 | `exec_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行机构代理键 |
| 69 | `exec_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行院区代理键 |
| 70 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 71 | `ivgtt_pump_flag` | numeric | — | 6 | 0 | 否 | 否 | — | 静脉输液泵使用人次；1:是,0:否 |
| 72 | `ab_ddds` | numeric | — | 19 | 4 | 否 | 否 | — | 抗菌药物DDD消耗量（PHARM_QCTAG_INP_DRUG.DDD_COUNT WHERE AB_FLAG=98175，2026-09-16扩充） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；72 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
