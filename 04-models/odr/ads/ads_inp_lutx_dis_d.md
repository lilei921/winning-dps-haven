# ads_inp_lutx_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_lutx_dis_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_肺脏移植技术出院汇总表 |
| 字段数 | 24 |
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
| 14 | `lutx_dis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肺脏移植手术出院人次 |
| 15 | `absolute_indication_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 符合绝对适应证的肺脏移植手术出院人次 |
| 16 | `warm_ischemia_le_1min_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 热缺血时间≤1分钟的肺脏移植手术出院人次 |
| 17 | `cold_ischemia_le_12h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冷缺血时间≤12小时的肺脏移植手术出院人次 |
| 18 | `intraop_abt_le_1000ml_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中异体输血≤1000ml的肺脏移植手术出院人次 |
| 19 | `reopen_within_1m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后一个月内再次开胸的肺脏移植手术出院人次 |
| 20 | `post_bacterial_infection_3m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3个月内发生细菌感染的肺脏移植手术出院人次 |
| 21 | `post_fungal_infection_3m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3个月内发生真菌感染的肺脏移植手术出院人次 |
| 22 | `post_viral_infection_3m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3个月内发生病毒感染的肺脏移植手术出院人次 |
| 23 | `airway_anast_complication_6m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后6个月内发生气道吻合口并发症的肺脏移植手术出院人次 |
| 24 | `diagnosis_match_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后病理诊断与入院诊断符合的肺脏移植手术出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
