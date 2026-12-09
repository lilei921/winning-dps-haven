# mras_business_death

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `mras_business_death` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 46 |
| DF 主键标志 | `mras_business_death_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `mras_business_death_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `mras_target_definition_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `person_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `current_admitter_name` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `current_attender_name` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `chief_doctor_name` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `current_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `current_dept_name` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `current_medical_group_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `current_medical_group_name` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `admitted_to_ward_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `death_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `finish_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `timeout_day` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `is_autopsy` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `timeout_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `autopsy_disc_finish_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `timeout_hours` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `hospital_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 22 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 23 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 24 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `mras_event_define_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `imrn` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `should_upload_record` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `medical_dispute_case` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `event_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `medical_dept_organized` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `event_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `required_upload_record` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `chief_physician_chaired` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `event_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `death_discussed_in_days` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `extract_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `biz_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `host_employee_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `host_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `mras_business_index_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 43 | `ward_discharged_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `version` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 46 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `mras_business_death`（`533809439539200`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809440948224`，并核对 job_id、task_id、table_name。
- 46 条字段记录，46 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
