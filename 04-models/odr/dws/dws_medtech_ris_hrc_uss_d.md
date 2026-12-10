# dws_medtech_ris_hrc_uss_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_ris_hrc_uss_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_超声人力统计 |
| 字段数 | 22 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `stat_date_at`, `report_detail_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `stat_date_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 报告时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 9 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 10 | `is_del` | integer | — | 32 | 0 | 否 | 否 | 0 | 逻辑删除 0:否 1:是 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | now() | 数据加载时间 |
| 14 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 报告明细标识 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码-冗余 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称-冗余 |
| 19 | `inspection_by_id` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查医生标识 |
| 20 | `inspection_by_no` | character varying | 64 | — | — | 否 | 否 | — | 检查医生编码 |
| 21 | `inspection_by_name` | character varying | 64 | — | — | 否 | 否 | — | 检查医生姓名 |
| 22 | `doctor_count` | numeric | — | 19 | 0 | 否 | 否 | 1 | 医师人次计数(默认1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，主键 sys_soid, hosp_scope_soid, stat_date_at, report_detail_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
