# ads_od_inp_discharged_drug_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_discharged_drug_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_出院患者用药汇总表 |
| 字段数 | 12 |
| 主键 | `time_key`, `dept_key`, `hospital_soid`, `sys_soid`, `hospital_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院科室维度键（来自discharged宽表） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `ddds_qty` | numeric | — | 19 | 4 | 否 | 否 | — | 出院患者用药DDD消耗量（SUM(ddds)，全部药品） |
| 8 | `ab_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院患者使用抗菌药物人次（SUM(antibiotic_person_flag)） |
| 9 | `ess_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院患者使用基本药物人次（SUM(ess_drug_person_flag)） |
| 10 | `ab_variety_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 住院使用抗菌药物品种数（患者级累计字段求和，非跨患者全局去重，口径见说明） |
| 11 | `ess_variety_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 出院患者使用基本药物品种数（患者级累计字段求和，非跨患者全局去重，口径见说明） |
| 12 | `ab_ddds_qty` | numeric | — | 19 | 4 | 否 | 否 | — | 出院患者抗菌药物DDD消耗量（SUM(ab_ddds)） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；12 列，主键 time_key, dept_key, hospital_soid, sys_soid, hospital_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
