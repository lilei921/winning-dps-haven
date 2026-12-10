# ads_immu_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_immu_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_免疫学(immu)_免疫学人力资源快照表 |
| 字段数 | 15 |
| 主键 | `hospital_key`, `snapshot_at`, `employee_no`, `dept_key`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 机构维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间维度键 (YYYYMMDD) |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键 (所属科室) |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `employee_no` | character varying | 64 | — | — | 是 | 是 | — | 员工编号 |
| 8 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 9 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医师代理键 (关联dim_doctor) |
| 10 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 所属科室代理键 |
| 11 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 所属科室标识 |
| 12 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 所属科室编码 |
| 13 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 所属科室名称 |
| 14 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照日期 |
| 15 | `immu_doctor_qty` | numeric | — | 4 | 0 | 否 | 否 | — | 风湿免疫专科医师在岗标志 (1:在岗,0:不在岗) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 hospital_key, snapshot_at, employee_no, dept_key, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
