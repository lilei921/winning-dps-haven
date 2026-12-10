# ads_inp_car_stemi_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_stemi_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-急性STEMI出院质控指标汇总表 |
| 字段数 | 32 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院日） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 13 | `car_stemi_total_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急性STEMI出院患者人数 |
| 14 | `car_stemi_total_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急性STEMI出院人次 |
| 15 | `car_stemi_ecg10_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 到院10分钟内完成12导联心电图检查的急性STEMI出院人次 |
| 16 | `car_stemi_asp1h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 到院1小时内给予阿司匹林治疗的急性STEMI出院人次 |
| 17 | `car_stemi_p2y12_1h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 到院1小时内给予P2Y12受体拮抗剂治疗的急性STEMI出院人次 |
| 18 | `car_stemi_onset24h_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内急性STEMI出院人次 |
| 19 | `car_stemi_onset24h_repf_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内接受再灌注治疗的急性STEMI出院人次 |
| 20 | `car_stemi_onset24h_dtd90_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内 DTD≤90 分钟的急性STEMI出院人次 |
| 21 | `car_stemi_onset24h_dtn30_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内 DTN≤30 分钟的急性STEMI出院人次 |
| 22 | `car_stemi_onset24h_throm_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内接受静脉溶栓治疗的急性STEMI出院人次 |
| 23 | `car_stemi_bb24h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 到院24小时内给予β受体阻滞剂治疗的急性STEMI出院人次 |
| 24 | `car_stemi_ucg_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间通过UCG评价LVEF的急性STEMI出院人次 |
| 25 | `car_stemi_asp_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用阿司匹林的急性STEMI出院人次 |
| 26 | `car_stemi_p2y12_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用P2Y12受体拮抗剂的急性STEMI出院人次 |
| 27 | `car_stemi_bb_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用β受体阻滞剂的急性STEMI出院人次 |
| 28 | `car_stemi_acei_arb_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用ACEI或ARB的急性STEMI出院人次 |
| 29 | `car_stemi_statin_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用他汀类药物的急性STEMI出院人次 |
| 30 | `car_stemi_inp_death_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院死亡的急性STEMI出院人次 |
| 31 | `car_stemi_30d_unplan_readmit_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院后30天内非计划再入院的急性STEMI出院人次 |
| 32 | `car_stemi_30d_death_after_dx_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 确诊30天内死亡的急性STEMI出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；32 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
