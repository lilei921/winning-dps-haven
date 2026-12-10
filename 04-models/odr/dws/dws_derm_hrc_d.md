# dws_derm_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_derm_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 皮肤科人力快照表 |
| 字段数 | 18 |
| 主键 | `sys_soid`, `snapshot_at`, `hosp_scope_soid`, `emp_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID (主键组成部分) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (主键组成部分) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 (关联dim_hospital) |
| 4 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 5 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 6 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 7 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 8 | `emp_key` | numeric | — | 19 | 0 | 是 | 是 | — | 员工主键 (业务主键) |
| 9 | `emp_id` | character varying | 64 | — | — | 否 | 否 | — | 员工编号 (员工工号) |
| 10 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 (业务主键组成部分) |
| 11 | `emp_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 (员工姓名) |
| 12 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 (关联dim_dept) |
| 13 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 (所属科室名称) |
| 14 | `derm_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮肤科诊疗医师标志 (1:是,0:否; 主要从事皮肤科诊疗工作的医师) |
| 15 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 16 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 17 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 18 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，主键 sys_soid, snapshot_at, hosp_scope_soid, emp_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
