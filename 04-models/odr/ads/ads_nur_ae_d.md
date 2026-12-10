# ads_nur_ae_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_ae_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理不良事件汇总表 |
| 字段数 | 35 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（事件发生时间） |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 8 | `ae_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 不良事件总数-当日不良事件记录总条目数 |
| 9 | `fall_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 跌倒事件数-当日跌倒不良事件数 |
| 10 | `fall_injury_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 跌倒伤害事件数-当日跌倒伴伤害不良事件数 |
| 11 | `pressure_injury_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 压力性损伤事件数-当日压力性损伤不良事件数 |
| 12 | `pressure_injury_ge_stage2_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 13 | `unplanned_extub_tracheal_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划气管插管拔管数-当日非计划气管插管拔管事件数 |
| 14 | `unplanned_extub_gi_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划胃肠减压管拔管数-当日非计划胃肠减压管拔管事件数 |
| 15 | `unplanned_extub_urinary_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划导尿管拔管数-当日非计划导尿管拔管事件数 |
| 16 | `unplanned_extub_cvc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划CVC拔管数-当日非计划CVC拔管事件数 |
| 17 | `unplanned_extub_picc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划PICC拔管数-当日非计划PICC拔管事件数 |
| 18 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 就诊类型代理键 |
| 19 | `gender_key` | numeric | — | 19 | 0 | 否 | 是 | — | 性别代理键 |
| 20 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-省(自治区、直辖市)代理键 |
| 21 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-市(地区、州)代理键 |
| 22 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-县(区)代理键 |
| 23 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医保类别代理键 |
| 24 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 是 | — | 当前医疗组代理键 |
| 25 | `doctor_key` | numeric | — | 19 | 0 | 否 | 是 | — | 当前床位医生代理键 |
| 26 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 是 | — | 出院情况代理键 |
| 27 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 是 | — | 出院诊断代理键 |
| 28 | `fall_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者跌倒例次数 |
| 29 | `fall_injury_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者跌倒伤害总例次数 |
| 30 | `pi_ge2_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 2期及以上院内压力性损伤不良事件上报例数 |
| 31 | `ett_upe_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 气管导管非计划拔管例次数 |
| 32 | `gi_upe_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胃肠导管非计划拔管例次数 |
| 33 | `uc_upe_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 导尿管非计划拔管例次数 |
| 34 | `cvc_upe_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC非计划拔管例次数 |
| 35 | `picc_upe_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC非计划拔管例次数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
