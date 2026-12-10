# dim_outp_invoice_item

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_outp_invoice_item` |
| 对象类型 | TABLE |
| 表注释 | dim_门诊(outp)_门诊发票项目 |
| 字段数 | 10 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | integer | — | 32 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `outp_invoice_item_key` | bigint | — | 64 | 0 | 否 | 否 | — | 门诊发票项目代理键 |
| 6 | `outp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊发票项目编码 |
| 7 | `outp_invoice_item_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊发票项目名称 |
| 8 | `is_current` | integer | — | 32 | 0 | 否 | 否 | — | 是否有效 |
| 9 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统ID |
| 10 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；10 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
