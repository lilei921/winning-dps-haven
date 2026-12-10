# ads_inp_car_mvs_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_mvs_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-二尖瓣（狭窄/手术）汇总表（关联住院就诊模型） |
| 字段数 | 25 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院日期，与 WNBI_DATE(discharge_at) 一致） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 13 | `car_mvs_total_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣相关患者总人次（按 person_id，空则 encounter_id 去重） |
| 14 | `car_mvs_total_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣相关患者总例次（就诊数） |
| 15 | `car_mvs_mv24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术后机械通气≥24小时出院人次 |
| 16 | `car_mvs_surgery_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行二尖瓣手术出院人次 |
| 17 | `car_mvs_death_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行二尖瓣手术住院死亡出院人次 |
| 18 | `car_mvs_wnd_inf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术后胸骨深部感染出院人次 |
| 19 | `car_mvs_stroke_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术后脑卒中出院人次 |
| 20 | `car_mvs_reop_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术非计划二次手术出院人次 |
| 21 | `car_mvs_renal_fail_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术后急性肾衰竭出院人次 |
| 22 | `car_mvs_degen_repair_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 退行性二尖瓣关闭不全行修复术出院人次 |
| 23 | `car_mvs_degen_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 退行性二尖瓣关闭不全手术出院人次 |
| 24 | `car_mvs_anticoag_dc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术出院使用抗凝药物出院人次 |
| 25 | `car_mvs_tee_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二尖瓣手术术中使用经食道超声出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
