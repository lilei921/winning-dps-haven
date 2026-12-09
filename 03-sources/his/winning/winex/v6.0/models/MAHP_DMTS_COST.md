# MAHP_DMTS_COST

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `MAHP_DMTS_COST` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 83 |
| DF 主键标志 | `MAHP_DMTS_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `MAHP_DMTS_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `TOTAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `CO_PAY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `SELF_PAY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `OTHER_PAY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `MEDSVC_GENERAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `MEDSVC_TCM_DIFFTREAT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `MEDSVC_TCM_DIFFTREAT_CONS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `MEDSVC_GENERAL_TREATOPER_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `MEDSVC_NURSING_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `MEDSVC_OTHER_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `PATHOLOGY_DIAGNOSIS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `LABORATORY_DIAGNOSIS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `IMAGING_DIAGNOSIS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `CLINICAL_DIAGNOSIS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `NONE_OPER_THERAPY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `CLINICAL_PHYSICAL_THERAPY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `OPER_THERAPY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `ANAESTHESIA_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `OPERATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `REHABILITATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `TCM_DIAGNOSIS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `TCM_TREATMENT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `TCM_EXTERNAL_TREATMENT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `TCM_BONE_INJURY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `TCM_ACUP_MOXI_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `TCM_MASSAGE_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `TCM_ANORECTAL_TREATMENT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `TCM_SPECIAL_TREATMENT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `TCM_OTHER_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `TCM_SPECIAL_PREPARATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `TCM_DIFF_DIET_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `WESTERN_MEDICINE_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `ANTIBIOTICS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `TCM_PATENT_MEDICINE_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `TCM_PREPARATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `TCM_HERBAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `BLOOD_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `ALBUMIN_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `GLOBULIN_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `COAGULATION_FACTOR_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `CELL_FACTOR_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `EXAMINATION_MATERIAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `TREATMENT_MATERIAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `OPERATION_MATERIAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `OTHER_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `BED_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `TCM_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `RADIATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `LABORATORY_TEST_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `OXYGEN_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `DIAG_TREAT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `MIDWIFERY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `EXAMINATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `INFANT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `BEDSIDE_ACCOMPANY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 58 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 59 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 60 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `MED_INSURANCE_TYPE_DESC` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `MED_INSURANCE_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `NON_MED_INSURANCE_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `FORMULA_GRANULE_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `BALANCE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `BALANCE_NUMBER` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `BALANCE_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `PAYMENT_METHOD_UPDATE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `NUTRACEUTICALS_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `SPECIAL_TREATMENT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `NUCLEAR_THERAPY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `MEAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `TCM_OPERATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `ULTRASONIC_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `NUCLIDE_EXAMINATION_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `REGISTER_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `INTERVENTIONAL_THERAPY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `ASSISTED_BREATHING_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `PSYCHO_THERAPY_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `INTERVENTIONAL_MATERIAL_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `NURSING_TREATMENT_COST` | NUMERIC | 12 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `mahp_dmts_cost`（`533809453719552`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809469595648`，并核对 job_id、task_id、table_name。
- 83 条字段记录，83 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
