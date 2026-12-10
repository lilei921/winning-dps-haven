# ads_inp_obs_maternal_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_obs_maternal_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_产科孕产妇出院汇总表，统计分娩孕周≥28周孕产妇的出院相关指标 |
| 字段数 | 37 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 8 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 9 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 10 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `deliv_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩产妇人次（分娩孕周≥28周） |
| 18 | `csec_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产分娩产妇人次（分娩孕周≥28周） |
| 19 | `vaginal_deliv_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道分娩产妇人次（分娩孕周≥28周） |
| 20 | `assist_vaginal_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道助产分娩产妇人次（分娩孕周≥28周） |
| 21 | `spont_vaginal_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 自然分娩产妇人次（已合并至阴道分娩指标） |
| 22 | `preterm_deliv_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早产分娩产妇人次（28周≤分娩孕周<37周） |
| 23 | `fullterm_deliv_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 足月分娩产妇人次（分娩孕周≥37周） |
| 24 | `macrosomia_deliv_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 巨大儿分娩产妇人次（出生体重≥4000g） |
| 25 | `postpartum_hem_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 产后出血产妇人次 |
| 26 | `severe_puerp_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重产褥疾病产妇人次 |
| 27 | `puerp_infect_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 产褥感染产妇人次 |
| 28 | `abruptio_plac_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胎盘早剥产妇人次 |
| 29 | `unplan_reop_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划再次手术产妇人次 |
| 30 | `primipara_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 初产妇分娩人次（分娩孕周≥28周，初产妇） |
| 31 | `primipara_csec_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 初产妇剖宫产分娩人次（分娩孕周≥28周，初产妇） |
| 32 | `vaginal_anes_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 实施椎管内麻醉的阴道分娩产妇人次（分娩孕周≥28周，阴道分娩，椎管内麻醉） |
| 33 | `early_preterm_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期早产产妇人次（28周≤分娩孕周<34周） |
| 34 | `pph_trans_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重产后出血输血治疗人次（严重产后出血，输血） |
| 35 | `severe_pph_pat_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重产后出血患者人次（严重产后出血） |
| 36 | `maternal_dth_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕产妇死亡人次（孕产妇死亡标志） |
| 37 | `hysterectomy_psn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 妊娠相关子宫切除人次（子宫切除标志） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
