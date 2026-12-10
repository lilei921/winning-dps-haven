# ads_inp_res_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_res_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_呼吸内科业务业务汇总 |
| 字段数 | 38 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键（出院日期） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键（出院医生） |
| 8 | `primary_diag_key` | numeric | — | — | — | 否 | 否 | — | 主诊断维度键 |
| 9 | `encounter_type_key` | numeric | — | — | — | 否 | 否 | — | 就诊类型维度键 |
| 10 | `gender_key` | numeric | — | — | — | 否 | 否 | — | 性别维度键（患者属性） |
| 11 | `current_ward_key` | numeric | — | — | — | 否 | 否 | — | 病区维度键 |
| 12 | `discharge_outcome_key` | numeric | — | — | — | 否 | 否 | — | 出院结局维度键 |
| 13 | `pte_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急性PTE出院人次 |
| 14 | `pte_dxchk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行确诊检查的急性PTE出院人次 |
| 15 | `pte_dvt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行深静脉血栓检查的急性PTE出院人次 |
| 16 | `pte_rstrat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行危险分层检查的急性PTE出院人次 |
| 17 | `pte_throm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行溶栓治疗的急性PTE出院人次 |
| 18 | `pte_throm_hrisk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行溶栓治疗的高危急性PTE出院人次 |
| 19 | `pte_acgl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗凝治疗的急性PTE出院人次 |
| 20 | `pte_dth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院死亡的急性PTE出院人次 |
| 21 | `pte_mbleed_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生大出血的急性PTE出院人次 |
| 22 | `aecopd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 慢阻肺急性加重出院人次 |
| 23 | `aecopd_abg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行动脉血气分析的慢阻肺急性加重出院人次 |
| 24 | `aecopd_chimg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行胸部影像学检查的慢阻肺急性加重出院人次 |
| 25 | `aecopd_echo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行超声心动图检查的慢阻肺急性加重出院人次 |
| 26 | `aecopd_precltr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗感染前病原学送检的慢阻肺急性加重出院人次 |
| 27 | `aecopd_nebbd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 应用雾化吸入支气管扩张剂的慢阻肺急性加重出院人次 |
| 28 | `aecopd_dth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院死亡的慢阻肺急性加重出院人次 |
| 29 | `aecopd_imv_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用有创机械通气的慢阻肺急性加重出院人次 |
| 30 | `aecopd_imv_dth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用有创机械通气死亡的慢阻肺急性加重出院人次 |
| 31 | `copd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 慢阻肺出院人次 |
| 32 | `copd_ecg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 心电图检查的慢阻肺出院人次 |
| 33 | `cap_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CAP出院人次 |
| 34 | `cap_seveval_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行CAP严重程度评估的CAP出院人次 |
| 35 | `cap_lowrisk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 低危CAP出院人次 |
| 36 | `cap_precltr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗感染前病原学送检的CAP出院人次 |
| 37 | `cap_dth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院死亡的CAP出院人次 |
| 38 | `cap_mv_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受机械通气的CAP出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
