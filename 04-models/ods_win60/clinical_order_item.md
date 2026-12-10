# clinical_order_item

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `clinical_order_item` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 65 |
| DF 主键标志 | `cli_order_item_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `svc_req_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `linkage_order_item_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `cli_order_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 5 | `seq_no` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `cs_id` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 7 | `cs_no` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `cs_name` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `cs_type_code` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 10 | `cli_order_item_content` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `cli_order_item_cost` | numeric | 16 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `prescribed_qty` | numeric | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `dose` | numeric | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `dose_unit_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `exec_plan_prescribed_qty` | numeric | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `prescribed_unit_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `advice` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `urgent_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `linkage_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `linkage_rule_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `linkage_calc_rule_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `order_flag` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 23 | `clinical_trial_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `day_surgery_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `cs_set_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `cs_set_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `external_provision_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `special_disease_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `cs_discount_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `do_not_charge_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `self_payment_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `ref_price` | numeric | 10 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `billing_action_log_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 36 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 37 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 38 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `node_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `pints_purch_order_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `cycle_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `reserve_exec_place` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `reserve_time_period` | varchar | 17 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `reserve_date` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `charge_date` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `not_mutually_recognized_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `clinical_trial_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `anesthesia_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `outer_order_item_no` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `use_reason` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `sedation_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `discount_batch_serial_no` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `conv_med_purchase_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `discount_batch_no` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `cs_set_all_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `chemotherapy_drug_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `superior_emp_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `parent_cs_set_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `parent_cs_set_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `precious_drug_presc_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `narcotic_drug_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `targeted_medicine_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 靶向药标志 |
| 63 | `immune_medicine_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 免疫药标识 |
| 64 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 65 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `clinical_order_item`（`531346362138624`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346363441152`，并核对 job_id、task_id、table_name。
- 65 条字段记录，65 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
