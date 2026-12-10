# dim_employee_x_dept

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_employee_x_dept` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_员工科室对应关系 |
| 字段数 | 18 |
| 主键 | `dept_no`, `employee_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 20 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID |
| 6 | `employee_no` | character varying | 64 | — | — | 是 | 是 | — | 员工编码 |
| 7 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 8 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 9 | `dept_no` | character varying | 64 | — | — | 是 | 是 | — | 科室编码 |
| 10 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 11 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态 |
| 12 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 病区所属医院ID |
| 13 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统ID |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源创建日期时间 |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源修改日期时间 |
| 16 | `start_day_id` | character varying | 8 | — | — | 否 | 否 | — | 拉链开始时间YYYYMMDD |
| 17 | `end_day_id` | character varying | 8 | — | — | 否 | 否 | — | 拉链结束时间YYYYMMDD |
| 18 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，主键 dept_no, employee_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
