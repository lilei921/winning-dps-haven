# ads_pha_inp_discharge_drug_dc

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_pha_inp_discharge_drug_dc` |
| 对象类型 | TABLE |
| 表注释 | ADS_药剂分析(pha)_出院归口住院用药去重明细表 |
| 字段数 | 12 |
| 主键 | `sys_soid`, `hospital_soid`, `time_key`, `cli_order_item_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（关联取得的出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（出院科室discharged_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱明细标识（明细行主键） |
| 8 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 出院就诊标识（出院基本药物/抗菌药物使用人次去重键，BI层COUNT DISTINCT） |
| 9 | `medicine_key` | character varying | 64 | — | — | 否 | 否 | — | 药品代理键（出院基本药物/抗菌药物品种去重键，BI层COUNT DISTINCT） |
| 10 | `cumulative_ddd` | numeric | — | 19 | 4 | 否 | 否 | — | DDD消耗量（全量SUM得DDD总量，SUM CASE antibactrl_flag=1得抗菌DDD） |
| 11 | `basic_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物标志（=1为出院基本药物品种/人次） |
| 12 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志（=1为出院抗菌DDD/品种/人次） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；12 列，主键 sys_soid, hospital_soid, time_key, cli_order_item_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
