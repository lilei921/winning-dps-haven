# dws_medtech_pis_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_pis_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_病理人力 |
| 字段数 | 22 |
| 主键 | `employee_id`, `snapshot_at`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid 业务主键3 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 业务主键4 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 0:有效,1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 |
| 13 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 14 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识 |
| 15 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 16 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 17 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 18 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 19 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 20 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 21 | `full_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职技术人员标志 |
| 22 | `full_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职医师人员标志 |
| 23 | `pathology_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理科室标志；1:是(病理科室标志),0:否; DICT物化:DICT_DEPT 包含 病理科 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，主键 employee_id, snapshot_at, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
