# dws_icu_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_icu_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_重症医学(ICU)_人力资源快照 |
| 字段数 | 27 |
| 主键 | `sys_soid`, `report_detail_id`, `snapshot_at`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 2 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID |
| 3 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 4 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 5 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 7 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 8 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 9 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 10 | `emp_type` | character varying | 64 | — | — | 否 | 否 | — | 职工类别代码 |
| 11 | `emp_type_name` | character varying | 128 | — | — | 否 | 否 | — | 职工类别名称 |
| 12 | `full_time_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU全职标志 |
| 13 | `active_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效在岗标志 |
| 14 | `is_icu_doctor` | numeric | — | 4 | 0 | 否 | 否 | — | ICU专职医师标志 |
| 15 | `is_icu_nurse` | numeric | — | 4 | 0 | 否 | 否 | — | ICU专职护士标志 |
| 16 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 17 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 18 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 19 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 20 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 21 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 22 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 23 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 26 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 27 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 报告明细id |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，主键 sys_soid, report_detail_id, snapshot_at, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
