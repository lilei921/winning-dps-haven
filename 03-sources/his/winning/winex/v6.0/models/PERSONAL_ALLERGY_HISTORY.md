# PERSONAL_ALLERGY_HISTORY · 个人过敏史

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 01B819FD-E07A-47E9-846F-A3E5C5B4559E |
| 表名 | `PERSONAL_ALLERGY_HISTORY` |
| 表说明 | 个人过敏史 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 22 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_ALLERGY_HISTORY_ID` | 个人过敏史标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人过敏史标识是个人过敏史表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人过敏史中的个人信息标识 | — |
| 2 | `ALLERGEN_TYPE_CODE` | 过敏源类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识过敏源类型在特定编码体系中唯一的代码 | 过敏源类型代码 |
| 3 | `ALLERGEN_CLASS_CODE` | 过敏源分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识过敏源类别在特定编码体系中的代码 | — |
| 4 | `ALLERGEN_CODE` | 过敏源代码 | java.lang.Long | 19 | 0 | 否 | 否 | 诱发个体过敏性疾病的物质在特定编码体系中的代码 | 过敏源代码 |
| 5 | `ALLERGY_RESULT_CODE` | 过敏结果代码 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏结果在特定编码体系中的代码 | 过敏结果代码 |
| 6 | `ALLERGY_SYMPTOM` | 过敏症状 | java.lang.String | 128 | 0 | 否 | 否 | 是人对正常物质（过敏源）的一种不正常的反应后，身体或心理发生的一种异常现象 | — |
| 7 | `ALLERGEN_CRITICALITY_CODE` | 过敏严重程度代码 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏严重程度在特定编码体系中的代码 | 过敏严重程度代码 |
| 8 | `DIAGNOSED_AT` | 确诊日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 对患者所患疾病做出明确诊断当日的公元纪年日期和时间的完整描述 | — |
| 9 | `ALLERGY_HISTORY_SOURCE_CODE` | 过敏数据来源渠道代码 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏数据来源渠道在特定编码体系中的代码 | 过敏数据来源渠道代码 |
| 10 | `ALLERGY_SOURCES` | 过敏信息来源 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏数据来源 | 过敏信息来源代码 |
| 11 | `FIRST_CHECKED_BY` | 过敏审核操作员一标识 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏审核操作员一标识 | — |
| 12 | `SECOND_CHECKED_BY` | 过敏审核操作员二标识 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏审核操作员二标识 | — |
| 13 | `OPERATED_BY` | 操作人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 标识为操作人员的代码 | — |
| 14 | `OPERATED_AT` | 操作日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 操作当时的公元纪年的完整日期时间 | — |
| 15 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 16 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 17 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 18 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 19 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | 业务来源医院SOID | — |
| 20 | `ALLERGEN_TYPE_CHINESE` | 过敏源类型（中文） | java.lang.String | 256 | 0 | 否 | 否 | 过敏源类型（中文） | — |
| 21 | `BAN_PRESCRIPTION_FLAG` | 禁止处方标志 | java.lang.Long | 19 | 0 | 否 | 否 | 禁止处方标志 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_ALLERGY_HISTORY", projectName="winex")`，采集日期 2026-12-07。
- classId `01B819FD-E07A-47E9-846F-A3E5C5B4559E` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
