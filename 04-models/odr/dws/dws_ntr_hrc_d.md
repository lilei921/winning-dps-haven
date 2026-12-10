# dws_ntr_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_ntr_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_临床营养(ntr)_人力资源快照 |
| 字段数 | 23 |
| 主键 | `snapshot_at`, `hosp_scope_soid`, `sys_soid`, `employee_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联维度：dim_dept |
| 13 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 14 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 关联维度：dim_employee |
| 17 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识 |
| 18 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 19 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 20 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 指标统计时间:当前时间; ADS按月取日 |
| 21 | `ntr_nur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科注册护士标志 1:是,0:否; DICT物化:DICT_DEPT.DeptType∈营养科 |
| 22 | `ntr_md_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科执业医师标志 1:是,0:否; DICT+营养科医师TAG |
| 23 | `ntr_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科技师标志 1:是,0:否; DICT+营养科技师TAG |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，主键 snapshot_at, hosp_scope_soid, sys_soid, employee_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
