# outp_settlement_x_invoice

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_settlement_x_invoice` |
| 对象类型 | TABLE |
| 表注释 | 门诊结算单与发票关系 |
| 字段数 | 14 |
| 主键 | `invoice_no`、`settlement_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `invoice_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `settlement_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 5 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 6 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 8 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 11 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；14 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
