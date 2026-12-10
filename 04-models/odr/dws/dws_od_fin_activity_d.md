# dws_od_fin_activity_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_fin_activity_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_财务活动宽表 |
| 字段数 | 21 |
| 主键 | `hosp_scope_soid`, `fin_activity_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；数据库主键；粒度：一行一个核算期间财务项目 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一个核算期间财务项目 |
| 3 | `accounting_period` | character varying | 16 | — | — | 否 | 否 | — | 会计期间；数据库主键；粒度：一行一个核算期间财务项目 |
| 4 | `fin_item_id` | character varying | 64 | — | — | 否 | 否 | — | 财务项目标识；数据库主键；粒度：一行一个核算期间财务项目 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；数据库实际字段 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；数据库实际字段 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；数据库实际字段 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间；数据库实际字段 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间；数据库实际字段 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 14 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键；数据库实际字段 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识；数据库实际字段 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码；数据库实际字段 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称；数据库实际字段 |
| 18 | `amount` | numeric | — | 18 | 2 | 否 | 否 | — | 金额；数据库实际字段 |
| 19 | `medical_activity_exp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗活动费用标志；1:是,0:否 |
| 27 | `fin_activity_id` | character varying | 64 | — | — | 是 | 是 | — | — |
| 28 | `acct_date` | date | — | — | — | 否 | 否 | — | 入账日期（源 ACCT_DATE，财务日清对账统计日） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，主键 hosp_scope_soid, fin_activity_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
