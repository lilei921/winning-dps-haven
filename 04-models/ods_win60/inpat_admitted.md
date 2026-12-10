# inpat_admitted

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `inpat_admitted` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 17 |
| DF 主键标志 | `inpat_admitted_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `inpat_admitted_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `encounter_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `inpat_admitted_oper_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `cancel_reason` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `operated_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `operated_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 8 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 9 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 10 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `hospital_area_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `admitted_dept_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `admitted_ward_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `responsible_doctor_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `responsible_doc_mg_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 17 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `inpat_admitted`（`533809458233344`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809459687424`，并核对 job_id、task_id、table_name。
- 17 条字段记录，17 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
