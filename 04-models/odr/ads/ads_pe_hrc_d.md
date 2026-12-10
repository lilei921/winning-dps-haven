# ads_pe_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_pe_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS层-健康体检人力资源快照表 |
| 字段数 | 19 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键（快照时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 8 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医院名称 |
| 9 | `snapshot_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 快照日期 |
| 10 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 人员维度键 |
| 11 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 人员标识 |
| 12 | `employee_no` | character varying | 32 | — | — | 否 | 否 | — | 人员编号 |
| 13 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 人员姓名 |
| 14 | `dept_code` | character varying | 32 | — | — | 否 | 否 | — | 科室代码 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `position_code` | character varying | 32 | — | — | 否 | 否 | — | 岗位编码 |
| 17 | `position_name` | character varying | 128 | — | — | 否 | 否 | — | 岗位名称 |
| 18 | `ultrasound_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声医师岗位标志（1:是,0:否） |
| 19 | `workday_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 工作日标志（1:是,0:否） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
