# dws_org_campus_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_org_campus_d` |
| 对象类型 | TABLE |
| 表注释 | dws_院区资源快照表 |
| 字段数 | 20 |
| 主键 | `sys_soid`, `campus_id`, `hosp_scope_soid`, `snapshot_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 院区快照时间 |
| 13 | `campus_id` | character varying | 64 | — | — | 是 | 是 | — | 院区标识 |
| 14 | `campus_no` | character varying | 64 | — | — | 否 | 否 | — | 院区编码 |
| 15 | `campus_name` | character varying | 128 | — | — | 否 | 否 | — | 院区名称 |
| 16 | `campus_type_code` | character varying | 64 | — | — | 否 | 否 | — | 院区类型代码 |
| 17 | `campus_type_name` | character varying | 128 | — | — | 否 | 否 | — | 院区类型名称 |
| 18 | `main_campus_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主院区标志 |
| 19 | `branch_campus_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分院区标志 |
| 20 | `active_campus_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效院区标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 sys_soid, campus_id, hosp_scope_soid, snapshot_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
