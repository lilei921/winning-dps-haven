# dim_mahp_disease_set

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_mahp_disease_set` |
| 对象类型 | TABLE |
| 表注释 | dim_病案(mahp)_病种设置 |
| 字段数 | 15 |
| 主键 | `disease_set_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `disease_set_id` | numeric | — | 19 | 0 | 否 | 否 | — | 代码 |
| 6 | `disease_set_name` | character varying | 200 | — | — | 否 | 是 | — | 名称 |
| 7 | `disease_set_type` | numeric | — | 19 | 0 | 否 | 否 | — | 类别 |
| 8 | `parent_disease_set_id` | character varying | 20 | — | — | 否 | 否 | — | 所属的上级id |
| 9 | `spec_set_value` | character varying | 100 | — | — | 否 | 否 | — | 特殊设置值 |
| 10 | `oper_code` | character varying | 100 | — | — | 否 | 否 | — | 包含的手术代码 |
| 11 | `disease_set_key` | numeric | — | 19 | 0 | 否 | 是 | — | 病案病种代理键 |
| 12 | `disease_set_no` | character varying | 64 | — | — | 是 | 是 | — | 病案病种编码 |
| 13 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 15 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 disease_set_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
