# ads_od_outp_register_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_outp_register_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_门诊挂号汇总表 |
| 字段数 | 18 |
| 主键 | `hospital_soid`, `dept_key`, `sys_soid`, `doctor_key`, `register_type_key`, `hospital_key`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（挂号时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 挂号科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `doctor_key` | numeric | — | 19 | 0 | 是 | 是 | — | 挂号医生维度键 |
| 8 | `register_type_key` | numeric | — | 19 | 0 | 是 | 是 | — | 挂号类别维度键 |
| 9 | `reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊挂号人次 |
| 10 | `emer_triage_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊预检分诊人次 |
| 11 | `expert_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 专家门诊挂号人次 |
| 12 | `ordinary_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 普通门诊挂号人次 |
| 13 | `vip_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 特需门诊挂号人次 |
| 14 | `internet_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 互联网挂号人次 |
| 15 | `free_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 免费挂号人次 |
| 16 | `expert_weekend_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 专家周末门诊人次 |
| 17 | `revisit_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 复诊挂号人次 |
| 18 | `add_reg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号加号人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，主键 hospital_soid, dept_key, sys_soid, doctor_key, register_type_key, hospital_key, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
