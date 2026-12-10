# dws_den_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_den_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 口腔专业人力资源快照表 |
| 字段数 | 19 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `snapshot_at`, `employee_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键；关联员工/医生维度表 |
| 13 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识；员工源系统ID |
| 14 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码；员工业务编码 |
| 15 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称；员工姓名 |
| 16 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间；指标统计时间：当前时间；与清单事件时间字段 current_time 对应 |
| 17 | `dent_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DENT_DEPT_FLAG；1:是(口腔科科室标志),0:否; DICT物化:DICT_DEPT.科室类别 = 口腔科 |
| 18 | `licensed_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | LICENSED_DOCTOR_FLAG；1:是(医师执业标志),0:否; TAG物化:医师执业标志 |
| 19 | `licensed_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | LICENSED_NURSE_FLAG；1:是(护士执业标志),0:否; TAG物化:护士执业标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，主键 sys_soid, hosp_scope_soid, snapshot_at, employee_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
