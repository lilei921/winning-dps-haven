# ads_inp_car_cabg_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_cabg_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-行单纯冠状动脉旁路移植术出院质控指标汇总表 |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院日） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 13 | `total_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术出院患者人数 |
| 14 | `total_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术出院人次 |
| 15 | `inp_death_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术住院死亡出院人次 |
| 16 | `mv24h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术后连续机械通气≥24小时出院人次 |
| 17 | `sternal_deep_inf_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术后发生胸骨深部感染出院人次 |
| 18 | `stroke_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术后发生脑卒中出院人次 |
| 19 | `unplan_reop_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术后非计划二次手术出院人次 |
| 20 | `aki_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术后发生急性肾衰竭出院人次 |
| 21 | `preop_bb24h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术前24小时内使用β受体阻滞剂出院人次 |
| 22 | `periop_transfuse_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术围术期输血出院人次 |
| 23 | `intra_ima_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术中使用乳内动脉血管桥出院人次 |
| 24 | `postop_asa24h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术后24小时内使用阿司匹林出院人次 |
| 25 | `statin_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术出院使用他汀类药物出院人次 |
| 26 | `asp_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术出院使用阿司匹林出院人次 |
| 27 | `bb_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行单纯冠状动脉旁路移植术出院使用β受体阻滞剂出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
