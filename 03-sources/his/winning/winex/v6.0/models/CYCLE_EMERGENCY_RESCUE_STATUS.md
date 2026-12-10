# CYCLE_EMERGENCY_RESCUE_STATUS

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `CYCLE_EMERGENCY_RESCUE_STATUS` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 35 |
| DF 主键标志 | `CYCLE_EMERGENCY_RESCUE_STATUS_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `CYCLE_EMERGENCY_RESCUE_STATUS_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `PERSON_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `ENTRY_WARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 5 | `CYCLE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 6 | `CYCLE_TYPE_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 7 | `NODE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `NODE_TYPE_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `OPERATOR_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `OPERATOR_BY_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `OPERATOR_BY_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `OPERATOR_BY_DEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `OPERATOR_BY_DEPT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `OPERATOR_BY_DEPT_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `OPERATOR_BY_WARD_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `OPERATOR_BY_WARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `OPERATOR_BY_WARD_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `OPERATE_HOSP_AREA_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `OPERATE_HOSP_AREA_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `OPERATE_HOSP_AREA_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `OPERATE_TIME` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `OPERATE_REASON` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `NODE_CONTENT` | NCLOB | -1 | -1 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `SOURCE_SYSTEM` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `TAB_COL_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `TAB_COL_VALUE` | VARCHAR | 50 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `CYCLE_NODE_OPERATE_TYPE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `VALID_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 30 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 31 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 32 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `BUSI_OCCUR_TIME` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/gp/ods/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `cycle_emergency_rescue_status`（`531346366730240`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531346947502080`，并核对 job_id、task_id、table_name。
- 35 条字段记录，35 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
