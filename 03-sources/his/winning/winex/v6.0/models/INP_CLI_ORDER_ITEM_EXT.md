# INP_CLI_ORDER_ITEM_EXT

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `INP_CLI_ORDER_ITEM_EXT` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 74 |
| DF 主键标志 | `CLI_ORDER_ITEM_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CLI_ORDER_ITEM_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `CLI_ORDER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `EXTERNAL_SYSTEM_ORDER_ITEM_NO` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `PRINT_RECIPE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `FROM_SURG_PACKAGE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `MAIN_SURG_SET_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 9 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 10 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 11 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `DRUG_SIGN_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `CUSTOM_OUT_OF_CATA_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `GESTATION_WEEK` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `ORDER_ITEM_CONTENT_DISPLAY` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `GESTATION_DAY` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `CLI_ORDER_ITEM_CHARGE_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `USEAGE_DESC_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `PRICING_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `ANTI_DRUG_USE_INTENTION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `ICD9_CM3` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `AUTO_IMPORT_ADVICE` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `SETTLEMENT_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `MEMO` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `DISCOUNT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `INDUSTRIAL_INJURY_MARK_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `DISCOUNT` | NUMERIC | 9 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `INSPECTION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `CS_OPERATION_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `DEEP_VEIN_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `LAST_MENSTRUAL_PERIOD_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `ORDER_SEARCH_CONTENT_MULTI` | NVARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `PLANN_DISCHARGE_MODE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `GRAY_CODED_SURGERY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `AGREEMENT_MED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `TEMPORARY_MEDICINE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `MILITARY_MEDICAL_REFORM_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `DAILY_DOSE` | NUMERIC | 9 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `CTRL_RULE_HINT_TEMPLATE` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `APPLY_ANTIBACTERIAL_DRUG_DESC` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `ANTI_MED_CONSULT_APPLY_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `DIET_REQUIREMENT_TYPE_CODES` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `INSUR_APPROVAL_MEANING_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `DAILY_DOSE_UNIT` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `SLICE_DOSE_UNIT_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `COLLECTION_BODY_SITE_DESC` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `DOUBLE_SGIN_REASON` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `SLICE_DOSE` | NUMERIC | 19 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `ANTIN_DRUG_GENE_TEST_DESC` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `SETTLEMENT_DRG_REASON` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `SERVICE_BLOOD_INDICATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `RECEIVING_HOSPITAL_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `ANTIN_DRUG_GENE_TEST_RESU_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `ANTIN_DRUG_GENE_TEST_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `SETTLEMENT_DRG_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `RECEIVING_HOSPITAL_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `ANTITUMOR_PURPOSE_SET_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `ANTITUMOR_PURPOSE_REMARK` | NVARCHAR | 500 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `CLINICAL_ORDER_SOURCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `CLINICAL_ORDER_SOURCE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `MICROPUMP_INFUSION_DURATION` | NUMERIC | 19 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `MEDI_TECH_RESERVED_DRUG_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `FILL_VOLUME` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `RESCUE_MEDIC_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `PCA_BOLUS_DOSE` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `INFUSION_DURATION` | NUMERIC | 16 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `LOCKOUT_TIME` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `INFUSION_RATE_LOWER` | NUMERIC | 16 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `TOTAL_MEDICATION_VOLUME` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `INFUSION_RATE_UPPER` | NUMERIC | 16 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `TOOTH_CODES` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `MOVE_BACK_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `inp_cli_order_item_ext`（`533809448824832`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809474392064`，并核对 job_id、task_id、table_name。
- 74 条字段记录，74 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
