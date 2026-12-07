# MEDICINE_ALLERGY_HISTORY_OUT · 药品过敏史（院外）

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | d7e41ac7-efeb-a044-d6d1-ddde65d17c4e |
| 表名 | `MEDICINE_ALLERGY_HISTORY_OUT` |
| 表说明 | 药品过敏史（院外） |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 17 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `MEDICINE_ALLERGY_HISTORY_OUT_ID` | 药品过敏史（院外）标识 | java.lang.Long | 19 | 0 | 是 | 是 | 药品过敏史标识是药品过敏史（院外）的主键标识 | — |
| 1 | `PERSONAL_ALLERGY_HISTORY_OUT_ID` | 个人过敏史（院外）标识 | java.lang.Long | 19 | 0 | 否 | 是 | 药品过敏史中的个人过敏史标识 | — |
| 2 | `MEDICINE_ID` | 药品商品标识 | java.lang.Long | 19 | 0 | 否 | 否 | 药品商品的标识 | — |
| 3 | `COMMODITY_NAME_CHINESE` | 商品名（中文） | java.lang.String | 128 | 0 | 否 | 否 | 系统中标识一种商品的唯一中文名称 | — |
| 4 | `COMMODITY_NAME_ENGLISH` | 商品名（英文） | java.lang.String | 64 | 0 | 否 | 否 | 系统中标识一种商品的唯一英文名称 | — |
| 5 | `CADN_CODE` | 药品通用代码 | java.lang.Long | 19 | 0 | 否 | 否 | 药品通用服务在特定编码体系中的代码 | 药品服务代码 |
| 6 | `CADN_CHINESE` | 药品通用名称（中文） | java.lang.String | 128 | 0 | 否 | 否 | 系统中标识一种药品的唯一中文名称 | — |
| 7 | `CADN_ENGLISH` | 药品通用名称（英文） | java.lang.String | 128 | 0 | 否 | 否 | 系统中标识一种药品的唯一英文名称 | — |
| 8 | `PHARMACOLOGY_CLASS_CODE` | 药理分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 按药物的药理作用对药物进行的分类，其分类在特定编码体系中唯一的代码 | 药理分类代码 |
| 9 | `MEDICINE_CATEGORY_CODE` | 药品品种代码 | java.lang.Long | 19 | 0 | 否 | 否 | 药品品种代码 | 药品品种名代码 |
| 10 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 11 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 12 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 13 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 14 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 15 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 16 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | 业务来源医院SOID | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="MEDICINE_ALLERGY_HISTORY_OUT", projectName="winex")`，采集日期 2026-12-07。
- classId `d7e41ac7-efeb-a044-d6d1-ddde65d17c4e` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
