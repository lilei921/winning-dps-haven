# medtech_lis_qctag_panic

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lis_qctag_panic` |
| 对象类型 | TABLE |
| 表注释 | 检验质量标签表_临床处置闭环 |
| 字段数 | 120 |
| 主键 | `lis_qctag_panic_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `lis_qctag_panic_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cv_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `qt_work_group_id` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `qt_work_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `qt_work_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `empi_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `baby_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `pat_prop_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `pat_prop_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `pat_prop_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `qt_pat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `qt_pat_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `contact_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `omrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `specimen_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `specimen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `specimen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `sample_desc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sample_desc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `sample_desc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `tech_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `test_cat_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `test_cat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `test_cat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `inst_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `inst_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `inst_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `inst_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `inst_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `inst_iqc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `medtech_rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `medtech_rpt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `busi_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `busi_scene` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `cv_activity_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `cv_activity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `cv_activity_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `cv_content` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 58 | `diag_consist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `manual_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `redo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `redo_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `critical_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `first_check_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `web_pub_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `phone_call_pub_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `caller_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `caller_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `call_at` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `ack_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `ack_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `ack_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `ack_repeat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `out_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `confirm_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `confirm_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `confirm_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `notify_doctor_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `handle_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 82 | `handle_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `handle_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 84 | `phone_recall_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `recall_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `recall_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 87 | `recall_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `recall_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 89 | `recall_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 90 | `recall_ack_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `exec_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 92 | `exec_confirm_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 93 | `exec_confirm_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `exec_confirm_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `exec_confirm_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 96 | `exec_confirm_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `exec_confirm_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 98 | `critical_need_circulate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `critical_circulate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `cv_report_ontime_item_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 101 | `verify_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 102 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 103 | `serial_no` | integer | — | — | — | 否 | 否 | — | — |
| 104 | `ref_inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `test_inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 110 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 112 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 113 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 114 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 115 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 116 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 117 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 118 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 119 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；120 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
