# med_pur_stock_in_bill

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_pur_stock_in_bill` |
| 对象类型 | TABLE |
| 表注释 | 药品库存-采购入库账单 |
| 字段数 | 95 |
| 主键 | `med_purch_stk_in_bill_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_purch_stk_in_bill_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_purch_stk_in_bill_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `med_purch_in_bill_ext_ref_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_purch_in_crt_method` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `med_purch_in_crt_meth_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `med_purch_in_crt_meth_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `med_purch_in_src_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `med_purch_in_src_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `med_purch_in_src_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `med_purch_stk_in_bill_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `med_purch_stk_in_bill_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `med_purch_stk_in_bil_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `med_purch_stk_in_bil_stat_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `med_purch_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `med_purch_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `med_purch_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `med_purch_stk_in_biller_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `med_purch_stk_in_biller_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `med_purch_stk_in_biller_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `in_biller_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `in_biller_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `in_biller_personnel_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `in_biller_personnel_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `med_purch_stk_in_rcv_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `med_purch_stk_in_rcv_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `med_purch_stk_in_rcv_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `in_rcv_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `in_rcv_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `in_rcv_personnel_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `in_rcv_personnel_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `med_purch_acceptance_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `med_purch_acpt_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `med_purch_acpt_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `med_purch_acceptance_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `med_purch_acceptance_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `med_purch_acceptance_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `med_tracing_code_scan_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `med_trac_code_scan_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `med_trac_code_scan_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `in_ord_last_submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `in_ord_last_submit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `in_ord_last_submit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `in_ord_last_audit_pass_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `in_ord_last_audit_pass_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `in_ord_last_audit_pass_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `med_purch_in_pay_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `med_purch_in_pay_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `med_purch_in_pay_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `med_invoice_accept_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `med_inv_accept_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `med_inv_accept_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `med_purch_in_inv_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `med_purch_in_inv_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `med_purch_in_inv_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `smpaa_invoice_reviewed_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `smpaa_inv_reviewed_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `smpaa_inv_reviewed_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `med_order_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `med_purch_roam_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `purch_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 62 | `retail_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 63 | `wholesale_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 64 | `med_purch_platform_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 65 | `purch_discounted_total_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 66 | `allow_modify_pay_info_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `exchange_agreement_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `standing_book_kept_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `standing_book_kept_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `standing_book_kept_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `standing_book_kept_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `standing_book_keeper_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `depart_out_ref_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `depart_out_ref_stat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `depart_out_ref_stat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 76 | `depart_out_ref_num` | numeric(9,0) | — | 9 | 0 | 否 | 否 | — | — |
| 77 | `med_stk_manager_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `med_stk_manager_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `printed_count` | smallint | — | — | — | 否 | 否 | — | — |
| 81 | `printed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 82 | `memo` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 83 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 85 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 87 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 88 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 90 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 91 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 92 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 93 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 94 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；95 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
