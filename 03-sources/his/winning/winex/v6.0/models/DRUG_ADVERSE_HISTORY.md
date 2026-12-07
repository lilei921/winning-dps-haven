# DRUG_ADVERSE_HISTORY · 药品不良反应历史

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | de5727df-3ef1-a703-9e0a-e113e40efede |
| 表名 | `DRUG_ADVERSE_HISTORY` |
| 表说明 | 药品不良反应历史 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 14 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `DRUG_ADVERSE_HISTORY_ID` | 药品不良反应历史标识 | java.lang.Long | 19 | 0 | 是 | 是 | 药品不良反应历史 | — |
| 1 | `PERSONAL_ADVERSE_REACTION_ID` | 药品不良反应标识 | java.lang.Long | 19 | 0 | 否 | 是 | 药品不良反应标识 | — |
| 2 | `PHARMACOLOGY_CLASS_CODE` | 药理分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 药理分类代码 | — |
| 3 | `MEDICINE_ID` | 药品商品标识 | java.lang.Long | 19 | 0 | 否 | 否 | 药品商品标识 | — |
| 4 | `MEDICINE_NAME` | 药品商品名称 | java.lang.String | 128 | 0 | 否 | 否 | 药品商品名称 | — |
| 5 | `ADVERSE_TYPE_CODE` | 不良反应分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 不良反应分类代码 | — |
| 6 | `ADVERSE_CRITICALITY_CODE` | 不良反应程度代码 | java.lang.Long | 19 | 0 | 否 | 否 | 不良反应程度 | — |
| 7 | `ADVERSE_DESC` | 不良反应描述 | java.lang.String | 128 | 0 | 否 | 否 | 不良反应描述 | — |
| 8 | `RECORDED_AT` | 记录日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 记录日期时间 | — |
| 9 | `RECORDED_BY` | 记录人 | java.lang.Long | 19 | 0 | 否 | 否 | 记录人 | — |
| 10 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | 医院SOID | — |
| 11 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 是 | 逻辑删除 | — |
| 12 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | 创建日期时间 | — |
| 13 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 最后修改日期时间 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="DRUG_ADVERSE_HISTORY", projectName="winex")`，采集日期 2026-12-07。
- classId `de5727df-3ef1-a703-9e0a-e113e40efede` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
