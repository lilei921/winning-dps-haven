# outp_settlement_payment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_settlement_payment` |
| 对象类型 | TABLE |
| 表注释 | 门诊结算单支付明细 |
| 字段数 | 22 |
| 主键 | `settlement_payment_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_payment_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `med_insti_payment_method_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_insti_payment_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `payment_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `payment_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `payment_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `payment_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 9 | `paid_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 12 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 16 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 19 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；22 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
