# ads_thr_sto_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_sto_trt_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_口腔(den)_口腔诊疗操作汇总表 |
| 字段数 | 28 |
| 主键 | `sys_soid`, `dept_key`, `hospital_key`, `time_key`, `hospital_soid`, `dental_treat_type_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（口腔诊疗完成时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `dental_treat_type_key` | numeric | — | 19 | 0 | 是 | 是 | — | 口腔诊疗类型代理键 |
| 8 | `outp_dental_treat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 口腔科门诊诊疗人次 |
| 9 | `rcf_pain_1w_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根管充填后1周疼痛人次 |
| 10 | `rcf_treat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根管充填人次 |
| 11 | `filling_loss_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 充填物1年内脱落人次 |
| 12 | `restorative_filling_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 患牙充填治疗人次 |
| 13 | `endo_rubber_dam_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根管治疗使用橡皮障隔离术人次 |
| 14 | `ext_bleed_2h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 拔牙后2小时出血人次 |
| 15 | `tooth_extraction_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 患牙拔除人次 |
| 16 | `ext_infect_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 拔牙后感染人次 |
| 17 | `ext_wrong_tooth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 拔牙错误人次 |
| 18 | `prosthesis_rework_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 修复体返工人次 |
| 19 | `prosthesis_repair_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 义齿修复人次 |
| 20 | `fpd_loss_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 固定义齿1年内脱落人次 |
| 21 | `fixed_prosthesis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 固定义齿修复人次 |
| 22 | `rpd_damage_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 活动义齿1年内损坏人次 |
| 23 | `removable_prosthesis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 活动义齿修复人次 |
| 24 | `peri_implantitis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 种植体周围炎人次 |
| 25 | `implant_prosthesis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 口腔种植修复人次 |
| 26 | `implant_postop_bleed_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 种植术后手术部位出血人次 |
| 27 | `implant_treat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 口腔种植诊疗人次 |
| 28 | `implant_postop_infect_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 种植术后手术部位感染人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；28 列，主键 sys_soid, dept_key, hospital_key, time_key, hospital_soid, dental_treat_type_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
