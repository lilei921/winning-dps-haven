# dim_service_item

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_service_item` |
| 对象类型 | TABLE |
| 表注释 | 项目服务信息 |
| 字段数 | 15 |
| 主键 | `hosp_scope_soid`, `service_item_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `service_item_key` | numeric | — | 19 | 0 | 否 | 是 | — | 开立项目代理键 |
| 6 | `service_item_id` | character varying | 64 | — | — | 是 | 是 | — | 开立项目ID |
| 7 | `service_item_no` | character varying | 64 | — | — | 否 | 是 | — | 开立项目代码 |
| 8 | `service_item_name` | character varying | 256 | — | — | 否 | 是 | — | 开立项目名称 |
| 9 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 10 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 11 | `source_service_item_no` | character varying | 64 | — | — | 否 | 否 | — | 原开立项目 |
| 12 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源 |
| 13 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 14 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 15 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 hosp_scope_soid, service_item_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
