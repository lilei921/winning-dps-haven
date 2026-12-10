# dws_immu_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_immu_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 免疫学人力配置快照表 |
| 字段数 | 16 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `snapshot_at`, `employee_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID (机构标识) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (系统标识) |
| 3 | `employee_no` | character varying | 64 | — | — | 是 | 是 | — | 员工编号 (业务主键) |
| 4 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 机构维度键 (关联dim_hospital) |
| 6 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医师代理键 (关联dim_doctor) |
| 7 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 所属科室代理键 (关联dim_dept) |
| 8 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 所属科室标识 |
| 9 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 所属科室编码 |
| 10 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 所属科室名称 |
| 11 | `snapshot_at` | date | — | — | — | 是 | 是 | — | 快照日期 (业务时间字段) |
| 12 | `immu_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 风湿免疫专科医师标志 (1:是,0:否; 执业范围为风湿免疫病学科) |
| 13 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 14 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 15 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 16 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；16 列，主键 sys_soid, hosp_scope_soid, snapshot_at, employee_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
