# medtech_lis_qctag_sample

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lis_qctag_sample` |
| 对象类型 | TABLE |
| 表注释 | 检验质量标签表_检验标本 |
| 字段数 | 122 |
| 主键 | `lis_qctag_sample_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `lis_qctag_sample_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `source_barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `qt_work_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `qt_work_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `qt_work_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `specimen_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `specimen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `specimen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `sample_desc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `sample_desc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `sample_desc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `empi_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `baby_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `pat_prop_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `pat_prop_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `pat_prop_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `qt_pat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `qt_pat_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `contact_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `omrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sampled_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sampled_position_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `collect_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `collect_type` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 38 | `bind_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `barcode_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `unbind_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `bind_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `sample_place_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sample_place_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `sample_mod_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `bc_set_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `nurse_confirm_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `nurse_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `attendant_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `attendant_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `attendant_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `sign_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sign_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `split_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `group_barcode_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 57 | `group_barcode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `req_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `req_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `req_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `req_ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `req_ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `inst_code_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `inst_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `inst_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `inst_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `group_item_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `group_item_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `his_charging_item_group_id` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 76 | `his_charging_item_group_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 77 | `his_charging_item_group_name` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 78 | `labtest_item_group_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 79 | `charge_amount` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 80 | `iv_spec_collect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `spec_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `unqual_spc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `unqual_reason_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `unqual_reason_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 85 | `unqual_reason_info` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 86 | `speci_type_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `container_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `volumn_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `anticoagulant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `anticoagulant_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `hemoculture_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `hemoculture_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `infect_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `lab_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `multi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `multi_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 98 | `unqual_spc_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `unqual_spc_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `unqual_spc_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 101 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 102 | `qt_operate_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 105 | `serial_no` | integer | — | — | — | 否 | 否 | — | — |
| 106 | `ref_inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `test_inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 112 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 114 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 115 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 116 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 117 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 118 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 119 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 120 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 121 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 122 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；122 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
