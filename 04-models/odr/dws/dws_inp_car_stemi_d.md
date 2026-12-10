# dws_inp_car_stemi_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_car_stemi_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_急性ST段抬高型心肌梗死日粒度业务表 |
| 字段数 | 58 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `pat_age` | numeric | — | 4 | 0 | 否 | 否 | — | 患者年龄 |
| 15 | `pat_gender` | character varying | 16 | — | — | 否 | 否 | — | 患者性别 |
| 16 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 17 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 18 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 19 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 20 | `admit_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 21 | `admit_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 入院科室标识 |
| 22 | `admit_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编码 |
| 23 | `admit_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 入院科室名称 |
| 24 | `disch_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 25 | `disch_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 26 | `disch_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 27 | `disch_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 28 | `attending_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 29 | `attending_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医生标识 |
| 30 | `attending_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医生工号 |
| 31 | `attending_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医生姓名 |
| 32 | `primary_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主诊断代理键 |
| 33 | `primary_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断代码 |
| 34 | `primary_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 主诊断名称 |
| 35 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 36 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 37 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 38 | `stemi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性ST段抬高型心肌梗死标志 |
| 39 | `stemi_ecg10_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 到院10分钟内完成12导联心电图检查标志 |
| 40 | `stemi_asp1h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 到院1小时内阿司匹林治疗标志 |
| 41 | `stemi_p2y12_1h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 到院1小时内P2Y12受体拮抗剂治疗标志 |
| 42 | `stemi_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内标志 |
| 43 | `stemi_24h_repf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 再灌注治疗标志 |
| 44 | `stemi_24h_throm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉溶栓治疗标志 |
| 45 | `stemi_24h_dtd90_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内且 DTD（到院至再灌注）≤90 分钟标志（1是/0否） |
| 46 | `stemi_24h_throm_dtn30_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内静脉溶栓且 DTN（到院至溶栓给药）≤30 分钟标志（1是/0否） |
| 47 | `stemi_bb24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 到院24小时内β受体阻滞剂治疗标志 |
| 48 | `stemi_ucg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间UCG评价LVEF标志 |
| 49 | `stemi_asp_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院阿司匹林使用标志 |
| 50 | `stemi_p2y12_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院P2Y12受体拮抗剂使用标志 |
| 51 | `stemi_bb_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院β受体阻滞剂使用标志 |
| 52 | `stemi_statin_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院他汀类药物使用标志 |
| 53 | `stemi_30d_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 确诊30天内死亡标志 |
| 54 | `stemi_30d_readmit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院后30天内非计划再入院标志 |
| 55 | `stemi_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院死亡标志 |
| 56 | `stemi_disch_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院方式为死亡标志 |
| 57 | `stemi_acei_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院acei使用标志 |
| 58 | `stemi_arb_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院arb使用标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；58 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
