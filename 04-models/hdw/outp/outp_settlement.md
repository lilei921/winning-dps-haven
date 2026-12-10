# outp_settlement

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_settlement` |
| 对象类型 | TABLE |
| 表注释 | 门诊结算单 |
| 字段数 | 68 |
| 主键 | `settlement_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `settlement_batch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `personal_identity_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `statement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `invoice_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bill_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `bill_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bill_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `bill_type_display` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `bill_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `chrg_win_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `chrg_win_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `chrg_win_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `pos_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `charge_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `charge_due_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `charge_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `settlement_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `insurance_reimburse_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `insurance_reimburse_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `insurance_reimburse_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `insurance_reim_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `army_reimburse_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `army_reimburse_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `settlement_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `settlement_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `settlement_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `settlement_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `settlement_status_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 37 | `settlement_account_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `settlement_account_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `settlement_account_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `setl_account_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `setl_account_status_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `settlement_standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 43 | `settlement_retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 44 | `settlement_discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 45 | `settlement_insur_reim_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 46 | `settlement_self_paying_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 47 | `post_insur_reim_deduction_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `settlement_rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 49 | `refund_settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `create_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `payment_settled_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `payment_settled_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `interface_developer_reg_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `charging_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
