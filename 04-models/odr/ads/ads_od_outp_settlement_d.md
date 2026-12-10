# ads_od_outp_settlement_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_outp_settlement_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_门急诊收费汇总表 |
| 字段数 | 24 |
| 主键 | `time_key`, `hospital_key`, `sys_soid`, `hospital_soid`, `charging_item_category_key`, `dept_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（结算时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 开立科室维度键 |
| 5 | `charging_item_category_key` | numeric | — | 19 | 0 | 是 | 是 | — | 收费大项目维度键（DWS CHARGING_ITEM_CATEGORY_KEY，关联dim_charging_item_category） |
| 6 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 7 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 8 | `outp_total_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门诊收费金额 |
| 9 | `emer_total_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 急诊收费金额 |
| 10 | `pe_total_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 体检收费金额 |
| 11 | `drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊药品费用 |
| 12 | `mat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊卫生材料费用 |
| 13 | `svc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊医疗服务费用 |
| 14 | `wdrug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊西药费用 |
| 15 | `cdrug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊中成药费用 |
| 16 | `hdrug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊中草药费用 |
| 17 | `exam_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊检查费用 |
| 18 | `lab_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊检验费用 |
| 19 | `ndnm_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊非药品非耗材收入（门诊+急诊，非西药/中成药/中草药且非卫生材料） |
| 20 | `nedl_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊基药费用（basic_medicine_fee_flag=1，药剂分析共用） |
| 21 | `ab_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 门急诊抗菌药物费用（antibiotic_fee_flag=1，药剂分析共用） |
| 22 | `hvc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 高值耗材费用 |
| 23 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 24 | `lvc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 低值耗材费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，主键 time_key, hospital_key, sys_soid, hospital_soid, charging_item_category_key, dept_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
