# outp_med_disp_account

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_med_disp_account` |
| 对象类型 | TABLE |
| 表注释 | 门诊发退药记账明细库 |
| 字段数 | 96 |
| 主键 | `outp_med_disp_account_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_med_disp_account_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_med_disp_account_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outp_med_disp_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `clin_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `recipe_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `recipe_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `recipe_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `inusr_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `inusr_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `prescribing_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `prescribing_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `prescribing_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `prescribing_doctor_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `prescribing_doctor_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `retail_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 34 | `clin_approved_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `clin_approved_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `clin_approved_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `clin_approved_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `prescribed_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `settled_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `statement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `invoice_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `payment_settled_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `payment_settled_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `settled_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `refund_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `refund_settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `charging_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `drug_storage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `drug_storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `drug_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `drug_storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `med_disp_prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `med_disp_prepare_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `med_disp_prepare_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `med_disp_prepare_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `med_approved_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `med_approved_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `med_approved_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `med_approved_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `med_dispensed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `med_dispensed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `med_dispensed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `med_dispensed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `med_disp_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 67 | `med_disp_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 68 | `med_disp_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `med_disp_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `med_disp_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `med_disp_unit_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 72 | `med_returned_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `med_returned_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `med_returned_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `med_returned_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `med_returned_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `med_ret_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 78 | `med_ret_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 79 | `med_ret_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `med_ret_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `med_ret_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `med_ret_unit_conv_factor` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 83 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 84 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 86 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 87 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 88 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 90 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 92 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 93 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 94 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；96 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
