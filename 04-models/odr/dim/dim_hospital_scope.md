# dim_hospital_scope

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_hospital_scope` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_医疗机构 |
| 字段数 | 9 |
| 主键 | `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_key` | numeric | — | 19 | 0 | 否 | 是 | — | 集团医院代理键 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 集团医院代码 |
| 3 | `hosp_scope_name` | character varying | 64 | — | — | 否 | 否 | — | 集团医院名称 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 6 | `short_name` | character varying | 50 | — | — | 否 | 否 | — | 简称 |
| 7 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 8 | `hosp_scope_no` | character varying | 64 | — | — | 否 | 否 | — | 集团医院代码(冗) |
| 9 | `hospital_scope_no_f5` | character varying | 32 | — | — | 否 | 否 | — | 集团医院代码[标化结果] |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；9 列，主键 hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
