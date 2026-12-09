# CHART_MAIN

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `CHART_MAIN` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 90 |
| DF 主键标志 | `CHART_MAIN_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CHART_MAIN_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `CHART_TEMPLATE_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `CHART_TEMPLATE_CLASS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `BUSINESS_UNIT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `CHART_MAIN_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `CHART_MAIN_DATE_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `CHART_MAIN_TIME_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `CHART_MAIN_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `SIGN1_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `SIGN2_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `SIGN3_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `SIGN4_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `SIGN5_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `SIGN6_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `SIGN7_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `SIGN1_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `SIGN2_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `SIGN3_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `SIGN4_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `SIGN5_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `SIGN6_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `SIGN7_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `CHART_MAIN_AUDIT_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `CHART_MAIN_ARCHIVE_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `CHART_TEMPLATE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `CHART_WRITE_AUDIT_FLOW_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `CHART_WRITE_AUDIT_NODE_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `CHART_MAIN_DATA_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `NEW_TEMPLATE_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `CHART_ASSESS_SHEET_TOTAL_POINT` | NUMERIC | 21 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `CHART_ASSESS_RISK_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `CHART_ASSESS_RISK_LEVEL_COLOR` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `CHART_ASSESS_RISK_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `CHART_ASSESS_POINT_SHOW_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `CHART_ASSESS_GRADE_SHOW_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `CHART_MAIN_SUBMIT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `CHART_OVERALL_SUBMIT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `CHART_PROCESS_SUBMIT_ID` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `CHART_SEALED_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `CHART_SEALED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `CHART_PRINT_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `CHART_PRINT_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `CHART_SPECIAL_PERMIT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `CHART_SPECIAL_PERMIT_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `CHART_SUBMIT_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `CHART_DATA_FUNCTION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `CHART_LAST_DIFFERENCE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `CHART_MAIN_CLASS_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `CHART_MAIN_VERSION_NO` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `CURRENT_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `CURRENT_WARD_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `CURRENT_ROOM_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `CURRENT_BED_NO` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `CHART_INDEX` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `CHART_MAIN_MODIFY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `HOSPITAL_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 60 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 61 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 62 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `CHART_MAIN_CA_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `SIGN3_CA_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `SIGN2_CA_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `CHART_OFD_ADDRESS` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `SIGN7_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `SIGN5_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `CHART_PDF_CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `CHART_PDF_ADDRESS` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `SIGN1_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `SIGN3_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `SIGN6_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `SIGN4_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `SIGN2_BY_URL` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `SIGN1_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `SIGN3_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `SIGN4_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `SIGN2_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `CHART_ASSESS_ITEMS_RESURT` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `SIGN5_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `SIGN6_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 85 | `TEMPLATE_VERSION_DESC` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `TEMPLATE_VERSION_NUMB` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `PRINT_TEMPATE_VERSION` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `SIGN7_BY_PHOTO_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `CHART_PRINT_LINE_NUMBER` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `CHART_PRINT_TEMPLATE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `chart_main`（`531346348408832`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346852839426`，并核对 job_id、task_id、table_name。
- 90 条字段记录，90 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
