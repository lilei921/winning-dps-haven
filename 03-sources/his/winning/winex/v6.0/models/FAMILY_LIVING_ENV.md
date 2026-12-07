# FAMILY_LIVING_ENV · 家庭生活环境

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | d32235ae-3d3c-091c-9da7-109054cba2ae |
| 表名 | `FAMILY_LIVING_ENV` |
| 表说明 | 家庭生活环境 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 21 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `FAMILY_LIVING_ENV_ID` | 家庭生活环境标识 | java.lang.Long | 19 | 0 | 是 | 是 | 家庭生活环境标识 | — |
| 1 | `FAMILY_FILE_ID` | 家庭信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | 家庭信息标识 | — |
| 2 | `RECORD_AT` | 记录日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 记录日期时间 | — |
| 3 | `BUSINESS_HOSPITAL_SOID` | 业务发生医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | 业务发生医院SOID | — |
| 4 | `RESIDENTIAL_TYPE_CODE` | 居住类型 | java.lang.Long | 19 | 0 | 否 | 否 | 居住类型 | — |
| 5 | `RESIDENTIAL_AREA` | 居住面积 | java.lang.Long | 8 | 2 | 否 | 否 | 居住面积 | — |
| 6 | `RESIDENTIAL_LIGHT_CODE` | 居住采光 | java.lang.Long | 19 | 0 | 否 | 否 | 居住采光 | — |
| 7 | `HOUSE_AIR_CODE` | 住房通风 | java.lang.Long | 19 | 0 | 否 | 否 | 住房通风 | — |
| 8 | `HOUSE_WARM_CODE` | 住房保暖 | java.lang.Long | 19 | 0 | 否 | 否 | 住房保暖 | — |
| 9 | `AIR_HUMIDITY_CODE` | 空气湿度 | java.lang.Long | 19 | 0 | 否 | 否 | 空气湿度 | — |
| 10 | `KITCHEN_CODE` | 厨房 | java.lang.Long | 19 | 0 | 否 | 否 | 厨房 | — |
| 11 | `HYGIENE_CODE` | 卫生 | java.lang.Long | 19 | 0 | 否 | 否 | 卫生 | — |
| 12 | `WATER_QUALITY_CODE` | 水质 | java.lang.Long | 19 | 0 | 否 | 否 | 水质 | — |
| 13 | `SMOKE_EXHAUST_CODE` | 排烟 | java.lang.Long | 19 | 0 | 否 | 否 | 排烟 | — |
| 14 | `TOILET_TYPE_CODE` | 厕所类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 厕所类别代码 | — |
| 15 | `FUEL_TYPE_CODES` | 燃料类型类别代码集合 | java.lang.String | 128 | 0 | 否 | 否 | 燃料类型类别代码集合 | 燃料类型类别代码 |
| 16 | `DRINK_TYPE_CODES` | 饮水类别代码集合 | java.lang.String | 128 | 0 | 否 | 否 | 饮水类别代码 | 饮水类别代码 |
| 17 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | 医院SOID | — |
| 18 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | 逻辑删除 | — |
| 19 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | 创建日期时间 | — |
| 20 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 最后修改日期时间 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="FAMILY_LIVING_ENV", projectName="winex")`，采集日期 2026-12-07。
- classId `d32235ae-3d3c-091c-9da7-109054cba2ae` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
