# ads_pha_opem_order_dc

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_pha_opem_order_dc` |
| 对象类型 | TABLE |
| 表注释 | ADS_药剂分析(pha)_门急诊处方用药去重明细表 |
| 字段数 | 15 |
| 主键 | `hospital_soid`, `sys_soid`, `cli_order_item_id`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（处方开立时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（开方科室prescribing_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱明细标识（明细行主键） |
| 8 | `recipe_id` | character varying | 64 | — | — | 否 | 否 | — | 处方单标识（门诊药品处方单数/基药处方数去重键，BI层COUNT DISTINCT） |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识（门急诊药品使用人次去重键，BI层COUNT DISTINCT） |
| 10 | `medicine_key` | character varying | 64 | — | — | 否 | 否 | — | 药品代理键（药品/抗菌药物品种数去重键，BI层COUNT DISTINCT） |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类别（行内保留列：10门诊/3急诊，供BI分别去重，非物理分组维度） |
| 12 | `outp_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊处方标志（=1为门诊药品处方，不含急诊处方） |
| 13 | `ess_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物标志（=1为基药处方/基药使用人次） |
| 14 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志（=1为抗菌药物品种） |
| 15 | `charge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 收费/药品医嘱标志（=1为收费药品行，门急诊药品使用人次参考） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 hospital_soid, sys_soid, cli_order_item_id, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
