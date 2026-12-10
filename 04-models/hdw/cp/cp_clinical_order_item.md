# cp_clinical_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_clinical_order_item` |
| 对象类型 | TABLE |
| 表注释 | 临床路径医嘱项 |
| 字段数 | 116 |
| 主键 | `tpl_clinical_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `tpl_clinical_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `tpl_clinical_order_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `flow_target_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `flow_target_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `flow_target_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `service_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `service_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `service_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 13 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 14 | `dose_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `prescribed_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `prescribed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `prescribed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `prescribed_unit_conv_factor` | integer | — | — | — | 否 | 否 | — | — |
| 21 | `prescribed_qty` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 22 | `advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 23 | `drug_use_intention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `drug_use_intention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `drug_use_intention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `psychotropics_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `psychotropics_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `psychotropics_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `bed_side_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `self_provided_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `ast_needed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `self_administration_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `reserved_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `clinical_trial_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `do_not_charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `onc_var_dosage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `antibact_therapy_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `antibact_therapy_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `antibact_prev_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `antibact_prev_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `antibact_surg_prev_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `antibact_surg_prev_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `special_decoct_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `special_decoct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `special_decoct_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `tcm_prescription_order_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `tcm_prescription_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `tcm_prescription_order_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `shared_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `blood_req_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `blood_req_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `blood_service_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `blood_service_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `adt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `adt_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `dest_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `dest_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `dest_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `dest_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `dest_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `dest_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `discharge_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `discharge_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `discharge_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 68 | `speci_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `speci_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `labtest_spec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `collection_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `collection_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `collection_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `collection_time_req` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 76 | `notes` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 77 | `specimen_collect_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `specimen_collect_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 79 | `specimen_collect_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `exam_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `treatment_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `treatment_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `treatment_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 84 | `treatment_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 85 | `treatment_duration_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `treatment_duration_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 87 | `operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `surgery_seq` | smallint | — | — | — | 否 | 否 | — | — |
| 89 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `surgery_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 95 | `surgery_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `surgery_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `surgery_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 98 | `surgical_approach_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `surgical_approach_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `surgical_approach_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 101 | `surgery_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 102 | `surgery_duration_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `surgery_duration_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 104 | `special_demand` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 105 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 106 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 107 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 108 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 109 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 110 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 112 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 113 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 114 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 115 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 116 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；116 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
