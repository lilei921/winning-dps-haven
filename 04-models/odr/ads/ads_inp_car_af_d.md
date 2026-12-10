# ads_inp_car_af_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_af_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-心房颤动汇总表 |
| 字段数 | 22 |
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
| 13 | `car_af_total_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 房颤出院患者人数（按 person_id 去重） |
| 14 | `car_af_total_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 房颤出院人次（就诊例次） |
| 15 | `car_af_vaf_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 瓣膜性房颤出院人次（vaf_flag=1） |
| 16 | `car_af_nvaf_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非瓣膜性房颤出院人次（nvaf_flag=1） |
| 17 | `car_af_nvaf_dis_acgl_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用抗凝药物的非瓣膜性房颤出院人次 |
| 18 | `car_af_vaf_dis_warfarin_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用华法林的瓣膜性房颤出院人次 |
| 19 | `car_af_bleed_risk_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行出血风险评估的房颤出院人次 |
| 20 | `car_af_nvaf_te_risk_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行血栓栓塞风险评估的非瓣膜性房颤出院人次 |
| 21 | `car_af_laac_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行左心耳封堵的房颤出院人次 |
| 22 | `car_af_laac_comp_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 左心耳封堵术发生并发症的房颤出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
