# dws_oph_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oph_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_眼科(oph)_人力资源快照表 |
| 字段数 | 21 |
| 主键 | `employee_id`, `snapshot_at`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 1:是,0:否 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 人员代理键 关联维度：dim_employee |
| 13 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 人员标识 业务主键 |
| 14 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 工号 |
| 15 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 16 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 业务主键 |
| 17 | `licensed_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执业注册医师标志 1:是,0:否 |
| 18 | `licensed_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执业注册护士标志 1:是,0:否 |
| 19 | `licensed_optometrist_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执业注册视光师标志 1:是,0:否 |
| 20 | `oph_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼科科室标志 1:是,0:否 |
| 21 | `orbit_specialist_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼眶病专家标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，主键 employee_id, snapshot_at, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
