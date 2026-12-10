# dws_thr_ecm_eqp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_ecm_eqp_d` |
| 对象类型 | TABLE |
| 表注释 | dws_专科治疗(thr)_体外膜肺氧合技术ECMO设备组件使用业务表 |
| 字段数 | 30 |
| 主键 | `ecmo_run_id`, `hosp_scope_soid`, `sys_soid`, `encounter_id`, `component_id` |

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
| 14 | `ecmo_run_id` | character varying | 64 | — | — | 是 | 是 | — | ECMO治疗记录标识 |
| 15 | `component_id` | character varying | 64 | — | — | 是 | 是 | — | 设备组件实例标识 |
| 16 | `component_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 设备组件启用时间 |
| 17 | `component_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 设备组件终止时间 |
| 18 | `component_type_code` | character varying | 64 | — | — | 否 | 否 | — | 设备组件类型代码 |
| 19 | `component_type_name` | character varying | 128 | — | — | 否 | 否 | — | 设备组件类型名称 |
| 20 | `component_lot_no` | character varying | 128 | — | — | 否 | 否 | — | 设备组件批号 |
| 21 | `component_status_code` | character varying | 64 | — | — | 否 | 否 | — | 设备组件状态代码 |
| 22 | `device_event_id` | character varying | 64 | — | — | 否 | 否 | — | 设备事件标识 |
| 23 | `device_event_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 设备事件发生时间 |
| 24 | `ecmo_component_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO设备组件使用标志 |
| 25 | `oxygenator_component_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 氧合器组件标志 |
| 26 | `pump_head_component_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泵头组件标志 |
| 27 | `circuit_component_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 管路组件标志 |
| 28 | `oxygenator_failure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 氧合器故障标志 |
| 29 | `pump_head_failure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泵头故障标志 |
| 30 | `circuit_dislodgement_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 意外脱管标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；30 列，主键 ecmo_run_id, hosp_scope_soid, sys_soid, encounter_id, component_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
