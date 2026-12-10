# outpatient_encounter

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `outpatient_encounter` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 98 |
| DF 主键标志 | `encounter_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `encounter_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `mat_high_risk_assess_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `biz_resource_pool_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `encounter_register_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `encounter_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `checked_in_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `scheduled_appointed_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `init_visit_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `day_surgery_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `deferred_payment_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `additional_number_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `drug_observation_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `dual_channel_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `enc_reg_seq_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `specialty_type_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `clinic_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `enc_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `ess_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 19 | `ess_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `scheduled_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `shift_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `enc_schedule_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `enc_doc_reception_shift_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `scheduled_date` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `scheduled_time` | varchar | 10 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `scheduled_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `scheduled_time_period` | varchar | 16 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `first_visited_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `first_visited_medical_team_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `first_visited_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `first_visited_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `visited_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `visited_medical_team_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `visited_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `visited_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `visited_doctor_id_set` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `visited_doctor_name_set` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `first_finish_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `last_finish_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `cancelled_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `encounter_special_reason` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `memo` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 44 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 45 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 46 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `partof_encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `researh_project_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `reg_terminal_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `encounter_times` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `hospital_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `person_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `biz_role_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `encounter_site_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `encounter_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `encounter_cause` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `day_surgery_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `related_encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `opt_speciality_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `encounter_audited_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `partof_enc_reg_seq_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `encounter_audited_reason` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `enc_dept_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `enc_doc_reception_shift_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `shift_doctor_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `scheduled_doctor_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `enc_dept_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `first_visited_doctor_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `visited_dept_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `ess_type_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `visited_doctor_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `first_visited_dept_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `shift_doctor_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `first_visited_dept_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `encounter_type_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `scheduled_doctor_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `encounter_register_status_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `visited_dept_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `encounter_status_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `first_visited_doctor_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `visited_doctor_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `encounter_site_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `med_insur_org_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `internet_buy_flag` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 85 | `sign_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `patient_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `sign_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `remark` | varchar | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `idcard_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `opt_channel_speciality_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `idcard_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 92 | `spp_ecc_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 93 | `biz_operation_reason_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 94 | `old_person_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 95 | `biz_operation_reason_desc` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 96 | `continuous_treatment_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 97 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 98 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `outpatient_encounter`（`531115484168192`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531115485646848`，并核对 job_id、task_id、table_name。
- 98 条字段记录，98 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
