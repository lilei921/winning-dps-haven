# ads_pha_opem_settle_fee_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_pha_opem_settle_fee_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_药剂分析(pha)_门急诊收费结算费用汇总表 |
| 字段数 | 13 |
| 主键 | `hospital_soid`, `hospital_key`, `time_key`, `dept_key`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（结算时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键（收费执行科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `op_chg_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门诊收费金额（encounter_type_key=10） |
| 8 | `em_chg_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 急诊收费金额（encounter_type_key=3） |
| 9 | `opem_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊药品费用（drug_flag=1） |
| 10 | `opem_hdrug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊中草药费用（tcmherb_flag=1） |
| 11 | `opem_cdrug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊中成药费用（tcmpat_flag=1） |
| 12 | `opem_nedl_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊基药费用（ess_drug_flag=1） |
| 13 | `opem_ab_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊抗菌药物费用（antibiotic_flag=1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；13 列，主键 hospital_soid, hospital_key, time_key, dept_key, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
