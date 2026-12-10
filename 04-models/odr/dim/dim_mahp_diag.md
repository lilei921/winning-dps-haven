# dim_mahp_diag

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_mahp_diag` |
| 对象类型 | TABLE |
| 表注释 | dim_病案(mahp)_诊断信息 |
| 字段数 | 15 |
| 主键 | `mahp_diag_no`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `mahp_diag_key` | numeric | — | 19 | 0 | 否 | 是 | — | 病案诊断代码代理键 |
| 6 | `mahp_diag_no` | character varying | 64 | — | — | 是 | 是 | — | 病案诊断代码 |
| 7 | `mahp_diag_name` | character varying | 256 | — | — | 否 | 是 | — | 病案诊断名称 |
| 8 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 9 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统ID |
| 10 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 11 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 12 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 13 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 14 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 15 | `oper_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术并发症标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 mahp_diag_no, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
