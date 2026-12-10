# dim_et_level

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_et_level` |
| 对象类型 | TABLE |
| 表注释 | dim_急诊急救(et)_急诊级别 |
| 字段数 | 17 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间戳 |
| 5 | `et_level_key` | numeric | — | 19 | 0 | 否 | 是 | — | 级别代理键 |
| 6 | `et_level_code` | character varying | 64 | — | — | 否 | 是 | — | 级别代码 |
| 7 | `et_level_name` | character varying | 64 | — | — | 否 | 是 | — | 级别名称 |
| 8 | `type` | character varying | 64 | — | — | 否 | 否 | — | 类型  1为分诊级别，2为护理级别 |
| 9 | `input_code` | character varying | 64 | — | — | 否 | 否 | — | 输入码 |
| 10 | `sort_index` | smallint | — | 16 | 0 | 否 | 否 | — | 排序 |
| 11 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 12 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 14 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 15 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源系统时间戳 |
| 16 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 17 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；17 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
