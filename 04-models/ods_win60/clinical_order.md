# clinical_order

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `clinical_order` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 103 |
| DF 主键标志 | `cli_order_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `cli_order_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `partof_cli_order_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `biz_role_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `encounter_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 5 | `partof_encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `encounter_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `seq_no` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `cli_order_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `order_period_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `cli_order_scenario_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `cli_order_source_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `template_source_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `cli_order_source_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `cli_order_provenance_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `cli_order_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `cli_order_charge_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `cli_order_exec_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `cli_order_nursing_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `verified_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `delay_audit_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `prescribing_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `prescribing_doctor_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `prescribing_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `prescribing_ward_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `prescribing_hosp_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `prescribing_area_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `prescribed_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `begin_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `prescription_accepted_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `prescription_accepted_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `verified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `verified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `billing_nurse_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `exec_nurse_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `exec_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `exec_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `exec_location_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `exec_hosp_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `exec_hospital_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `first_begin_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `termination_requested_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `termination_requested_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `termination_accepted_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `termination_accepted_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `exec_plan` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `first_day_exec_count` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `last_day_exec_count` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `exec_plan_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `terminated_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `terminated_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `cancelled_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `cancelled_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `electronic_signature_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `clinical_notes` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `external_system_order_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `start_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `exec_days_of_week` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `freq_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 60 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 61 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 62 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `dosage_route_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `days_of_use` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `usage_desc_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `return_reason` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `outer_order_no` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `cli_order_owing_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `prompted_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `med_insur_org_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `accounting_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `conv_med_purchase_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `order_approval_date` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `order_approval_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `approval_confirmed_name` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `book_kept_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `approval_confirmed_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `pre_visit_order_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `order_approval_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `outp_cert_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `approval_confirmed_no` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `trainee_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 85 | `review_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `mer_mid_load_at` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `mer_trans_back_at` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `mer_trans_back_batch` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `mer_program_res_flag` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `mer_program_process_at` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `mer_program_process_batch` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 92 | `mer_program_process_error` | varchar | 500 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 93 | `mer_program_business_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 94 | `mer_program_module_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 95 | `seat_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 96 | `refund_purpose_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 97 | `secret_show_detail_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 98 | `cli_order_template_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 99 | `cli_order_template_name` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 100 | `order_treatment_duration` | numeric | 19 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 101 | `day_chemotherapy_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 日间化疗分类代码 |
| 102 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 103 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `clinical_order`（`531346357600256`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346359128064`，并核对 job_id、task_id、table_name。
- 103 条字段记录，103 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
