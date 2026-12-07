# PERSONAL_SURGERY_HISTORY · 个人手术史

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 9091618C-85BB-4804-84B1-9861FB7C81A2 |
| 表名 | `PERSONAL_SURGERY_HISTORY` |
| 表说明 | 个人手术史 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 25 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_SURGERY_HIS_ID` | 个人手术史标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人手术史标识是个人手术史表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 2 | `RECORD_AT` | 记录日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | — | — |
| 3 | `BUSINESS_HOSPITAL_SOID` | 业务发生医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `SURGERY_CODE` | 手术代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | 手术操作国家临床版 3.0(2022 汇总版)分类代码 |
| 5 | `SURGERY_NAME` | 手术名称 | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 6 | `SURGERY_DATE` | 手术日期 | java.time.LocalDate | 0 | 0 | 否 | 否 | — | — |
| 7 | `SURGERY_YEAR` | 手术年份 | java.lang.String | 4 | 0 | 否 | 否 | — | — |
| 8 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 9 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 10 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 11 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 12 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 13 | `SURGERY_TYPE_CODE` | 手术类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 手术类型代码 | 手术类型代码 |
| 14 | `SURGERY_METHOD_CODE` | 手术方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 手术方式代码 | 剖宫产手术方式代码 |
| 15 | `SURGERY_OTHER_METHOD` | 其他手术方式 | java.lang.String | 256 | 0 | 否 | 否 | 其他手术方式 | — |
| 16 | `SURGERY_INDICATION` | 手术指征 | java.lang.String | 256 | 0 | 否 | 否 | 手术指征 | — |
| 17 | `POSTPARTUM_BLEEDING_FLAG` | 有无产后出血标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有无产后出血标志 | — |
| 18 | `SURGERY_BLOOD_FLAG` | 有无输血标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有无输血标志 | — |
| 19 | `INFECTION_FLAG` | 有无感染标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有无感染标志 | — |
| 20 | `INFECTION_DESC` | 感染说明 | java.lang.String | 256 | 0 | 否 | 否 | 感染说明 | — |
| 21 | `NEWBORN_WEIGHT` | 新生儿体重（g） | java.lang.Long | — | 0 | 否 | 否 | 新生儿体重（g） | — |
| 22 | `SURGERY_HOSPITAL_NAME` | 手术医院名称 | java.lang.String | 256 | 0 | 否 | 否 | 手术医院名称 | — |
| 23 | `SURGERY_HOSPITAL_LEVEL_CODE` | 手术医院级别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 手术医院级别 | 手术医院级别代码 |
| 24 | `PREGNANT_HISTORY_DETAIL_ID` | 孕产史明细标识 | java.lang.Long | 19 | 0 | 否 | 否 | 孕产史明细标识 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_SURGERY_HISTORY", projectName="winex")`，采集日期 2026-12-07。
- classId `9091618C-85BB-4804-84B1-9861FB7C81A2` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
