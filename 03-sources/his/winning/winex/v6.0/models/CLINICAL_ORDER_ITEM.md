# CLINICAL_ORDER_ITEM

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `CLINICAL_ORDER_ITEM` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 63 |
| DF 主键标志 | `CLI_ORDER_ITEM_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CLI_ORDER_ITEM_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `SVC_REQ_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `LINKAGE_ORDER_ITEM_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `CLI_ORDER_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 5 | `SEQ_NO` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `CS_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 7 | `CS_NO` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `CS_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `CS_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 10 | `CLI_ORDER_ITEM_CONTENT` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `CLI_ORDER_ITEM_COST` | NUMERIC | 16 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `PRESCRIBED_QTY` | NUMERIC | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `DOSE` | NUMERIC | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `DOSE_UNIT_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `EXEC_PLAN_PRESCRIBED_QTY` | NUMERIC | 16 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `PRESCRIBED_UNIT_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `ADVICE` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `URGENT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `LINKAGE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `LINKAGE_RULE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `LINKAGE_CALC_RULE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `ORDER_FLAG` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 23 | `CLINICAL_TRIAL_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `DAY_SURGERY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `CS_SET_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `CS_SET_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `EXTERNAL_PROVISION_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `SPECIAL_DISEASE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `CS_DISCOUNT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `DO_NOT_CHARGE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `SELF_PAYMENT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `REF_PRICE` | NUMERIC | 10 | 4 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `BILLING_ACTION_LOG_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 36 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 37 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 38 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `NODE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `PINTS_PURCH_ORDER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `CYCLE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `RESERVE_EXEC_PLACE` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `RESERVE_TIME_PERIOD` | VARCHAR | 17 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `RESERVE_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `CHARGE_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `NOT_MUTUALLY_RECOGNIZED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `CLINICAL_TRIAL_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `ANESTHESIA_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `OUTER_ORDER_ITEM_NO` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `USE_REASON` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `SEDATION_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `DISCOUNT_BATCH_SERIAL_NO` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `CONV_MED_PURCHASE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `DISCOUNT_BATCH_NO` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `CS_SET_ALL_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `CHEMOTHERAPY_DRUG_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `SUPERIOR_EMP_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `PARENT_CS_SET_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `PARENT_CS_SET_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `PRECIOUS_DRUG_PRESC_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `NARCOTIC_DRUG_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `TARGETED_MEDICINE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `IMMUNE_MEDICINE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `clinical_order_item`（`531346362138624`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346938421248`，并核对 job_id、task_id、table_name。
- 63 条字段记录，63 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
