# inp_settlement

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_settlement` |
| 对象类型 | TABLE |
| 表注释 | 住院结算单 |
| 字段数 | 68 |
| 主键 | `settlement_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpatient_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `settlement_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `settlement_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `settlement_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `settlement_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `settlement_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `settlement_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `settlement_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `charge_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `charge_due_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 19 | `charge_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 20 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `settlement_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `insurance_reimburse_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `insurance_reimburse_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `insurance_reimburse_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `insurance_reim_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `army_reimburse_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `army_reimburse_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `settlement_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `settlement_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `settlement_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `settlement_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `settlement_account_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `settlement_account_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `settlement_account_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `setl_account_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `settlement_standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `settlement_retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 39 | `settlement_discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 40 | `settlement_insur_reim_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 41 | `settlement_self_paying_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 42 | `settlement_rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 43 | `refund_settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `create_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `payment_settled_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `payment_settled_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `inpatient_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `inpatient_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `inpatient_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `responsible_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `responsible_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `responsible_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `interface_developer_reg_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `charging_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
