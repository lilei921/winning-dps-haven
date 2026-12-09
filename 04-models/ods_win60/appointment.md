# appointment

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `appointment` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 52 |
| DF 主键标志 | `appointment_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `appointment_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `encounter_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `biz_resource_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `biz_resource_no` | varchar | 16 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `init_visit_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `insur_appointment_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `ess_channel_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `cs_channel_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `ess_category_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `appointment_seq_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `appointment_payment_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `appointing_operator_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `appointment_person_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `appointment_person_mobile` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `appointed_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `appointment_notice` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `cancel_cs_channel_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `cancel_method_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `canceling_operator_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `canceled_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `cancel_reason` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `visit_location` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `orig_app_system_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 25 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 26 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 27 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `original_encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `original_app_cate_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `patient_notify_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `pos_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `cancel_pos_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `orig_app_system_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `cancel_method_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `appointment_payment_status_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `cs_channel_type_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `cancel_cs_channel_type_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `free_charge_reason` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `full_appointment_mode_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `enc_free_type_des` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `enc_free_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `mer_mid_load_at` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `mer_trans_back_at` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `mer_trans_back_batch` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `mer_program_res_flag` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `mer_program_process_at` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `mer_program_process_batch` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `mer_program_process_error` | varchar | 500 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `mer_program_business_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `mer_program_module_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 52 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `appointment`（`531113470242816`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531113471766528`，并核对 job_id、task_id、table_name。
- 52 条字段记录，52 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
