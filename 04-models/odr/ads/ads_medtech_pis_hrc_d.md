# ads_medtech_pis_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_pis_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医技病理_病理专业-人力资源表 |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID 业务主键4 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid 业务主键3 |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 12 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识 |
| 13 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 14 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `full_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职技术人员标志 |
| 19 | `full_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职医师人员标志 |
| 20 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 0:有效,1:删除 |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 23 | `pathology_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理科室标志 1:是(病理科室标志),0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
