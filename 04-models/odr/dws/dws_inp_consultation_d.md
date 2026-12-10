# dws_inp_consultation_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_consultation_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_住院会诊事件 |
| 字段数 | 38 |
| 主键 | `hosp_scope_soid`, `encounter_id`, `consultation_id`, `sys_soid` |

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
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 15 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `consultation_id` | character varying | 64 | — | — | 是 | 是 | — | 会诊标识 |
| 20 | `request_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 会诊申请时间 |
| 21 | `arrival_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 会诊到达时间 |
| 22 | `sign_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 会诊签章时间 |
| 23 | `consultation_complete_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 会诊完成时间 |
| 24 | `consultation_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 会诊类型代理键 |
| 25 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 26 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 27 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编号 |
| 28 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 29 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 30 | `req_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 31 | `req_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 32 | `req_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生姓名 |
| 33 | `emergency_consult_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急会诊标志 |
| 34 | `arrive_within_10m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 10分钟内到位标志 |
| 35 | `emergency_consult_order_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急会诊后开具医嘱标志 |
| 36 | `general_consult_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通会诊标志 |
| 37 | `complete_within_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 24小时内完成标志 |
| 38 | `general_consult_order_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通会诊后开具医嘱标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，主键 hosp_scope_soid, encounter_id, consultation_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
