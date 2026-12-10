# APPOINTMENT

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `APPOINTMENT` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 50 |
| DF 主键标志 | `APPOINTMENT_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `APPOINTMENT_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `BIZ_RESOURCE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `BIZ_RESOURCE_NO` | VARCHAR | 16 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `INIT_VISIT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `INSUR_APPOINTMENT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `ESS_CHANNEL_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `CS_CHANNEL_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `ESS_CATEGORY_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `APPOINTMENT_SEQ_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `APPOINTMENT_PAYMENT_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `APPOINTING_OPERATOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `APPOINTMENT_PERSON_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `APPOINTMENT_PERSON_MOBILE` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `APPOINTED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `APPOINTMENT_NOTICE` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `CANCEL_CS_CHANNEL_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `CANCEL_METHOD_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `CANCELING_OPERATOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `CANCELED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `CANCEL_REASON` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `VISIT_LOCATION` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `ORIG_APP_SYSTEM_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 25 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 26 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 27 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `ORIGINAL_ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `ORIGINAL_APP_CATE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `PATIENT_NOTIFY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `POS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `CANCEL_POS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `ORIG_APP_SYSTEM_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `CANCEL_METHOD_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `APPOINTMENT_PAYMENT_STATUS_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `CS_CHANNEL_TYPE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `CANCEL_CS_CHANNEL_TYPE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `FREE_CHARGE_REASON` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `FULL_APPOINTMENT_MODE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `ENC_FREE_TYPE_DES` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `ENC_FREE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `MER_MID_LOAD_AT` | TIMESTAMP | 11 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `MER_TRANS_BACK_AT` | TIMESTAMP | 11 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `MER_TRANS_BACK_BATCH` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `MER_PROGRAM_RES_FLAG` | NUMERIC | 38 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `MER_PROGRAM_PROCESS_AT` | TIMESTAMP | 11 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `MER_PROGRAM_PROCESS_BATCH` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `MER_PROGRAM_PROCESS_ERROR` | VARCHAR | 500 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `MER_PROGRAM_BUSINESS_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `MER_PROGRAM_MODULE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `appointment`（`531113470242816`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531113568665667`，并核对 job_id、task_id、table_name。
- 50 条字段记录，50 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
