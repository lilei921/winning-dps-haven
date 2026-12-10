# dws_medtech_lis_iqc_cv_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_lis_iqc_cv_d` |
| 对象类型 | TABLE |
| 表注释 | DWS_医技(medtech)_检验项目室内质控变异系数 |
| 字段数 | 36 |
| 主键 | `sys_soid`, `report_detail_id`, `stat_date_at`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否 1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 报告明细标识 |
| 13 | `stat_date_at` | date | — | — | — | 是 | 是 | — | 统计日期（检测时间；月报取当月1日） |
| 14 | `stat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 统计报告类型编码 01:日报,02:月报,03:年报,09:其它 |
| 15 | `stat_type_name` | character varying | 64 | — | — | 否 | 否 | — | 统计报告类型名称 |
| 16 | `stat_source_no` | character varying | 64 | — | — | 否 | 否 | — | 统计数据来源编码 |
| 17 | `stat_source_name` | character varying | 64 | — | — | 否 | 否 | — | 统计数据来源名称 |
| 18 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告刷新时间戳 |
| 19 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，关联dim_dept |
| 20 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 21 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 22 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 23 | `inst_id` | character varying | 64 | — | — | 否 | 否 | — | 仪器标识，关联dim_lis_instrument.LIS_INSTRUMENT_ID |
| 24 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器代码 |
| 25 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器名称 |
| 26 | `item_id` | character varying | 64 | — | — | 否 | 否 | — | 检验项目标识 |
| 27 | `item_no` | character varying | 64 | — | — | 否 | 否 | — | 检验项目编码 |
| 28 | `item_name` | character varying | 128 | — | — | 否 | 否 | — | 检验项目名称 |
| 29 | `level_no` | character varying | 20 | — | — | 否 | 否 | — | 偏差水平编码 1:低,2:中,3:高 |
| 30 | `level_name` | character varying | 20 | — | — | 否 | 否 | — | 偏差水平名称 低/中/高 |
| 31 | `target_value` | numeric | — | 9 | 2 | 否 | 否 | — | 目标值（CV要求值） |
| 32 | `avgcv_value` | numeric | — | 9 | 2 | 否 | 否 | — | 平均CV值 |
| 33 | `cv_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变异系数有要求标志 1:是,0:否 |
| 34 | `cv_over_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变异系数超过要求标志 1:是,0:否 |
| 35 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 1:是,0:否 |
| 36 | `iqc_req_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 应开展室内质控标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，主键 sys_soid, report_detail_id, stat_date_at, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
