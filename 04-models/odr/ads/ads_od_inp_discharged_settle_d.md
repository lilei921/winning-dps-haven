# ads_od_inp_discharged_settle_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_discharged_settle_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_住院出院结算费用汇总表 |
| 字段数 | 21 |
| 主键 | `time_key`, `hospital_key`, `dept_key`, `charging_item_category_key`, `hospital_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院科室维度键（来自discharged宽表） |
| 5 | `charging_item_category_key` | numeric | — | 19 | 0 | 是 | 是 | — | 收费大项目维度键（DWS计费明细 CHARGING_ITEM_CATEGORY_KEY，关联dim_charging_item_category） |
| 6 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 7 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 8 | `settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算金额（SUM(retail_amount)） |
| 9 | `drug_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算药品金额（西药+中成药+中草药） |
| 10 | `cdrug_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算中成药金额（tcmpat_flag=1，药剂分析共用） |
| 11 | `hdrug_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算中草药金额（tcmherb_flag=1，药剂分析共用） |
| 12 | `mat_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算卫生材料金额（mtrl_flag=1） |
| 13 | `svc_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算医疗服务金额（medical_service_flag=1） |
| 14 | `ndnm_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 住院非药品非耗材收入（非西药/中成药/中草药且非卫生材料） |
| 15 | `sd_oprn_mat_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 单病种住院手术材料费（sdq_surg_matl_flag=1，物资分析共用） |
| 16 | `nedl_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算基本药物金额（essential_drug_flag=1，明细级标志，药剂分析共用） |
| 17 | `ab_settle_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 出院结算抗菌药物金额（antibactrl_flag=1；该标志为就诊级贴标，金额含该就诊全部费用，口径见说明，药剂分析共用） |
| 18 | `exam_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 住院检查费用 |
| 19 | `lab_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 住院检验费用 |
| 20 | `hvc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 高值耗材费用 |
| 21 | `lvc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 低值耗材费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，主键 time_key, hospital_key, dept_key, charging_item_category_key, hospital_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
