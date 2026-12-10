# ads_medtech_end_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_end_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_消化内镜人力资源信息 |
| 字段数 | 21 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 统计时间（快照时间，WNBI_DATE(SNAPSHOT_AT)） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志(0:否,1:是) |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 13 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 14 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 15 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 16 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 17 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 18 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识 |
| 19 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 20 | `endo_center_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化内镜中心科室标志(1:是,0:否) |
| 21 | `fulltime_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职医师标志(1:是,0:否) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
