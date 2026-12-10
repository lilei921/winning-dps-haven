# dws_hrc_pai_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hrc_pai_d` |
| 对象类型 | TABLE |
| 表注释 | dws_疼痛科人力资源快照表 |
| 字段数 | 23 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `stat_date_at`, `report_detail_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID，HOSP_SCOPE级数据标识 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，系统级数据标识 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码，医院业务编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID，医院SOID标识 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳，源表ETL时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源，数据来源标识 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，0:正常 1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间，数据流水创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间，数据流水修改时间 |
| 12 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键，关联dim_employee |
| 13 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识，员工源系统ID |
| 14 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码，员工业务编码 |
| 15 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称，员工姓名 |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，关联dim_dept |
| 17 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识，科室源系统ID |
| 18 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码，科室业务编码 |
| 19 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称，科室业务名称 |
| 20 | `stat_date_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 报告时间 |
| 21 | `fulltime_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职医师标志，1:疼痛科专职执业医师 0:否 |
| 22 | `fulltime_nur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职护士标志，1:疼痛科专职注册护士 0:否 |
| 23 | `pai_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科科室标志，1:DEPT_NAME为疼痛科 0:否 |
| 24 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 报告明细标识 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，主键 sys_soid, hosp_scope_soid, stat_date_at, report_detail_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
