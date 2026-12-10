# ads_icu_pat_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_icu_pat_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_重症医学(ICU)_患者统计 |
| 字段数 | 38 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `sepsis3h_bundle_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克并全部完成3h bundle的患者数 |
| 2 | `sepsis3h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克患者总数 |
| 3 | `sepsis6h_bundle_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院诊断为感染性休克并全部完成6h bundle的患者数 |
| 4 | `sepsis6h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院诊断为感染性休克患者总数 |
| 5 | `icu_cvc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用血管导管的ICU出院人次 |
| 6 | `icu_uc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用导尿管的ICU出院人次 |
| 7 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 8 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（当前时间(PAT.snapshot_at)） |
| 9 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 10 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 11 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | now() | ETL时间 |
| 13 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 14 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 15 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 省份地址代理键 |
| 16 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 城市地址代理键 |
| 17 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 区县地址代理键 |
| 18 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 19 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 20 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 21 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 22 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 23 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 24 | `icu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU患者人数 |
| 25 | `occ_bed_days` | numeric | — | 19 | 0 | 否 | 否 | — | ICU住院患者实际占用床日数 |
| 26 | `dvt_prophylaxis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行DVT预防的ICU患者人数 |
| 27 | `analgesia_assess_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行镇痛评估的ICU患者人数 |
| 28 | `sedation_assess_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行镇静评估的ICU患者人数 |
| 29 | `ards_prone_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU中重度ARDS患者中实施俯卧位通气治疗的人数 |
| 30 | `ards_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU中中重度ARDS患者人数 |
| 31 | `consciousness_assess_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU内完成意识评估的急性脑损伤患者人数 |
| 32 | `acute_brain_inj_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU急性脑损伤患者人数 |
| 33 | `en_48h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入住ICU超过48h的患者中48h内启动EN的患者人数 |
| 34 | `icu_over48h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入住ICU超过48h的患者人数 |
| 35 | `pre_abx_send_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 以治疗为目的使用抗菌药物前病原学送检的ICU患者人数 |
| 36 | `antibiotic_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物治疗的ICU患者人数 |
| 37 | `death_risk_sum` | numeric | — | 19 | 8 | 否 | 否 | — | ICU患者死亡危险性总和 |
| 38 | `death_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU患者死亡人数(含脑死亡,排除器官捐献) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
