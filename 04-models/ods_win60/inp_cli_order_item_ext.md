# inp_cli_order_item_ext

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `inp_cli_order_item_ext` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 76 |
| DF 主键标志 | `cli_order_item_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `encounter_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `cli_order_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `external_system_order_item_no` | varchar | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `print_recipe_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `from_surg_package_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `main_surg_set_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 9 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 10 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 11 | `created_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `modified_by` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `drug_sign_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `custom_out_of_cata_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `gestation_week` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `order_item_content_display` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `gestation_day` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `cli_order_item_charge_status` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `useage_desc_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `pricing_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `anti_drug_use_intention_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `icd9_cm3` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `auto_import_advice` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `settlement_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `memo` | varchar | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `discount_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `industrial_injury_mark_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `discount` | numeric | 9 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `inspection_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `cs_operation_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `deep_vein_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `last_menstrual_period_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `order_search_content_multi` | varchar | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `plann_discharge_mode_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `gray_coded_surgery_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `agreement_med_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `temporary_medicine_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `military_medical_reform_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `daily_dose` | numeric | 9 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `ctrl_rule_hint_template` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `apply_antibacterial_drug_desc` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `anti_med_consult_apply_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `diet_requirement_type_codes` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `insur_approval_meaning_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `daily_dose_unit` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `slice_dose_unit_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `collection_body_site_desc` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `double_sgin_reason` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `slice_dose` | numeric | 19 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `antin_drug_gene_test_desc` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `settlement_drg_reason` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `service_blood_indication_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `receiving_hospital_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `antin_drug_gene_test_resu_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `antin_drug_gene_test_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `settlement_drg_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `receiving_hospital_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `antitumor_purpose_set_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `antitumor_purpose_remark` | varchar | 1000 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `clinical_order_source_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `clinical_order_source_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `micropump_infusion_duration` | numeric | 19 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `medi_tech_reserved_drug_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `fill_volume` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `rescue_medic_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `pca_bolus_dose` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `infusion_duration` | numeric | 16 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `lockout_time` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `infusion_rate_lower` | numeric | 16 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `total_medication_volume` | numeric | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `infusion_rate_upper` | numeric | 16 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `tooth_codes` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `move_back_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 76 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `inp_cli_order_item_ext`（`533809448824832`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809450315776`，并核对 job_id、task_id、table_name。
- 76 条字段记录，76 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
