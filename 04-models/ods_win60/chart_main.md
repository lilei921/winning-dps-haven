# chart_main

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `chart_main` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 92 |
| DF 主键标志 | `chart_main_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `chart_main_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `chart_template_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `chart_template_class_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `biz_role_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `business_unit_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `chart_main_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `chart_main_date_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `chart_main_time_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `chart_main_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `sign1_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `sign2_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `sign3_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `sign4_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `sign5_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `sign6_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `sign7_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `sign1_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `sign2_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `sign3_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `sign4_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `sign5_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `sign6_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `sign7_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `chart_main_audit_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `chart_main_archive_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `chart_template_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `chart_write_audit_flow_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `chart_write_audit_node_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `chart_main_data_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `new_template_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `chart_assess_sheet_total_point` | numeric | 21 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `chart_assess_risk_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `chart_assess_risk_level_color` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `chart_assess_risk_name` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `chart_assess_point_show_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `chart_assess_grade_show_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `chart_main_submit_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `chart_overall_submit_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `chart_process_submit_id` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `chart_sealed_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `chart_sealed_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `chart_print_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `chart_print_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `chart_special_permit_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `chart_special_permit_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `chart_submit_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `chart_data_function_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `chart_last_difference_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `chart_main_class_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `chart_main_version_no` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `current_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `current_ward_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `current_room_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `current_bed_no` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `chart_index` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `chart_main_modify_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `hospital_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 60 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 61 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 62 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `chart_main_ca_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `sign3_ca_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `sign2_ca_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `chart_ofd_address` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `sign7_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `sign5_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `chart_pdf_created_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `chart_pdf_address` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `sign1_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `sign3_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `sign6_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `sign4_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `sign2_by_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `sign1_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `sign3_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `sign4_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `sign2_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `chart_assess_items_resurt` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `sign5_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `sign6_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 85 | `template_version_desc` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `template_version_numb` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `print_tempate_version` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `sign7_by_photo_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `chart_print_line_number` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `chart_print_template_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 92 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `chart_main`（`531346348408832`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346349486080`，并核对 job_id、task_id、table_name。
- 92 条字段记录，92 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
