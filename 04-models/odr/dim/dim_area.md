# dim_area

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_area` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_地域信息 |
| 字段数 | 17 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `area_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `area_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址代理键 |
| 6 | `area_no` | character varying | 64 | — | — | 是 | 是 | — | 地址编码 |
| 7 | `area_name` | character varying | 100 | — | — | 否 | 是 | — | 地址名称 |
| 8 | `area_level` | numeric | — | 19 | 0 | 否 | 否 | — | 地址层级 |
| 9 | `parent_area_no` | character varying | 64 | — | — | 否 | 否 | — | 父层级编码 |
| 10 | `is_entity` | numeric | — | 19 | 0 | 否 | 否 | — | 是否实体 |
| 11 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统ID |
| 12 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 13 | `area_code` | character varying | 64 | — | — | 否 | 否 | — | 地址代码-436644 |
| 14 | `parent_area_code` | character varying | 64 | — | — | 否 | 否 | — | 父层级代码 |
| 15 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 16 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 17 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；17 列，主键 hosp_scope_soid, sys_soid, area_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
