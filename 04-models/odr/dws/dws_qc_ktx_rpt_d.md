# dws_qc_ktx_rpt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_qc_ktx_rpt_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肾脏移植技术质控手术数据上报业务表 |
| 字段数 | 23 |
| 主键 | `report_id`, `sys_soid`, `encounter_id`, `hosp_scope_soid` |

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
| 14 | `report_id` | character varying | 64 | — | — | 是 | 是 | — | 上报记录标识 |
| 15 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 上报时间 |
| 16 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 17 | `report_source` | character varying | 64 | — | — | 否 | 否 | — | 上报来源 |
| 18 | `data_completeness_score` | numeric | — | 19 | 4 | 否 | 否 | — | 手术数据上报完整度得分 |
| 19 | `data_truth_score` | numeric | — | 19 | 4 | 否 | 否 | — | 手术数据真实性得分 |
| 20 | `filled_param_count` | numeric | — | 19 | 4 | 否 | 否 | — | 每例实际录入重要参数数量 |
| 21 | `required_param_count` | numeric | — | 19 | 4 | 否 | 否 | — | 每例规定录入重要参数总数 |
| 22 | `ktx_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾脏移植手术标志 |
| 23 | `report_within_72h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 72小时内及时报送标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，主键 report_id, sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
