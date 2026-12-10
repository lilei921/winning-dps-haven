# dim_diag

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_diag` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_诊断 |
| 字段数 | 17 |
| 主键 | `diag_no`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `diag_key` | numeric | — | 19 | 0 | 否 | 是 | — | 诊断代码代理键 |
| 6 | `diag_no` | character varying | 64 | — | — | 是 | 是 | — | 诊断代码 |
| 7 | `diag_name` | character varying | 256 | — | — | 否 | 是 | — | 诊断名称 |
| 8 | `medinsur_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 医保诊断代码 |
| 9 | `medinsur_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 医保诊断名称 |
| 10 | `record_status` | numeric | — | 19 | 0 | 否 | 否 | — | 记录状态 |
| 11 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 当前是否可用 |
| 12 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 13 | `stat_standard_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 14 | `stat_standard_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 15 | `stat_standard_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 16 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 17 | `source_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 原诊断代码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；17 列，主键 diag_no, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
