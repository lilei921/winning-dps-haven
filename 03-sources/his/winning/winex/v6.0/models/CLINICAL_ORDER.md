# CLINICAL_ORDER

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `CLINICAL_ORDER` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 101 |
| DF 主键标志 | `CLI_ORDER_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CLI_ORDER_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `PARTOF_CLI_ORDER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 5 | `PARTOF_ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `ENCOUNTER_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `SEQ_NO` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `CLI_ORDER_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `ORDER_PERIOD_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `CLI_ORDER_SCENARIO_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `CLI_ORDER_SOURCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `TEMPLATE_SOURCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `CLI_ORDER_SOURCE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `CLI_ORDER_PROVENANCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `CLI_ORDER_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `CLI_ORDER_CHARGE_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `CLI_ORDER_EXEC_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `CLI_ORDER_NURSING_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `VERIFIED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `DELAY_AUDIT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `PRESCRIBING_DOCTOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `PRESCRIBING_DOCTOR_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `PRESCRIBING_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `PRESCRIBING_WARD_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `PRESCRIBING_HOSP_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `PRESCRIBING_AREA_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `PRESCRIBED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `BEGIN_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `PRESCRIPTION_ACCEPTED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `PRESCRIPTION_ACCEPTED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `VERIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `VERIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `BILLING_NURSE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `EXEC_NURSE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `EXEC_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `EXEC_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `EXEC_LOCATION_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `EXEC_HOSP_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `EXEC_HOSPITAL_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `FIRST_BEGIN_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `TERMINATION_REQUESTED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `TERMINATION_REQUESTED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `TERMINATION_ACCEPTED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `TERMINATION_ACCEPTED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `EXEC_PLAN` | VARCHAR | 2048 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `FIRST_DAY_EXEC_COUNT` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `LAST_DAY_EXEC_COUNT` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `EXEC_PLAN_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `TERMINATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `TERMINATED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `CANCELLED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `CANCELLED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `ELECTRONIC_SIGNATURE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `CLINICAL_NOTES` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `EXTERNAL_SYSTEM_ORDER_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `START_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `EXEC_DAYS_OF_WEEK` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `FREQ_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 60 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 61 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 62 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `DOSAGE_ROUTE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `DAYS_OF_USE` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `USAGE_DESC_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `RETURN_REASON` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `OUTER_ORDER_NO` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `CLI_ORDER_OWING_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `PROMPTED_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `MED_INSUR_ORG_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `ACCOUNTING_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `CONV_MED_PURCHASE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `ORDER_APPROVAL_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `ORDER_APPROVAL_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `APPROVAL_CONFIRMED_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `BOOK_KEPT_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `APPROVAL_CONFIRMED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `PRE_VISIT_ORDER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `ORDER_APPROVAL_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `OUTP_CERT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `APPROVAL_CONFIRMED_NO` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `TRAINEE_DOCTOR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 85 | `REVIEW_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `MER_MID_LOAD_AT` | TIMESTAMP | 11 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `MER_TRANS_BACK_AT` | TIMESTAMP | 11 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `MER_TRANS_BACK_BATCH` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `MER_PROGRAM_RES_FLAG` | NUMERIC | 38 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `MER_PROGRAM_PROCESS_AT` | TIMESTAMP | 11 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `MER_PROGRAM_PROCESS_BATCH` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 92 | `MER_PROGRAM_PROCESS_ERROR` | VARCHAR | 500 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 93 | `MER_PROGRAM_BUSINESS_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 94 | `MER_PROGRAM_MODULE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 95 | `SEAT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 96 | `REFUND_PURPOSE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 97 | `SECRET_SHOW_DETAIL_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 98 | `CLI_ORDER_TEMPLATE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 99 | `CLI_ORDER_TEMPLATE_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 100 | `ORDER_TREATMENT_DURATION` | NUMERIC | 19 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 101 | `DAY_CHEMOTHERAPY_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `clinical_order`（`531346357600256`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346927058944`，并核对 job_id、task_id、table_name。
- 101 条字段记录，101 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
