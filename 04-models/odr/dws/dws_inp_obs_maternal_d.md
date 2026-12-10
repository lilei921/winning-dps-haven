# dws_inp_obs_maternal_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_obs_maternal_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(inp)_产科分娩产妇信息 |
| 字段数 | 52 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：DIM_HOSPITAL |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 16 | `birth_date` | date | — | — | — | 否 | 否 | — | 出生日期 |
| 17 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 18 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 19 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 20 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 21 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 22 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 23 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 24 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 25 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 主要统计时间 |
| 26 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 27 | `gestational_week` | numeric | — | 16 | 0 | 否 | 否 | — | 分娩孕周 |
| 28 | `parity` | numeric | — | 16 | 0 | 否 | 否 | — | 产次 既往分娩次数 |
| 29 | `gravidity` | numeric | — | 16 | 0 | 否 | 否 | — | 孕次 本次妊娠为第几次怀孕 |
| 30 | `delivery_mode_code` | character varying | 32 | — | — | 否 | 否 | — | 分娩方式代码 |
| 31 | `delivery_mode_name` | character varying | 128 | — | — | 否 | 否 | — | 分娩方式名称 |
| 32 | `anesthesia_mode_code` | character varying | 32 | — | — | 否 | 否 | — | 麻醉方式代码 |
| 33 | `anesthesia_mode_name` | character varying | 128 | — | — | 否 | 否 | — | 麻醉方式名称 |
| 34 | `blood_loss_24h_ml` | numeric | — | 16 | 0 | 否 | 否 | — | 分娩24小时出血量 单位：ml |
| 35 | `gestational_week_ge28_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分娩孕周≥28周标志 1:是,0:否 |
| 36 | `primipara_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初产妇标志 1:是（产次=0）,0:否 |
| 37 | `cesarean_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 剖宫产标志 1:是（分娩方式为剖宫产）,0:否 |
| 38 | `vaginal_delivery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阴道分娩标志 1:是（自然分娩/胎吸/产钳/臀位助产）,0:否 |
| 39 | `conversion_to_csec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中转剖宫产标志 1:是（阴道分娩过程中转为剖宫产）,0:否 |
| 40 | `spinal_anesthesia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 椎管内麻醉标志 1:是（麻醉方式为椎管内麻醉）,0:否 |
| 41 | `preterm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早产标志 1:是（分娩孕周在28～36⁺⁶周）,0:否 |
| 42 | `early_preterm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期早产标志 1:是（分娩孕周在28～33⁺⁶周）,0:否 |
| 43 | `severe_pph_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重产后出血标志 1:是（分娩24h内出血量≥1000ml）,0:否 |
| 44 | `blood_transfusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血治疗标志 1:是（实施输血治疗含自体输血）,0:否 |
| 45 | `maternal_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 孕产妇死亡标志 1:是（孕期至产后42d内因各种原因死亡）,0:否 |
| 46 | `pregnancy_hysterectomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妊娠相关子宫切除标志 1:是（妊娠相关因素导致子宫切除，排除妇科肿瘤）,0:否 |
| 47 | `unplanned_reop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 产后或术后非计划再次手术标志 1:是（同一次住院期间产后/术后重返手术室计划外再次手术含介入）,0:否 |
| 48 | `macrosomia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 巨大儿标志 1:是（出生体重≥4000g）,0:否 |
| 49 | `severe_puerperal_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重产褥疾病标志 1:是（发生严重产褥疾病）,0:否 |
| 50 | `puerperal_infection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 产褥感染标志 1:是（发生产褥感染）,0:否 |
| 51 | `abruptio_placentae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胎盘早剥标志 1:是（发生胎盘早剥）,0:否 |
| 52 | `delivery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 分娩时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；52 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
