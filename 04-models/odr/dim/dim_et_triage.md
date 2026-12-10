# dim_et_triage

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_et_triage` |
| 对象类型 | TABLE |
| 表注释 | dim_急诊分诊级别维度表 |
| 字段数 | 11 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `triage_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构机构编码 |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 7 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 1:是,0:否 |
| 8 | `triage_key` | numeric | — | 19 | 0 | 是 | 是 | — | 急诊分诊级别维度代理键 |
| 9 | `triage_code` | character varying | 64 | — | — | 否 | 否 | — | 急诊分诊级别维度代码 |
| 10 | `triage_no` | character varying | 64 | — | — | 否 | 否 | — | 急诊分诊级别维度编码 |
| 11 | `triage_name` | character varying | 128 | — | — | 否 | 否 | — | 急诊分诊级别维度名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；11 列，主键 sys_soid, hosp_scope_soid, triage_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
