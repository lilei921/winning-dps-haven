# PATIENT · 患者信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | AEAC53F6-29D4-44BA-980A-721338B7A3CD |
| 表名 | `PATIENT` |
| 表说明 | 患者信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 17 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PATIENT_ID` | 患者信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 患者信息标识是患者信息表的唯一标识 | — |
| 1 | `BIZ_ROLE_ID` | 业务角色标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `OMRN` | 门（急）诊病历号 | java.lang.String | 30 | 0 | 否 | 否 | — | — |
| 3 | `IMRN` | 住院病历号 | java.lang.String | 24 | 0 | 否 | 否 | — | — |
| 4 | `TMP_IMRN` | 临时住院号 | java.lang.String | 24 | 0 | 否 | 否 | 临时住院号，主要用于再下一次住院时，判断如果上一次是临时住院号，需要重新生成正式住院号，并清空临时住院号 | — |
| 5 | `PATIENT_SOURCE_CODE` | 患者来源代码 | java.lang.Long | 19 | 0 | 否 | 否 | description9 | — |
| 6 | `CASE_NO` | 病案号 | java.lang.String | 32 | 0 | 否 | 否 | 病案号 | — |
| 7 | `NEWBORN_CASE_NO` | 新生儿病案号 | java.lang.String | 32 | 0 | 否 | 否 | 新生儿病案号 | — |
| 8 | `OUTP_VISIT_TIMES` | 门诊就诊次数 | java.lang.Integer | — | 0 | 否 | 否 | 门诊就诊次数 | — |
| 9 | `HOSP_TIMES` | 住院次数 | java.lang.Integer | — | 0 | 否 | 否 | 住院次数 | — |
| 10 | `HOSP_CANCLE_TIMES` | 住院退院次数 | java.lang.Integer | — | 0 | 否 | 否 | 住院退院次数 | — |
| 11 | `ENCOUNTER_IDENTITY_CODE` | 最新就诊身份标识类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 最新就诊身份标识类型 | 身份标识类型代码 |
| 12 | `ENCOUNTER_IDENTITY_NO` | 最新就诊身份标识号码 | java.lang.String | 256 | 0 | 否 | 否 | 最新就诊身份标识号码 | — |
| 13 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 14 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 15 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 16 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PATIENT", projectName="winex")`，采集日期 2026-12-07。
- classId `AEAC53F6-29D4-44BA-980A-721338B7A3CD` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
