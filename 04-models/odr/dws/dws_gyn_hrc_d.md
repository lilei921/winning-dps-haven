# dws_gyn_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_gyn_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | DWS层-妇科人力快照表 |
| 字段数 | 20 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `employee_id`, `snapshot_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是；快照表也必须包含 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键；关联dim_doctor |
| 13 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识；主键组成部分 |
| 14 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 15 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 16 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间；主键组成部分；取值:CURRENT_DATE-1 |
| 17 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键；关联dim_dept |
| 18 | `gyn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科科室标志；1:是(科室∈{妇科}),0:否; DICT物化:DICT_DEPT.科室 IN (妇科) |
| 19 | `gyn_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科执业医师标志；1:是(妇科+执业医师),0:否 |
| 20 | `gyn_onco_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科肿瘤专科医师标志；1:是(妇科肿瘤+执业医师),0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 sys_soid, hosp_scope_soid, employee_id, snapshot_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
