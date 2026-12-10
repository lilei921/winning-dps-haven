# ads_ntr_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_ntr_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_临床营养(ntr)_人力资源人员快照明细表 |
| 字段数 | 21 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编号 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 13 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 14 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 15 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 16 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识（人员去重业务主键） |
| 17 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编号 |
| 18 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 19 | `ntr_nur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科注册护士标志 |
| 20 | `ntr_md_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科执业医师标志 |
| 21 | `ntr_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科技师标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
