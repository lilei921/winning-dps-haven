# dws_thr_ecm_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_ecm_trt_d` |
| 对象类型 | TABLE |
| 表注释 | dws_专科治疗(thr)_体外膜肺氧合技术ECMO治疗执行患者级业务表 |
| 字段数 | 45 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid`, `ecmo_run_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `ecmo_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | ECMO实施科室代理键 |
| 15 | `ecmo_dept_id` | character varying | 64 | — | — | 否 | 否 | — | ECMO实施科室标识 |
| 16 | `ecmo_dept_no` | character varying | 64 | — | — | 否 | 否 | — | ECMO实施科室编码 |
| 17 | `ecmo_dept_name` | character varying | 128 | — | — | 否 | 否 | — | ECMO实施科室名称 |
| 18 | `ecmo_run_id` | character varying | 64 | — | — | 是 | 是 | — | ECMO治疗记录标识 |
| 19 | `ecmo_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | ECMO治疗开始时间 |
| 20 | `ecmo_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | ECMO治疗结束时间 |
| 21 | `ecmo_duration_hours` | numeric | — | 19 | 4 | 否 | 否 | — | ECMO治疗时长小时数 |
| 22 | `ecmo_mode_code` | character varying | 64 | — | — | 否 | 否 | — | ECMO模式代码 |
| 23 | `ecmo_mode_name` | character varying | 128 | — | — | 否 | 否 | — | ECMO模式名称 |
| 24 | `va_ecmo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | V-A ECMO模式标志 |
| 25 | `vv_ecmo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | V-V ECMO模式标志 |
| 26 | `ecpr_mode_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECPR模式标志 |
| 27 | `ecmo_indication_code` | character varying | 64 | — | — | 否 | 否 | — | ECMO适应证代码 |
| 28 | `ecmo_indication_name` | character varying | 256 | — | — | 否 | 否 | — | ECMO适应证名称 |
| 29 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 30 | `ecmo_treatment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO治疗标志 |
| 31 | `ecmo_wean_at` | timestamp without time zone | — | — | — | 否 | 否 | — | ECMO撤除时间 |
| 32 | `wean_survive_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 撤除后48小时存活标志 |
| 33 | `pump_stop_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 停泵故障发生时间 |
| 34 | `cannulation_accident_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 置管意外发生时间 |
| 35 | `complication_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 主要并发症发生时间 |
| 36 | `ecmo_wean_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO有效撤除标志 |
| 37 | `circuit_air_entry_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 循环管路进气标志 |
| 38 | `pump_stop_failure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 停泵故障标志 |
| 39 | `cannulation_accident_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 置管意外标志 |
| 40 | `bleeding_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出血并发症标志 |
| 41 | `hemolysis_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 溶血并发症标志 |
| 42 | `thromboembolism_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血栓栓塞并发症标志 |
| 43 | `limb_ischemic_necrosis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 下肢缺血坏死标志 |
| 44 | `neuro_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经系统并发症标志 |
| 45 | `bloodstream_infection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血源性感染标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；45 列，主键 encounter_id, hosp_scope_soid, sys_soid, ecmo_run_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
