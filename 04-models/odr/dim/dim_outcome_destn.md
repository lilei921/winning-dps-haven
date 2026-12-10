# dim_outcome_destn

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_outcome_destn` |
| 对象类型 | TABLE |
| 表注释 | dim_急诊急救（et）_患者去向 |
| 字段数 | 15 |
| 主键 | `outcome_destn_code` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | — |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `outcome_destn_key` | numeric | — | 19 | 0 | 否 | 是 | — | — |
| 6 | `outcome_destn_code` | character varying | 64 | — | — | 是 | 是 | — | — |
| 7 | `outcome_destn_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 8 | `outcome_destn_name` | character varying | 64 | — | — | 否 | 否 | — | — |
| 9 | `status` | smallint | — | 16 | 0 | 否 | 否 | — | — |
| 10 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 11 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 outcome_destn_code。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
