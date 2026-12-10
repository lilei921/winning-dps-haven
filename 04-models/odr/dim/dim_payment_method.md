# dim_payment_method

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_payment_method` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_支付方式 |
| 字段数 | 21 |
| 主键 | `sys_soid`, `payment_method_no`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `payment_method_key` | numeric | — | 19 | 0 | 否 | 是 | — | 支付方式代理键 |
| 6 | `payment_method_id` | character varying | 128 | — | — | 否 | 是 | — | 支付方式标识 |
| 7 | `payment_method_code` | character varying | 128 | — | — | 否 | 否 | — | 支付方式代码-97907 |
| 8 | `payment_method_no` | character varying | 128 | — | — | 是 | 是 | — | 支付方式编码 |
| 9 | `payment_method_name` | character varying | 128 | — | — | 否 | 是 | — | 支付方式名称 |
| 10 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID |
| 11 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 12 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志 |
| 13 | `default_seq_no` | numeric | — | 4 | 0 | 否 | 否 | — | 默认排序号 |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期 |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改日期 |
| 16 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 17 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 18 | `source_payment_method_no` | character varying | 64 | — | — | 否 | 否 | — | 原支付方式编码 |
| 19 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 20 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 21 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，主键 sys_soid, payment_method_no, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
