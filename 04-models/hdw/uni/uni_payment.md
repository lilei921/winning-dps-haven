# uni_payment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `uni_payment` |
| 对象类型 | TABLE |
| 表注释 | 收款_支付明细 |
| 字段数 | 46 |
| 主键 | `payment_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `payment_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `charge_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `statement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `biz_settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `med_insti_payment_method_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `med_insti_payment_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `med_insti_payment_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `payment_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 9 | `payment_rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 10 | `payment_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `payment_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `payment_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `payment_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `paid_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `payment_settled_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `payment_settled_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `payment_settled_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `return_payment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `original_payment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `recalc_payment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `refundable_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `used_deduct_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `med_insti_interface_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `re_third_party_pmt_trace_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `biz_operation_reason_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `biz_operation_reason_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `biz_operation_reason_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 28 | `txn_terminal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `payment_channel_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `payment_channel_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 31 | `non_reconciliation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `confirm_refund_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `source_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `seq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
