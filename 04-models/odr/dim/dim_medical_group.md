# dim_medical_group

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medical_group` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_诊疗组 |
| 字段数 | 20 |
| 主键 | `medical_group_no`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊疗组代理键 |
| 6 | `medical_group_no` | character varying | 64 | — | — | 是 | 是 | — | 诊疗组代码 |
| 7 | `medical_group_name` | character varying | 128 | — | — | 否 | 否 | — | 诊疗组名称 |
| 8 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 9 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室代码 |
| 10 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 11 | `record_status` | numeric | — | 19 | 0 | 否 | 否 | — | 记录状态 |
| 12 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统ID |
| 13 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 14 | `stat_standard_medical_group_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 15 | `stat_standard_medical_group_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 16 | `stat_standard_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 17 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 18 | `medical_group_no_f5` | character varying | 128 | — | — | 否 | 否 | — | 诊疗组代码[标化结果] |
| 19 | `source_medical_group_no` | character varying | 128 | — | — | 否 | 否 | — | 原诊疗组代码 |
| 20 | `source_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 原科室代码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 medical_group_no, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
