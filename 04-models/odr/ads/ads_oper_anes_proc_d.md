# ads_oper_anes_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oper_anes_proc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_麻醉(ANES)_麻醉实施汇总统计表 |
| 字段数 | 59 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 统计时间 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围SOID |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 10 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 11 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 省份维度键 |
| 12 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 城市维度键 |
| 13 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 区县维度键 |
| 14 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 15 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 16 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 19 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 20 | `anes_total_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉实施总例数 |
| 21 | `general_anes_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 全身麻醉例数 |
| 22 | `intub_general_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 插管全麻例数 |
| 23 | `nonintub_general_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非插管全麻例数 |
| 24 | `spinal_anes_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 椎管内麻醉例数 |
| 25 | `nerve_block_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 神经阻滞例数 |
| 26 | `regional_block_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 区域阻滞例数 |
| 27 | `tracheal_intub_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 气管插管例数 |
| 28 | `pacu_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | PACU恢复例数 |
| 29 | `analgesia_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 镇痛例数 |
| 30 | `elective_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 择期手术例数 |
| 31 | `outside_or_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非手术室麻醉例数 |
| 32 | `preanes_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉前访视例数 |
| 33 | `temp_monitor_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 体温监测例数 |
| 34 | `active_warm_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 主动保温例数 |
| 35 | `awareness_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 术中知晓例数 |
| 36 | `teeth_injury_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 牙齿损伤例数 |
| 37 | `regurg_asp_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 反流误吸例数 |
| 38 | `unplan_airway_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非计划气道例数 |
| 39 | `cardiac_arrest_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 心脏骤停例数 |
| 40 | `allergy_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 过敏反应例数 |
| 41 | `hypothermia_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 低体温例数 |
| 42 | `pacu_delay_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | PACU延迟恢复例数 |
| 43 | `postop_extub_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 术后拔管例数 |
| 44 | `unplan_reintub_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非计划再插管例数 |
| 45 | `unplan_icu_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 非计划ICU例数 |
| 46 | `vas_le_3_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 血管活性药>3种例数 |
| 47 | `neuro_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 神经并发症例数 |
| 48 | `hoarseness_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 声嘶例数 |
| 49 | `postop_coma_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 术后昏迷例数 |
| 50 | `craniosurgery_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 颅脑手术例数 |
| 51 | `preanes_cancel_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉前取消例数 |
| 52 | `autologous_blood_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 自体血回输例数 |
| 53 | `blood_transf_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 输血例数 |
| 54 | `analg_vas_le_3_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 镇痛血管活性药>3种例数 |
| 55 | `death_24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 24h死亡例数 |
| 56 | `post_anes_cancel_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 麻醉后取消例数 |
| 57 | `ga_temp_mon_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受体温监测的全麻例数 |
| 58 | `non_crani_ga_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非颅脑手术全麻例数 |
| 59 | `pacu_hypothermia_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入PACU低体温例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；59 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
