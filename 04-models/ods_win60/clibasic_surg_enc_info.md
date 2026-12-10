# clibasic_surg_enc_info

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `clibasic_surg_enc_info` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 50 |
| DF 主键标志 | `clibasic_surg_enc_info_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `clibasic_surg_enc_info_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `surgery_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `surgery_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `mahp_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `surgery_start_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `surgery_end_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `surgery_chief_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `surgery_chief_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `surgery_chief_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `first_assistant_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `first_assistant_doctor_no` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `first_assistant_doctor_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `surgery_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `surgery_level_name` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `surgery_ext_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `unplan_surgery_iatro_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `unplan_surgery_noniatro_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `complication_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `death_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `low_risk_death_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `patient_name` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `current_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `current_dept_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `current_dept_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `admmitted_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `discharged_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `return_situation` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `actual_inpat_days` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `total_cost` | numeric | 16 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `diagnosis_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `diagnosis_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `diagnosis_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `diagnosis_type_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `diagnosis_type_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `event_flag` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `complain_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `surg_infect_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `surg_blood_volume` | numeric | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `encounter_type_code` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `unplanned_reoperation_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `hospital_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 44 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 45 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 46 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 50 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `clibasic_surg_enc_info`（`531346353057792`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346354372608`，并核对 job_id、task_id、table_name。
- 50 条字段记录，50 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
