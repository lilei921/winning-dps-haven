# dws_thr_pdt_mon_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_pdt_mon_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_腹膜透析治疗室检测业务表 |
| 字段数 | 25 |
| 主键 | `monitor_item_code`, `check_id`, `sys_soid`, `hosp_scope_soid` |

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
| 12 | `pdt_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 透析科室代理键 |
| 13 | `pdt_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 14 | `pdt_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 15 | `pdt_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 16 | `check_id` | character varying | 64 | — | — | 是 | 是 | — | 检测记录标识 |
| 17 | `check_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检测时间 |
| 18 | `check_month` | character varying | 6 | — | — | 否 | 否 | — | 检测月份 |
| 19 | `stat_year` | character varying | 4 | — | — | 否 | 否 | — | 统计年度 |
| 20 | `monitor_item_code` | character varying | 64 | — | — | 是 | 是 | — | 监测项目代码 |
| 21 | `monitor_item_name` | character varying | 128 | — | — | 否 | 否 | — | 监测项目名称 |
| 22 | `air_colony_count` | numeric | — | 19 | 4 | 否 | 否 | — | 空气平均菌落数 |
| 23 | `surface_colony_count` | numeric | — | 19 | 4 | 否 | 否 | — | 物品表面平均菌落数 |
| 24 | `expected_check_month_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 应检月份标志 |
| 25 | `pd_room_sterile_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹膜透析治疗室消毒合格标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，主键 monitor_item_code, check_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
