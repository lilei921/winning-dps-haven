# ads_mahp_mra_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_mahp_mra_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_病案管理(mra)_病案管理人员工作负荷汇总表 |
| 字段数 | 15 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 8 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID |
| 9 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编号 |
| 10 | `employee_name` | character varying | 200 | — | — | 否 | 否 | — | 员工姓名 |
| 11 | `staff_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 人员类型代理键（1:住院病案管理 2:门诊病案管理 3:病案编码） |
| 12 | `actual_work_duration` | numeric | — | 19 | 4 | 否 | 否 | — | 实际工作月数 |
| 13 | `inp_actual_work_duration` | numeric | — | 19 | 4 | 否 | 否 | — | 住院病案管理人员实际工作月数 |
| 14 | `outp_actual_work_duration` | numeric | — | 19 | 4 | 否 | 否 | — | 门诊病案管理人员实际工作月数 |
| 15 | `mahp_actual_work_duration` | numeric | — | 19 | 4 | 否 | 否 | — | 病案编码人员实际工作月数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
