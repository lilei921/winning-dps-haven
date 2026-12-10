# dim_medicine_storage

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medicine_storage` |
| 对象类型 | TABLE |
| 表注释 | dim_药事(med)_药房(药库) |
| 字段数 | 14 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `medicine_storage_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `medicine_storage_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药房代理键 |
| 6 | `medicine_storage_no` | character varying | 128 | — | — | 是 | 是 | — | 药房编码 |
| 7 | `medicine_storage_name` | character varying | 128 | — | — | 否 | 否 | — | 药房名称 |
| 8 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 当前是否可用 |
| 9 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 10 | `medicine_storage_id` | character varying | 64 | — | — | 否 | 否 | — | 药房标识 |
| 11 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 12 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 13 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 14 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，主键 sys_soid, hosp_scope_soid, medicine_storage_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
