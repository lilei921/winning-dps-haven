# PERSON_ADD_STATISTICS · 患者新增档案统计

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 9777d20b-d87e-16b2-4fca-4a342684c4de |
| 表名 | `PERSON_ADD_STATISTICS` |
| 表说明 | 患者新增档案统计 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 16 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_ADD_STATISTICS_ID` | 患者新增档案统计标识 | java.lang.Long | 19 | 0 | 是 | 是 | 患者新增档案统计标识是患者新增档案统计的主键标识 | — |
| 1 | `STAT_YEAR` | 统计年份 | java.lang.String | 50 | 0 | 否 | 否 | — | — |
| 2 | `STAT_QUARTER` | 统计季度 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 3 | `STAT_MONTH` | 统计月份 | java.lang.String | 10 | 0 | 否 | 否 | — | — |
| 4 | `WEEK_OF_YEAR` | 统计年所在星期 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 5 | `WEEK_OF_MONTH` | 统计月所在星期 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 6 | `STAT_DATE` | 统计日期 | java.util.Date | — | 0 | 否 | 否 | — | — |
| 7 | `MAIN_CATEGORY_CODE_STR` | 大类 | java.lang.String | 256 | 0 | 否 | 否 | 大类（概念域），如性别 | — |
| 8 | `SUB_CATEGORY_CODE_STR` | 小类 | java.lang.String | 256 | 0 | 否 | 否 | 小类（术语），如男、女 | — |
| 9 | `TOTAL_COUNT` | 统计数量 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 10 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 11 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 12 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 13 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 14 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 15 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSON_ADD_STATISTICS", projectName="winex")`，采集日期 2026-12-07。
- classId `9777d20b-d87e-16b2-4fca-4a342684c4de` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
