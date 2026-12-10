# ads_medtech_ris_inst_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_ris_inst_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_检查仪器 |
| 字段数 | 25 |
| 主键 | `time_key`, `exam_inst_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键 |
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
| 14 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码-冗余 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称-冗余 |
| 18 | `exam_inst_id` | character varying | 64 | — | — | 是 | 是 | — | 检查仪器ID |
| 19 | `exam_inst_no` | character varying | 64 | — | — | 否 | 否 | — | 检查仪器编码 |
| 20 | `exam_inst_name` | character varying | 128 | — | — | 否 | 否 | — | 检查仪器名称 |
| 21 | `uss_inst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声仪器标识 |
| 22 | `inspection_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 质检日期 |
| 23 | `next_inspection_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 下次质检日期 |
| 24 | `inspection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质检标识 |
| 25 | `uss_inst_in_use_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03031518 机构在用的超声仪器数（仅同快照累计） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，主键 time_key, exam_inst_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
