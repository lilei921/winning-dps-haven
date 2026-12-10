# inp_clinic_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_clinic_order_item` |
| 对象类型 | TABLE |
| 表注释 | 住院临床医嘱项 |
| 字段数 | 126 |
| 主键 | `cli_order_id`、`cli_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('inp_clinic_order_item_serial_no_seq'::regclass) | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `rx_day_qty` | integer | — | — | — | 否 | 否 | — | — |
| 15 | `tcm_rx_qty` | integer | — | — | — | 否 | 否 | — | — |
| 16 | `cli_order_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_order_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `cli_order_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `cli_order_provenance_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `cli_order_provenance_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `cli_order_provenance_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `cli_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `cli_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cli_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `cli_order_charge_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cli_order_charge_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `cli_order_charge_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `cli_order_scenario_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `cli_order_scenario_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `cli_order_scenario_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `prescribing_ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `prescribing_ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `prescribing_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `prescribing_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `prescribing_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `prescribing_doctor_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `prescribing_doctor_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `electronic_signature_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `prescription_accepted_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `prescription_accepted_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `prescription_accepted_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `prescription_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `termination_accepted_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `termination_accepted_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `termination_accepted_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `termination_requested_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `termination_requested_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `termination_requested_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `termination_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `dc_accepted_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `dc_accepted_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `dc_accepted_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `dc_requested_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `dc_requested_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `dc_requested_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `dc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `linkage_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `linkage_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 76 | `service_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `service_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `service_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `service_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `service_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `service_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 83 | `frequency_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `frequency_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `frequency_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 86 | `retail_price` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 87 | `prescribed_qty` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 88 | `prescribed_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `prescribed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `prescribed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 91 | `usage_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 93 | `linkage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `clinical_trial_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `day_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `special_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 98 | `do_not_charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `self_payment_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `gcp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 101 | `medicine_take_out_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 102 | `tpn_order_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 103 | `group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `settled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 105 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 106 | `gcp_project_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `gcp_project_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 108 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `prescribed_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `order_item_content_display` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 111 | `exec_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `exec_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 115 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 116 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 117 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 118 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 119 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 121 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 122 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 123 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 124 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `cli_order_item_src_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；126 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
