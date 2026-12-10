# outp_svc_purch_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_svc_purch_order` |
| 对象类型 | TABLE |
| 表注释 | 门诊服务采购订单主表 |
| 字段数 | 115 |
| 主键 | `service_purch_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `service_purch_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `service_purch_ord_batch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `purch_order_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `book_kept_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `med_insur_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `purch_ord_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `service_purchase_ord_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `service_purchase_ord_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `service_purchase_ord_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `service_pur_ord_type_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `purch_ord_class_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `purch_ord_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `purch_ord_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `purch_ord_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `purch_ord_class_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `purch_ord_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `purch_ord_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `purch_ord_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `purch_ord_source_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `purch_ord_generate_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `order_generate_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `order_generate_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `order_generate_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `purch_ord_generate_stat_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `order_generate_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `order_generate_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `order_generate_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `order_generate_status_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 35 | `purch_ord_change_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `service_purchase_change_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `service_purchase_change_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `service_purchase_change_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `pur_ord_change_status_display` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `service_purchase_change_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `service_purchase_order_std_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 42 | `service_purchase_order_ret_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 43 | `pur_ord_before_sales_ret_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 44 | `encounter_lock_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 45 | `prescribing_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `prescribing_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `prescribing_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `prescribing_doc_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `prescribing_doc_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `prescribing_doc_team_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `prescribing_area_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `prescribing_area_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `prescribing_area_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `cost_center_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `cost_center_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `cost_center_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 64 | `actual_exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `actual_exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `actual_exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `exec_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `exec_hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `requested_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `activated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `purch_ord_book_kept_batch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `purch_ord_book_kept_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `purch_ord_book_kept_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `purch_ord_book_kept_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 76 | `purch_ord_book_kept_status_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `pur_ord_book_kept_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `pur_ord_book_kept_type_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `billed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `billed_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `billed_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 83 | `billed_refund_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `billed_refund_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `billed_refund_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 86 | `billed_refund_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 87 | `book_kept_clear_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `book_kept_clear_status_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 89 | `billed_clear_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `billed_clear_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `billed_clear_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `billed_clear_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 93 | `outp_book_kept_rule_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `linkage_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `linkage_status_des` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 96 | `transfer_inp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `internet_buy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 98 | `recalculation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `outp_herb_ret_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `outp_herb_ret_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `outp_herb_ret_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 102 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 103 | `seq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 104 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 105 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 106 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 107 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 108 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 109 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 111 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 112 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 113 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 114 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；115 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
