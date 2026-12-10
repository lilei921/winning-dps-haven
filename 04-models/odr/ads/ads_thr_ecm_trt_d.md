# ads_thr_ecm_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_ecm_trt_d` |
| 对象类型 | TABLE |
| 表注释 | ads_专科治疗(thr)_体外膜肺氧合ECMO治疗执行汇总表 |
| 字段数 | 24 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（ECMO治疗开始） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生维度键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 13 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 14 | `ecmo_wean_success_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO有效撤除人次 |
| 15 | `ecmo_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO治疗人次 |
| 16 | `circuit_air_entry_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO循环管路进气人次 |
| 17 | `pump_stop_failure_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO停泵故障人次 |
| 18 | `cannulation_accident_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO置管意外人次 |
| 19 | `bleeding_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO出血并发症人次 |
| 20 | `hemolysis_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO溶血并发症人次 |
| 21 | `thromboembolism_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO血栓栓塞并发症人次 |
| 22 | `limb_ischemic_necrosis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO下肢缺血坏死人次 |
| 23 | `neuro_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO神经系统并发症人次 |
| 24 | `bloodstream_infection_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO血源性感染人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
