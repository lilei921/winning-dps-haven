# ads_od_inp_rescue_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_rescue_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_住院抢救危重汇总表 |
| 字段数 | 10 |
| 主键 | `sys_soid`, `time_key`, `hospital_key`, `ward_key`, `dept_key`, `hospital_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（出院时间discharged_at；2026-09-17由settlement_at更正） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院科室维度键（discharged_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `ward_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院病区维度键（discharged_ward_key） |
| 8 | `rescue_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院抢救人次（rescue_flag=1；2026-09-17源EMERG_TOTAL_CNT物化） |
| 9 | `rescue_suc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院抢救成功人次（rescue_success_flag=1；2026-09-17源EMERG_SUCC_CNT物化） |
| 10 | `critical_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院危重人次（critical_patient_flag=1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；10 列，主键 sys_soid, time_key, hospital_key, ward_key, dept_key, hospital_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
