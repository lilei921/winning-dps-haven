# MRAS_BUSINESS_DEATH

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `MRAS_BUSINESS_DEATH` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 44 |
| DF 主键标志 | `MRAS_BUSINESS_DEATH_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `MRAS_BUSINESS_DEATH_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `MRAS_TARGET_DEFINITION_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `PERSON_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `CURRENT_ADMITTER_NAME` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `CURRENT_ATTENDER_NAME` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `CHIEF_DOCTOR_NAME` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `CURRENT_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `CURRENT_DEPT_NAME` | NVARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `CURRENT_MEDICAL_GROUP_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `CURRENT_MEDICAL_GROUP_NAME` | NVARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `ADMITTED_TO_WARD_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `DEATH_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `FINISH_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `TIMEOUT_DAY` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `IS_AUTOPSY` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `TIMEOUT_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `AUTOPSY_DISC_FINISH_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `TIMEOUT_HOURS` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `HOSPITAL_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 22 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 23 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 24 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `MRAS_EVENT_DEFINE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `IMRN` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `SHOULD_UPLOAD_RECORD` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `MEDICAL_DISPUTE_CASE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `EVENT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `MEDICAL_DEPT_ORGANIZED` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `EVENT_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `REQUIRED_UPLOAD_RECORD` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `CHIEF_PHYSICIAN_CHAIRED` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `EVENT_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `DEATH_DISCUSSED_IN_DAYS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `EXTRACT_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `BIZ_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `HOST_EMPLOYEE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `HOST_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `MRAS_BUSINESS_INDEX_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 43 | `WARD_DISCHARGED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `VERSION` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `mras_business_death`（`533809439539200`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809479983105`，并核对 job_id、task_id、table_name。
- 44 条字段记录，44 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
