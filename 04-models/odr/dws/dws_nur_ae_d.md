# dws_nur_ae_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_ae_d` |
| 对象类型 | TABLE |
| 表注释 | 护理不良事件记录 |
| 字段数 | 59 |
| 主键 | `nis_ae_rec_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID-主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID-主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键-关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | 0 | 逻辑删除标志-0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `nis_ae_rec_id` | character varying | 64 | — | — | 是 | 是 | — | 护理不良事件记录ID-业务主键 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识-关联PERSON表 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识-关联INP_ENCOUNTER表 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键-关联dim_encounter_type |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码-97746:138138门诊,138139急诊,145235住院 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-1门诊,2急诊,4住院 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 20 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 21 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 22 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 23 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 24 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 25 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 26 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 27 | `adverse_event_id` | character varying | 64 | — | — | 否 | 否 | — | 不良事件标识-关联AE_MAIN主表 |
| 28 | `ae_type_code` | character varying | 64 | — | — | 否 | 否 | — | 不良事件类型代码 |
| 29 | `ae_type_no` | character varying | 64 | — | — | 否 | 否 | — | 不良事件类型编码 |
| 30 | `ae_type_name` | character varying | 128 | — | — | 否 | 否 | — | 不良事件类型名称 |
| 31 | `ae_nursing_event_id` | character varying | 64 | — | — | 否 | 否 | — | 护理不良事件标识-关联不同类型AE报告 |
| 32 | `ae_occurred_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 不良事件发生时间；指标统计时间：事件发生时间（与清单事件时间字段 event_time 对应） |
| 33 | `first_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次报告时间-用于报告及时性指标计算 |
| 34 | `ae_desc` | character varying | 512 | — | — | 否 | 否 | — | 不良事件描述 |
| 35 | `injury_level_no` | character varying | 64 | — | — | 否 | 否 | — | 伤害程度编码-用于分类统计 |
| 36 | `injury_level_desc` | character varying | 128 | — | — | 否 | 否 | — | 伤害程度说明 |
| 37 | `fall_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 跌倒标志-1:是,0:否 |
| 38 | `fall_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 跌倒伤害标志-1:是,0:否 |
| 39 | `pressure_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 压力性损伤标志-1:是,0:否 |
| 40 | `pressure_injury_ge_stage2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 压力性损伤>=2期标志-1:是,0:否 |
| 41 | `pressure_injury_stage_no` | character varying | 64 | — | — | 否 | 否 | — | 压力性损伤分期编码 |
| 42 | `pressure_injury_stage_name` | character varying | 128 | — | — | 否 | 否 | — | 压力性损伤分期名称 |
| 43 | `unplanned_extub_tracheal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管-气管插管-1:是,0:否 |
| 44 | `unplanned_extub_gi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管-胃肠减压-1:是,0:否 |
| 45 | `unplanned_extub_urinary_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管-导尿管-1:是,0:否 |
| 46 | `unplanned_extub_cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管-CVC-1:是,0:否 |
| 47 | `unplanned_extub_picc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管-PICC-1:是,0:否 |
| 48 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |
| 49 | `nurse_sharp_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士锐器伤标志；1:是,0:否；不良事件类型/当事人角色物化 |
| 50 | `diaper_dermatitis_neo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿尿布性皮炎标志；1:是,0:否；新生儿尿布性皮炎事件 |
| 51 | `dermatitis_grade_ge_mod_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中度及以上尿布性皮炎标志；1:是,0:否；事件分级中度及以上 |
| 52 | `ped_pv_infil_extrav_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 患儿外周静脉输液渗出/外渗事件标志；1:是,0:否；渗出/外渗同义合并口径，用于发生例次数和发生率分子 |
| 53 | `ped_pv_extrav_subtype_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 患儿外周静脉输液外渗子类标志；1:是,0:否；仅用于“外渗占比”分子；若本地业务确认渗出/外渗完全同义，可不启用该子类 |
| 54 | `reintubation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 再插管时间；与清单 reintubation_time 对齐；用于 ICU 气管导管非计划拔管后 24h 内再插管指标 |
| 55 | `icu_ett_upe_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU气管导管非计划拔管标志；1:是,0:否；基于 ICU 场景与既有 UNPLANNED_EXTUB_TRACHEAL_FLAG 派生 |
| 56 | `reintubation_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 24小时内再插管标志；1:是,0:否；非计划拔管后 24 小时内发生再插管 |
| 57 | `med_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 给药错误标志；1:是,0:否；基于不良事件类型识别给药错误事件，用于住院患者给药错误发生例次数/发生率分子 |
| 58 | `hospital_acquired_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院内新发标志；1:是(入院24小时后新发),0:否; TAG:院内新发标志=是 |
| 59 | `unplanned_extubation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管标志；1:是(非诊疗计划范畴内的拔管),0:否; TAG:非计划拔管标志=是 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；59 列，主键 nis_ae_rec_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
