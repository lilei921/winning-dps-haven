# dim_ess_type

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_ess_type` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_就诊科目服务 |
| 字段数 | 19 |
| 主键 | `sys_soid`, `ess_type_no`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `ess_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 就诊科目服务代理键 |
| 6 | `ess_type_no` | character varying | 128 | — | — | 是 | 是 | — | 就诊科目服务编码 |
| 7 | `ess_type_name` | character varying | 128 | — | — | 否 | 是 | — | 就诊科目服务名称 |
| 8 | `gh_tj_a` | character varying | 50 | — | — | 否 | 否 | — | 统计维度a |
| 9 | `gh_tj_b` | character varying | 50 | — | — | 否 | 否 | — | 统计维度b |
| 10 | `gh_tj_c` | character varying | 50 | — | — | 否 | 否 | — | 统计维度c |
| 11 | `gh_tj_d` | character varying | 50 | — | — | 否 | 否 | — | 统计维度d |
| 12 | `gh_tj` | character varying | 50 | — | — | 否 | 否 | — | 统计维度 |
| 13 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统SOID |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 当前是否可用 |
| 15 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 16 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 17 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 18 | `ess_type_no_f5` | character varying | 128 | — | — | 否 | 否 | — | 就诊科目服务编码[标化结果] |
| 19 | `source_ess_type_no` | character varying | 128 | — | — | 否 | 否 | — | 原就诊科目服务编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，主键 sys_soid, ess_type_no, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
