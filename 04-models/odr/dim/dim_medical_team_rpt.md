# dim_medical_team_rpt

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medical_team_rpt` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_报表-医疗组构成情况 |
| 字段数 | 25 |
| 主键 | `sys_soid`, `hospital_soid`, `medical_team_rpt_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medical_team_rpt_id` | character varying | 64 | — | — | 是 | 是 | — | 医疗组报告ID |
| 2 | `medical_team_rpt_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗组报告代码 |
| 3 | `start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开始时间 |
| 4 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 结束时间 |
| 5 | `medical_team_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗组ID |
| 6 | `medical_team_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗组代码 |
| 7 | `medical_team_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗组名称 |
| 8 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 职工id |
| 9 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 职工代码 |
| 10 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 职工名称 |
| 11 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室id |
| 12 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室代码 |
| 13 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 14 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗组标准编码 |
| 15 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗组标准名称 |
| 16 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区代码 |
| 17 | `is_current` | character varying | 64 | — | — | 否 | 否 | — | 启用状态 |
| 18 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院 |
| 19 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统id |
| 20 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 是否删除 |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 23 | `source_table_created_at` | character varying | 64 | — | — | 否 | 否 | — | 源创建时间 |
| 24 | `local_table_created_at` | character varying | 64 | — | — | 否 | 否 | — | 本地创建时间 |
| 25 | `is_sync` | character varying | 8 | — | — | 否 | 否 | '0'::character varying | 是否同步 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，主键 sys_soid, hospital_soid, medical_team_rpt_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
