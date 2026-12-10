# ads_oper_exec_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oper_exec_proc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_手术(oper)_手术执行汇总统计表 |
| 字段数 | 64 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ga_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 全麻手术台次 |
| 2 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 8 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围SOID |
| 9 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 10 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 11 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 12 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 省份维度键 |
| 13 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 城市维度键 |
| 14 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 区县维度键 |
| 15 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 16 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 17 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 18 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 19 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 20 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 21 | `oper_total_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术执行总例数 |
| 22 | `first_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 首次手术例数 |
| 23 | `add_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 加台手术例数 |
| 24 | `cancel_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 取消手术例数 |
| 25 | `day_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 日间手术例数 |
| 26 | `on_time_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 准点手术例数 |
| 27 | `not_on_time_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非准点手术例数 |
| 28 | `oper_scheduled_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 择期手术例数 |
| 29 | `major_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 大手术例数 |
| 30 | `mini_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 小手术例数 |
| 31 | `back_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 备台手术例数 |
| 32 | `planned_reoperation_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 计划再次手术例数 |
| 33 | `unplanned_reoperation_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非计划再次手术例数 |
| 34 | `oper_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术并发症例数 |
| 35 | `infected_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 感染例数 |
| 36 | `oper_success_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术成功例数 |
| 37 | `icu_plan_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | ICU计划例数 |
| 38 | `blood_preparation_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 备血例数 |
| 39 | `autologous_blood_trans_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 自体输血例数 |
| 40 | `use_antibiotics_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 使用抗生素例数 |
| 41 | `death_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 死亡例数 |
| 42 | `oper_approach_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术入路例数 |
| 43 | `delay_finish_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 延迟完成手术例数 |
| 44 | `armymen_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 军人例数 |
| 45 | `workday_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 工作日例数 |
| 46 | `oper_apply_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术申请例数 |
| 47 | `fasting_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 禁食例数 |
| 48 | `oper_anes_same_doc_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术麻醉同一医生例数 |
| 49 | `unplanned_endotra_intubat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非计划气管插管例数 |
| 50 | `anes_in24_death_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉24h内死亡例数 |
| 51 | `anes_in24_cardiacarrest_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉24h内心脏骤停例数 |
| 52 | `anes_crit_allergy_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉严重过敏例数 |
| 53 | `crit_allergy_epinephrine_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 严重过敏使用肾上腺素例数 |
| 54 | `vc_complication_over72_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 血管穿刺并发症>72h例数 |
| 55 | `cvp_complication_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | CVP并发症例数 |
| 56 | `ei_hoarseness_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 气管插管声嘶例数 |
| 57 | `anes_new_coma_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉新发昏迷例数 |
| 58 | `anes_surg_cancel_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉手术取消例数 |
| 59 | `oper_grade1_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 一级手术例数 |
| 60 | `oper_grade2_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 二级手术例数 |
| 61 | `oper_grade3_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 三级手术例数 |
| 62 | `oper_grade4_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 四级手术例数 |
| 63 | `outp_oper_total_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊手术例数 |
| 64 | `outp_oper_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊手术并发症发生例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；64 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
