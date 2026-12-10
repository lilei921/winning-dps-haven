# dws_pub_opo_don_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_pub_opo_don_d` |
| 对象类型 | TABLE |
| 表注释 | dws_器官捐献(OPO)_器官捐献确认业务表 |
| 字段数 | 26 |
| 主键 | `donation_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者/供体标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 14 | `donation_id` | character varying | 64 | — | — | 是 | 是 | — | 器官捐献标识 |
| 15 | `report_id` | character varying | 64 | — | — | 否 | 否 | — | OPO报送记录标识 |
| 16 | `donation_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 捐献确认时间 |
| 17 | `procurement_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 器官获取完成时间 |
| 18 | `donation_status_code` | character varying | 64 | — | — | 否 | 否 | — | 捐献状态代码 |
| 19 | `donation_status_name` | character varying | 128 | — | — | 否 | 否 | — | 捐献状态名称 |
| 20 | `death_determination_type_code` | character varying | 64 | — | — | 否 | 否 | — | 死亡判定类型代码 |
| 21 | `death_determination_type_name` | character varying | 128 | — | — | 否 | 否 | — | 死亡判定类型名称 |
| 22 | `opo_donor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 器官捐献者标志 |
| 23 | `organ_procure_completed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 器官获取完成标志 |
| 24 | `dbd_donor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DBD来源捐献者标志 |
| 25 | `dcd_donor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DCD来源捐献者标志 |
| 26 | `dbcd_donor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DBCD来源捐献者标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 donation_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
