# dim_medinsur

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medinsur` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_医疗保险 |
| 字段数 | 13 |
| 主键 | `medinsur_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_code` | character varying | 20 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_code` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `medinsur_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医疗保险代理键 |
| 6 | `medinsur_id` | character varying | 64 | — | — | 否 | 是 | — | 医疗保险标识 |
| 7 | `medinsur_no` | character varying | 64 | — | — | 是 | 是 | — | 医疗保险编码 |
| 8 | `medinsur_name` | character varying | 128 | — | — | 否 | 是 | — | 医疗保险名称 |
| 9 | `medinsur_charge_type_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险费别标识 |
| 10 | `medinsur_charge_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险费别编码 |
| 11 | `medinsur_charge_type_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗保险费别名称 |
| 12 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 13 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；13 列，主键 medinsur_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
