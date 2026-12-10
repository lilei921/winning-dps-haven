# outp_qctag_settlement_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_qctag_settlement_dtl` |
| 对象类型 | TABLE |
| 表注释 | 门诊专项_就诊结算明细 |
| 字段数 | 75 |
| 主键 | `settlement_detail_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `bill_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `register_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 21 | `standard_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 24 | `discount_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 25 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 26 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 28 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `charging_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `charging_item_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `exec_dept_op_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `exec_dept_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `outp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `outp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `outp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `outp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `outp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `outp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `wm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `tcmpat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `tcmherb_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `no_tcm_drug_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `antibiotic_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `basic_medicine_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `herb_prepa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `register_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `medical_service_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `oper_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `material_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `self_paying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `lab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `keymon_drug_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `hvc_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `lvc_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；75 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
