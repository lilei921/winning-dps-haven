# dws_inp_lutx_fup_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_lutx_fup_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肺脏移植技术出院随访完成 |
| 字段数 | 29 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id`, `followup_at` |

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
| 14 | `followup_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 随访时间 |
| 15 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 16 | `followup_id` | character varying | 64 | — | — | 否 | 否 | — | 随访记录标识 |
| 17 | `follow_up_source` | character varying | 64 | — | — | 否 | 否 | — | 随访来源 |
| 18 | `followup_status_code` | character varying | 64 | — | — | 否 | 否 | — | 随访状态代码 |
| 19 | `lutx_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺脏移植手术标志 |
| 20 | `survival_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后6月存活标志 |
| 21 | `survival_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年存活标志 |
| 22 | `survival_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后3年存活标志 |
| 23 | `survival_5y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后5年存活标志 |
| 24 | `survival_10y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后10年存活标志 |
| 25 | `fup_window_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后满6月随访期标志 |
| 26 | `fup_window_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后满1年随访期标志 |
| 27 | `fup_window_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后满3年随访期标志 |
| 28 | `fup_window_5y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后满5年随访期标志 |
| 29 | `fup_window_10y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后满10年随访期标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，主键 hosp_scope_soid, sys_soid, encounter_id, followup_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
