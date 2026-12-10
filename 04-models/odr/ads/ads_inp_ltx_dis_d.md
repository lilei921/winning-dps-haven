# ads_inp_ltx_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ltx_dis_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_肝脏移植技术出院汇总表 |
| 字段数 | 46 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（住院就诊当前科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生维度键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 13 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 14 | `ltx_dis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肝脏移植手术出院人次 |
| 15 | `hcc_diag_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肝脏移植出院病例中肝癌诊断人次 |
| 16 | `benign_liver_disease_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肝脏移植出院病例中良性肝病诊断人次 |
| 17 | `single_tumor_le_5cm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 单发肿瘤最大径≤5cm的肝脏移植出院人次 |
| 18 | `multi_tumor_le_3_le_3cm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 多发肿瘤数目≤3且最大径≤3cm的肝脏移植出院人次 |
| 19 | `cold_ischemia_le_6h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冷缺血时间≤6小时的肝脏移植出院人次 |
| 20 | `cold_ischemia_6_12h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 6h<冷缺血时间≤12h的肝脏移植出院人次 |
| 21 | `cold_ischemia_gt_12h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冷缺血时间>12小时的肝脏移植出院人次 |
| 22 | `anhepatic_le_60min_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 无肝期≤60分钟的肝脏移植出院人次 |
| 23 | `anhepatic_60_120min_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 60min<无肝期≤120min的肝脏移植出院人次 |
| 24 | `anhepatic_gt_120min_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 无肝期>120分钟的肝脏移植出院人次 |
| 25 | `oper_time_le_6h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术时间≤6小时的肝脏移植出院人次 |
| 26 | `oper_time_6_10h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 6h<手术时间≤10h的肝脏移植出院人次 |
| 27 | `oper_time_gt_10h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术时间>10小时的肝脏移植出院人次 |
| 28 | `adult_patient_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 成人患者的肝脏移植出院人次 |
| 29 | `intraop_blood_loss_ge_2000ml_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中出血量≥2000ml的肝脏移植出院人次 |
| 30 | `post_ead_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后出现EAD的肝脏移植出院人次 |
| 31 | `unplanned_reoperation_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划再次手术的肝脏移植出院人次 |
| 32 | `vasc_comp_1w_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1周内血管并发症的肝脏移植出院人次 |
| 33 | `vasc_comp_1m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1个月内血管并发症的肝脏移植出院人次 |
| 34 | `vasc_comp_3m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3个月内血管并发症的肝脏移植出院人次 |
| 35 | `rejection_1w_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1周内排斥反应的肝脏移植出院人次 |
| 36 | `rejection_1m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1个月内排斥反应的肝脏移植出院人次 |
| 37 | `rejection_6m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后6个月内排斥反应的肝脏移植出院人次 |
| 38 | `rejection_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年内排斥反应的肝脏移植出院人次 |
| 39 | `biliary_comp_1m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1个月内胆道并发症的肝脏移植出院人次 |
| 40 | `biliary_comp_6m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后6个月内胆道并发症的肝脏移植出院人次 |
| 41 | `biliary_comp_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年内胆道并发症的肝脏移植出院人次 |
| 42 | `mdr_infection_1w_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1周内耐药菌感染的肝脏移植出院人次 |
| 43 | `mdr_infection_1m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1个月内耐药菌感染的肝脏移植出院人次 |
| 44 | `mdr_infection_6m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后6个月内耐药菌感染的肝脏移植出院人次 |
| 45 | `mdr_infection_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年内耐药菌感染的肝脏移植出院人次 |
| 46 | `death_30d_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天内全因死亡的肝脏移植出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；46 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
