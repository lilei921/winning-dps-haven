# outp_qctag_settlement

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_qctag_settlement` |
| 对象类型 | TABLE |
| 表注释 | 门诊专项_就诊结算 |
| 字段数 | 60 |
| 主键 | `settlement_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `statement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bill_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `bill_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bill_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `insurance_reimburse_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `insurance_reimburse_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `insurance_reimburse_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `settlement_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `settlement_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `settlement_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `settlement_account_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `settlement_account_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `settlement_account_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `charge_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `settlement_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `invoice_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `settlement_standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `settlement_retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `settlement_discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 24 | `settlement_insur_reim_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 25 | `settlement_self_paying_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 26 | `settlement_rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `refund_settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `insur_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `insur_category_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `insur_per_acct_trans_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `insur_fund_payment_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 32 | `insur_hos_burden_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 33 | `settlement_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `total_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 35 | `drug_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 36 | `inscp_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 37 | `fulamt_ownpay_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `burden_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 39 | `fund_payamt_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 40 | `hifp_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 41 | `hifmi_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 42 | `acct_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 43 | `cash_payamt_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 44 | `psn_fee` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 45 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
