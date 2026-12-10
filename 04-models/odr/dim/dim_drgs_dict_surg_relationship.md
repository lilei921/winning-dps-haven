# dim_drgs_dict_surg_relationship

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_drgs_dict_surg_relationship` |
| 对象类型 | TABLE |
| 表注释 | dim_诊断相关分组(drgs)_drgs手术组对照信息 |
| 字段数 | 15 |
| 主键 | `surg_code`, `drgs_type_code` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间 |
| 5 | `drgs_type_code` | character varying | 64 | — | — | 是 | 是 | — | DRGS分类代码 |
| 6 | `surg_code` | character varying | 64 | — | — | 是 | 是 | — | 手术代码 |
| 7 | `surg_name` | character varying | 256 | — | — | 否 | 是 | — | 手术名称 |
| 8 | `surg_type_code` | character varying | 32 | — | — | 否 | 否 | — | 手术类别代码 |
| 9 | `surg_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术类别名称 |
| 10 | `surg_level_code` | character varying | 32 | — | — | 否 | 否 | — | 手术等级代码 |
| 11 | `surg_level_name` | character varying | 64 | — | — | 否 | 否 | — | 手术等级名称 |
| 12 | `use_status_no` | character varying | 10 | — | — | 否 | 否 | — | 使用状态 |
| 13 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 15 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 surg_code, drgs_type_code。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
