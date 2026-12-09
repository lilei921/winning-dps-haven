# OUTPATIENT_ENCOUNTER

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `OUTPATIENT_ENCOUNTER` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 96 |
| DF 主键标志 | `ENCOUNTER_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `MAT_HIGH_RISK_ASSESS_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `BIZ_RESOURCE_POOL_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `ENCOUNTER_REGISTER_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `ENCOUNTER_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `CHECKED_IN_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `SCHEDULED_APPOINTED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `INIT_VISIT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `DAY_SURGERY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `DEFERRED_PAYMENT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `ADDITIONAL_NUMBER_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `DRUG_OBSERVATION_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `DUAL_CHANNEL_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `ENC_REG_SEQ_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `SPECIALTY_TYPE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `CLINIC_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `ENC_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `ESS_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 19 | `ESS_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `SCHEDULED_DOCTOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `SHIFT_DOCTOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `ENC_SCHEDULE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `ENC_DOC_RECEPTION_SHIFT_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `SCHEDULED_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `SCHEDULED_TIME` | VARCHAR | 10 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `SCHEDULED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `SCHEDULED_TIME_PERIOD` | VARCHAR | 16 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `FIRST_VISITED_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `FIRST_VISITED_MEDICAL_TEAM_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `FIRST_VISITED_DOCTOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `FIRST_VISITED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `VISITED_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `VISITED_MEDICAL_TEAM_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `VISITED_DOCTOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `VISITED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `VISITED_DOCTOR_ID_SET` | VARCHAR | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `VISITED_DOCTOR_NAME_SET` | VARCHAR | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `FIRST_FINISH_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `LAST_FINISH_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `CANCELLED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `ENCOUNTER_SPECIAL_REASON` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `MEMO` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 44 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 45 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 46 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `PARTOF_ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `RESEARH_PROJECT_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `REG_TERMINAL_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `ENCOUNTER_TIMES` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `HOSPITAL_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `PERSON_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `ENCOUNTER_SITE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `ENCOUNTER_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `ENCOUNTER_CAUSE` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `DAY_SURGERY_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `RELATED_ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `OPT_SPECIALITY_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `ENCOUNTER_AUDITED_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `PARTOF_ENC_REG_SEQ_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `ENCOUNTER_AUDITED_REASON` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `ENC_DEPT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `ENC_DOC_RECEPTION_SHIFT_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `SHIFT_DOCTOR_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `SCHEDULED_DOCTOR_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `ENC_DEPT_NAME` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `FIRST_VISITED_DOCTOR_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `VISITED_DEPT_NAME` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `ESS_TYPE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `VISITED_DOCTOR_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `FIRST_VISITED_DEPT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `SHIFT_DOCTOR_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `FIRST_VISITED_DEPT_NAME` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `ENCOUNTER_TYPE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `SCHEDULED_DOCTOR_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `ENCOUNTER_REGISTER_STATUS_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `VISITED_DEPT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `ENCOUNTER_STATUS_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `FIRST_VISITED_DOCTOR_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `VISITED_DOCTOR_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `ENCOUNTER_SITE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `MED_INSUR_ORG_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `INTERNET_BUY_FLAG` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 85 | `SIGN_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `PATIENT_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `SIGN_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `REMARK` | NVARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `IDCARD_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `OPT_CHANNEL_SPECIALITY_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `IDCARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 92 | `SPP_ECC_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 93 | `BIZ_OPERATION_REASON_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 94 | `OLD_PERSON_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 95 | `BIZ_OPERATION_REASON_DESC` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 96 | `CONTINUOUS_TREATMENT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `outpatient_encounter`（`531115484168192`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531116628402412`，并核对 job_id、task_id、table_name。
- 96 条字段记录，96 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
