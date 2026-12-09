# chart_item_value

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `chart_item_value` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 49 |
| DF 主键标志 | `chart_item_value_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `chart_item_value_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `chart_main_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `biz_role_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `chart_main_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `chart_item_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 7 | `chart_item_object_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `chart_item_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `string_value` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `long_value` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `number_value` | numeric | 19 | 5 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `datetime_value` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `date_value` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `time_value` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `value_null_reason` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `chart_item_value_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `import_chart_item_value_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `concept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `list_concept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `value_concept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `chart_item_name` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `chart_item_data_relevance_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `chart_item_data_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `chart_item_value_content` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `chart_item_value_content_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `chart_item_value_content_desc` | VARCHAR | 2147483647 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `chart_item_value_custom_desc` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `pinyin` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `wubi` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `shortcut` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `chart_list_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `chart_list_object_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `chart_list_main_item_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `seq_no` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `chart_assess_item_option_score` | numeric | 21 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `chart_main_submit_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `chart_item_value_modify_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `chart_main_custom_field_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `chart_main_custom_field_name` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 41 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 42 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 43 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `option_seq_no` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `nis_data_pool_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 49 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `chart_item_value`（`531346343841792`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346345062400`，并核对 job_id、task_id、table_name。
- 49 条字段记录，49 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
