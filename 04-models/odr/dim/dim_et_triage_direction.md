# dim_et_triage_direction

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_et_triage_direction` |
| 对象类型 | TABLE |
| 表注释 | dim_急诊急救(et)_急诊分诊去向 |
| 字段数 | 21 |
| 主键 | `direction_code` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间戳 |
| 5 | `direction_key` | numeric | — | 19 | 0 | 否 | 是 | — | 分诊去向代理键 |
| 6 | `direction_category` | smallint | — | 16 | 0 | 否 | 否 | — | 分诊去向类别  1为自定义,2为诊疗区 |
| 7 | `direction_name` | character varying | 128 | — | — | 否 | 是 | — | 分诊去向名称 |
| 8 | `direction_code` | character varying | 64 | — | — | 是 | 是 | — | 分诊去向代码 |
| 9 | `value` | integer | — | 32 | 0 | 否 | 否 | — | 值 |
| 10 | `type` | smallint | — | 16 | 0 | 否 | 否 | — | 类型  分诊去向1，就诊去向2 |
| 11 | `dict_clin_area_id` | character varying | 64 | — | — | 否 | 否 | — | 诊疗区ID |
| 12 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区ID |
| 13 | `input_code` | character varying | 64 | — | — | 否 | 否 | — | 输入码 |
| 14 | `sort_index` | smallint | — | 16 | 0 | 否 | 否 | — | 排序 |
| 15 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 16 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 17 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 18 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 19 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源系统时间戳 |
| 20 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 21 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，主键 direction_code。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
