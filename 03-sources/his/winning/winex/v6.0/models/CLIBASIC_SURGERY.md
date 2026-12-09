# CLIBASIC_SURGERY

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `CLIBASIC_SURGERY` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 40 |
| DF 主键标志 | `CLIBASIC_SURGERY_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CLIBASIC_SURGERY_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `SURGERY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `SURGERY_NO` | NVARCHAR | 64 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 4 | `SURGERY_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `SURGERY_GRADE_NAME` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `SURGERY_GRADE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `SH_SURGERY_GRADE_NAME` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `SH_SURGERY_GRADE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `SURGERY_INCISION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `SURGERY_INCISION_NAME` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `SURGERY_INCISION_ATTR_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `SURGERY_INCISION_ATTR_NAME` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `ENABLED_FLAG` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 14 | `CLI_SERVICE_MATCHED_FLAG` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 15 | `SURGERY_DIR_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `SURGERY_DIR_NO` | NVARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `SURGIRY_ROUTE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `SURGIRY_ROUTE_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `MAJOR_SURGERY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `CONCEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `MINI_INVASIVE_SURGERY_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `MEMO` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `HOSPITAL_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 25 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 26 | `OFFICIAL_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `PINYIN` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `WUBI` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `SHORTCUT` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 31 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `SUG_SURGERY_GRADE_CODE` | NUMERIC | 38 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `SUG_SURGERY_GRADE_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `PROVINCE_SURGERY_GRADE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `CHIEF_OPER_DEPARTMENT` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `PROVINCE_SURGERY_GRADE_NAME` | NVARCHAR | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `MEDTECH_END_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `MEDTECH_START_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `clibasic_surgery`（`533809444134912`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `533809476919296`，并核对 job_id、task_id、table_name。
- 40 条字段记录，40 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
