# CHART_ITEM_VALUE

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `CHART_ITEM_VALUE` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 47 |
| DF 主键标志 | `CHART_ITEM_VALUE_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CHART_ITEM_VALUE_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `CHART_MAIN_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 3 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `CHART_MAIN_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `CHART_ITEM_ID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 7 | `CHART_ITEM_OBJECT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `CHART_ITEM_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `STRING_VALUE` | NVARCHAR | 1024 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `LONG_VALUE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `NUMBER_VALUE` | NUMERIC | 19 | 5 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `DATETIME_VALUE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `DATE_VALUE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `TIME_VALUE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `VALUE_NULL_REASON` | NCLOB | -1 | -1 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `CHART_ITEM_VALUE_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `IMPORT_CHART_ITEM_VALUE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `CONCEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `LIST_CONCEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `VALUE_CONCEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `CHART_ITEM_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `CHART_ITEM_DATA_RELEVANCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `CHART_ITEM_DATA_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `CHART_ITEM_VALUE_CONTENT` | NCLOB | -1 | -1 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `CHART_ITEM_VALUE_CONTENT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `CHART_ITEM_VALUE_CONTENT_DESC` | NCLOB | -1 | -1 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `CHART_ITEM_VALUE_CUSTOM_DESC` | VARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `PINYIN` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `WUBI` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `SHORTCUT` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `CHART_LIST_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `CHART_LIST_OBJECT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `CHART_LIST_MAIN_ITEM_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `SEQ_NO` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `CHART_ASSESS_ITEM_OPTION_SCORE` | NUMERIC | 21 | 2 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `CHART_MAIN_SUBMIT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `CHART_ITEM_VALUE_MODIFY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `CHART_MAIN_CUSTOM_FIELD_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `CHART_MAIN_CUSTOM_FIELD_NAME` | NVARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 41 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 42 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 43 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `OPTION_SEQ_NO` | NUMERIC | 38 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `NIS_DATA_POOL_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `chart_item_value`（`531346343841792`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346797043712`，并核对 job_id、task_id、table_name。
- 47 条字段记录，47 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
