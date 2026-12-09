# mahp_dmts_cost

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `mahp_dmts_cost` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 85 |
| DF 主键标志 | `mahp_dmts_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `mahp_dmts_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `total_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `co_pay_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `self_pay_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `other_pay_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `medsvc_general_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `medsvc_tcm_difftreat_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `medsvc_tcm_difftreat_cons_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `medsvc_general_treatoper_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `medsvc_nursing_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `medsvc_other_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `pathology_diagnosis_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `laboratory_diagnosis_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `imaging_diagnosis_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `clinical_diagnosis_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `none_oper_therapy_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `clinical_physical_therapy_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `oper_therapy_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `anaesthesia_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `operation_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `rehabilitation_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `tcm_diagnosis_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `tcm_treatment_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `tcm_external_treatment_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `tcm_bone_injury_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `tcm_acup_moxi_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `tcm_massage_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `tcm_anorectal_treatment_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `tcm_special_treatment_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `tcm_other_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `tcm_special_preparation_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `tcm_diff_diet_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `western_medicine_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `antibiotics_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `tcm_patent_medicine_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `tcm_preparation_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `tcm_herbal_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `blood_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `albumin_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `globulin_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `coagulation_factor_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `cell_factor_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `examination_material_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `treatment_material_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `operation_material_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `other_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `bed_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `tcm_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `radiation_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `laboratory_test_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `oxygen_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `diag_treat_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `midwifery_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `examination_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `infant_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `bedside_accompany_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 58 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 59 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 60 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `med_insurance_type_desc` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `med_insurance_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `non_med_insurance_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `formula_granule_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `balance_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `balance_number` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `balance_date` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `payment_method_update_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `nutraceuticals_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `special_treatment_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `nuclear_therapy_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `meal_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `tcm_operation_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `ultrasonic_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `nuclide_examination_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `register_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `interventional_therapy_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `assisted_breathing_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `psycho_therapy_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `interventional_material_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `nursing_treatment_cost` | numeric | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 85 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `mahp_dmts_cost`（`533809453719552`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809455161344`，并核对 job_id、task_id、table_name。
- 85 条字段记录，85 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
