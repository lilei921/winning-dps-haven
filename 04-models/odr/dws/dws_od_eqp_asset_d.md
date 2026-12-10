# dws_od_eqp_asset_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_eqp_asset_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_设备资产主数据宽表 |
| 字段数 | 20 |
| 主键 | `sys_soid`, `equipment_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `equipment_id` | character varying | 64 | — | — | 是 | 是 | — | 设备标识 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 源系统标识 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 关联维度：DIM_HOSPITAL |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院源标识 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源端抽取时间 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 1:删除,0:有效 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 13 | `equipment_no` | character varying | 64 | — | — | 否 | 否 | — | 设备编码 |
| 14 | `equipment_name` | character varying | 128 | — | — | 否 | 否 | — | 设备名称 |
| 15 | `equipment_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 设备类型代理键 |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 归属科室代理键 关联维度：DIM_DEPT |
| 17 | `entry_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 建档时间 |
| 18 | `original_amount` | numeric | — | 18 | 2 | 否 | 否 | — | 设备原值金额 |
| 19 | `equipment_status_code` | character varying | 32 | — | — | 否 | 否 | — | 设备状态编码 |
| 20 | `equipment_status_name` | character varying | 128 | — | — | 否 | 否 | — | 设备状态名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 sys_soid, equipment_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
