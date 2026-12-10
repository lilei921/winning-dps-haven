# ads_od_inp_bill_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_bill_d` |
| 对象类型 | TABLE |
| 表注释 | ads_运营决策(od)_住院发生费用分析 |
| 字段数 | 18 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `hospital_soid` | character varying | 32 | — | — | 否 | 否 | — | 医院SOID |
| 5 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 7 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键(发生时间) |
| 8 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 9 | `medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊疗组代理键 |
| 10 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 11 | `charging_item_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费大项目代理键 |
| 12 | `total_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 总费用 |
| 13 | `drug_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 药品费用 |
| 14 | `ndnm_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 非药品非耗材收入(非西药/中成药/中草药且非卫生材料) |
| 15 | `svc_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 医疗服务费用 |
| 16 | `mat_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 耗材费用 |
| 17 | `exam_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检查费用 |
| 18 | `lab_amt` | numeric | — | 19 | 4 | 否 | 否 | 0 | 检验费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
