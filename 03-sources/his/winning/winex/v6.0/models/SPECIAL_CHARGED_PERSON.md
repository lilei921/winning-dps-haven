# SPECIAL_CHARGED_PERSON · 特殊收费患者

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 566df039-9592-4ae2-a8bd-55314bb59d2a |
| 表名 | `SPECIAL_CHARGED_PERSON` |
| 表说明 | 特殊收费患者 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 14 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `SPECIAL_CHARGED_PERSON_ID` | 特殊收费患者标识 | java.lang.Long | 19 | 0 | 是 | 是 | 特殊收费患者标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `ENABLED_FLAG` | 启用标志 | java.lang.Long | 19 | 0 | 否 | 是 | 启用标志 | — |
| 3 | `START_AT` | 特殊收费患者启用开始日期 | java.time.LocalDateTime | — | 0 | 否 | 否 | 特殊计费患者启用开始日期 | — |
| 4 | `END_AT` | 特殊收费患者启用结束日期 | java.time.LocalDateTime | — | 0 | 否 | 否 | 特殊收费患者启用结束日期 | — |
| 5 | `SPECIAL_CHARGED_PER_TYPE_CODE` | 特殊收费患者类型代码(作废) | java.lang.Long | 19 | 0 | 否 | 否 | 特殊收费患者类型代码(作废) | — |
| 6 | `SPECIAL_CHARGED_PER_TAG_ID` | 特殊收费患者标签标识 | java.lang.Long | 19 | 0 | 否 | 否 | 特殊收费患者标签标识 | — |
| 7 | `SPECIAL_CHARGED_PERSON_STATUS` | 特殊收费患者状态 | java.lang.Long | 19 | 0 | 否 | 否 | 特殊患者状态 | — |
| 8 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 9 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 10 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 11 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 创建人员标识 | — |
| 12 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 13 | `MODIFIED_BY` | 修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 修改人员标识 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="SPECIAL_CHARGED_PERSON", projectName="winex")`，采集日期 2026-12-07。
- classId `566df039-9592-4ae2-a8bd-55314bb59d2a` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
