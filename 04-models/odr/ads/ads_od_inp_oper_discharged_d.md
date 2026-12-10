# ads_od_inp_oper_discharged_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_oper_discharged_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_手术患者出院汇总表 |
| 字段数 | 9 |
| 主键 | `sys_soid`, `hospital_key`, `hospital_soid`, `dept_key`, `time_key`, `oper_grade_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键（手术宽表） |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（出院时间discharged_at，取出院宽表） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院科室维度键（discharged_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识（手术宽表） |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识（手术宽表） |
| 7 | `oper_grade_key` | numeric | — | 19 | 0 | 是 | 是 | — | 手术分级维度键（oper_grade_key） |
| 8 | `surg_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者出院人次（手术记录×手术级别粒度COUNT(1)，台次口径） |
| 9 | `surg_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者住院死亡人次（JOIN出院宽表death_flag=1，台次口径） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；9 列，主键 sys_soid, hospital_key, hospital_soid, dept_key, time_key, oper_grade_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
