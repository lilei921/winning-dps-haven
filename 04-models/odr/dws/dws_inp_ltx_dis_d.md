# dws_inp_ltx_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ltx_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肝脏移植技术住院出院及术后结局质控业务表 |
| 字段数 | 60 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 15 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 16 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 17 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 |
| 18 | `main_oper_code` | character varying | 64 | — | — | 否 | 否 | — | 主手术操作编码 |
| 19 | `main_oper_name` | character varying | 256 | — | — | 否 | 否 | — | 主手术操作名称 |
| 20 | `ltx_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肝脏移植手术标志 |
| 21 | `cold_ischemia_hours` | numeric | — | 19 | 4 | 否 | 否 | — | 冷缺血时间小时数 |
| 22 | `anhepatic_phase_minutes` | numeric | — | 19 | 4 | 否 | 否 | — | 无肝期分钟数 |
| 23 | `operation_hours` | numeric | — | 19 | 4 | 否 | 否 | — | 手术时间小时数 |
| 24 | `intraop_blood_loss_ml` | numeric | — | 19 | 4 | 否 | 否 | — | 术中出血量毫升数 |
| 25 | `complication_date` | character varying | 64 | — | — | 否 | 否 | — | 并发症发生日期 |
| 26 | `rejection_date` | character varying | 64 | — | — | 否 | 否 | — | 排斥反应发生日期 |
| 27 | `infection_date` | character varying | 64 | — | — | 否 | 否 | — | 感染发生日期 |
| 28 | `death_date` | character varying | 64 | — | — | 否 | 否 | — | 死亡日期 |
| 29 | `hcc_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肝癌主诊断标志 |
| 30 | `benign_liver_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 良性肝病主诊断标志 |
| 31 | `single_tumor_le_5cm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单发肿瘤直径≤5cm标志 |
| 32 | `multi_tumor_le_3_le_3cm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 多发肿瘤数目≤3个且最大直径≤3cm标志 |
| 33 | `cold_ischemia_le_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 冷缺血时间≤6h标志 |
| 34 | `cold_ischemia_6_12h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 6h<冷缺血时间≤12h标志 |
| 35 | `cold_ischemia_gt_12h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 冷缺血时间>12h标志 |
| 36 | `anhepatic_le_60min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无肝期≤60min标志 |
| 37 | `anhepatic_60_120min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 60min<无肝期≤120min标志 |
| 38 | `anhepatic_gt_120min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无肝期>120min标志 |
| 39 | `oper_time_le_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术时间≤6h标志 |
| 40 | `oper_time_6_10h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 6h<手术时间≤10h标志 |
| 41 | `oper_time_gt_10h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术时间>10h标志 |
| 42 | `adult_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 成人患者标志 |
| 43 | `intraop_blood_loss_ge_2000ml_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中出血量≥2000ml标志 |
| 44 | `post_ead_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后EAD标志 |
| 45 | `unplanned_reoperation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后非计划二次手术标志 |
| 46 | `vasc_comp_1w_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1周内血管并发症标志 |
| 47 | `vasc_comp_1m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1月内血管并发症标志 |
| 48 | `vasc_comp_3m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后3月内血管并发症标志 |
| 49 | `rejection_1w_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1周内排斥反应标志 |
| 50 | `rejection_1m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1月内排斥反应标志 |
| 51 | `rejection_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后6月内排斥反应标志 |
| 52 | `rejection_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内排斥反应标志 |
| 53 | `biliary_comp_1m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1月内胆道并发症标志 |
| 54 | `biliary_comp_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后6月内胆道并发症标志 |
| 55 | `biliary_comp_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内胆道并发症标志 |
| 56 | `mdr_infection_1w_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1周内耐药菌感染标志 |
| 57 | `mdr_infection_1m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1月内耐药菌感染标志 |
| 58 | `mdr_infection_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后6月内耐药菌感染标志 |
| 59 | `mdr_infection_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内耐药菌感染标志 |
| 60 | `death_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内全因死亡标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；60 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
