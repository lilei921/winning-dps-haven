# ads_hai_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_hai_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医院感染(hai)_感控人力资源日快照 |
| 字段数 | 26 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照日期） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 院区范围标识 |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 14 | `src_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表数据加载时间 |
| 15 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识 |
| 16 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编号 |
| 17 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 18 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 19 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `employee_type_code` | character varying | 64 | — | — | 否 | 否 | — | 员工类别代码 |
| 23 | `employee_type_name` | character varying | 128 | — | — | 否 | 否 | — | 员工类别名称 |
| 24 | `profession_code` | character varying | 64 | — | — | 否 | 否 | — | 职称代码 |
| 25 | `profession_name` | character varying | 128 | — | — | 否 | 否 | — | 职称名称 |
| 26 | `ipc_fulltime_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感控全职人员标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
