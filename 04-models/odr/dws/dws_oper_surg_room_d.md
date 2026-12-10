# dws_oper_surg_room_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_surg_room_d` |
| 对象类型 | TABLE |
| 表注释 | dws_手术麻醉(oper)_手术间明细数据 |
| 字段数 | 25 |
| 主键 | `snapshot_at`, `sys_soid`, `hosp_scope_soid`, `surg_room_no`, `surg_area_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `surg_room_id` | character varying | 64 | — | — | 否 | 否 | — | 手术间ID |
| 6 | `surg_room_no` | character varying | 64 | — | — | 是 | 是 | — | 手术间编码 |
| 7 | `surg_room_name` | character varying | 128 | — | — | 否 | 否 | — | 手术间名称 |
| 8 | `surg_area_id` | character varying | 64 | — | — | 否 | 否 | — | 手术室ID |
| 9 | `surg_area_no` | character varying | 64 | — | — | 是 | 是 | — | 手术室编码 |
| 10 | `surg_area_name` | character varying | 128 | — | — | 否 | 否 | — | 手术室名称 |
| 11 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 12 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 13 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 14 | `room_no` | character varying | 64 | — | — | 否 | 否 | — | 房间号 |
| 15 | `room_name` | character varying | 128 | — | — | 否 | 否 | — | 房间名称 |
| 16 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态 |
| 17 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 18 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 19 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 20 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 21 | `snapshot_at` | date | — | — | — | 是 | 是 | — | 数据快照时间（每天12点的快照数据） |
| 22 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 24 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 25 | `open_surg_room_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开放手术间标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，主键 snapshot_at, sys_soid, hosp_scope_soid, surg_room_no, surg_area_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
