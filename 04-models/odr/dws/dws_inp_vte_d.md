# dws_inp_vte_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_vte_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(INP)_VTE风险评估与预防事实表 |
| 字段数 | 24 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid`, `vte_assess_id` |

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
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 15 | `vte_assess_id` | character varying | 64 | — | — | 是 | 是 | — | VTE评估标识 |
| 16 | `assess_at` | timestamp without time zone | — | — | — | 否 | 否 | — | VTE评估时间 |
| 17 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 18 | `vte_risk_level_code` | character varying | 64 | — | — | 否 | 否 | — | VTE风险等级代码 |
| 19 | `vte_assess_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE风险评估完成标志 |
| 20 | `vte_high_risk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE中高危标志 |
| 21 | `vte_prevent_appropriate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE恰当预防标志 |
| 22 | `vte_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受VTE风险评估标志 |
| 23 | `vte_prevent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采取VTE恰当预防措施标志 |
| 24 | `vte_highrisk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE风险评估为高危和/或中危标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，主键 encounter_id, sys_soid, hosp_scope_soid, vte_assess_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
