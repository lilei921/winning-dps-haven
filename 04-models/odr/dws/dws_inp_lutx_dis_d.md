# dws_inp_lutx_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_lutx_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肺脏移植技术住院出院及术后结局质控 |
| 字段数 | 42 |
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
| 17 | `main_surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 |
| 18 | `main_oper_code` | character varying | 64 | — | — | 否 | 否 | — | 主手术操作编码 |
| 19 | `main_oper_name` | character varying | 256 | — | — | 否 | 否 | — | 主手术操作名称 |
| 20 | `lutx_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺脏移植手术标志 |
| 21 | `warm_ischemia_minutes` | numeric | — | 19 | 4 | 否 | 否 | — | 热缺血时间分钟数 |
| 22 | `cold_ischemia_hours` | numeric | — | 19 | 4 | 否 | 否 | — | 冷缺血时间小时数 |
| 23 | `intraop_allogeneic_blood_ml` | numeric | — | 19 | 4 | 否 | 否 | — | 术中异体输血毫升数 |
| 24 | `admission_diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 入院诊断编码 |
| 25 | `admission_diagnosis_name` | character varying | 256 | — | — | 否 | 否 | — | 入院诊断名称 |
| 26 | `pathology_diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 术后病理诊断编码 |
| 27 | `pathology_diagnosis_name` | character varying | 256 | — | — | 否 | 否 | — | 术后病理诊断名称 |
| 28 | `reopen_chest_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 二次开胸时间 |
| 29 | `bacterial_infection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 细菌感染发生时间 |
| 30 | `fungal_infection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 真菌感染发生时间 |
| 31 | `viral_infection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 病毒感染发生时间 |
| 32 | `airway_anastomosis_comp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 气道吻合口并发症发生时间 |
| 33 | `absolute_indication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 绝对适应证标志 |
| 34 | `warm_ischemia_le_1min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 热缺血时间≤1分钟标志 |
| 35 | `cold_ischemia_le_12h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 冷缺血时间≤12小时标志 |
| 36 | `intraop_allogeneic_blood_le_1000ml_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中异体输血≤1000ml标志 |
| 37 | `reopen_chest_1m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后一个月内二次开胸标志 |
| 38 | `bacterial_infection_3m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后3个月内细菌感染标志 |
| 39 | `fungal_infection_3m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后3个月内真菌感染标志 |
| 40 | `viral_infection_3m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后3个月内病毒感染标志 |
| 41 | `airway_anastomosis_comp_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后6个月内气道吻合口并发症标志 |
| 42 | `diagnosis_match_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 诊断符合标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；42 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
