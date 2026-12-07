# PSYCHOTROPICS_ARCHIVE · 精麻毒放代办档案

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 6894ea3e-1f52-5047-cae8-d9679bf5b098 |
| 表名 | `PSYCHOTROPICS_ARCHIVE` |
| 表说明 | 精麻毒放代办档案 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 17 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PSYCHOTROPICS_ARCHIVE_ID` | 精麻毒档案标识 | java.lang.Long | 19 | 0 | 是 | 是 | description1 | — |
| 1 | `PSYCHOTROPICS_ARCHIVE_NO` | 精麻毒档案编号 | java.lang.String | 256 | 0 | 否 | 否 | description7 | — |
| 2 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 3 | `RECORDED_AT` | 建档时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | description2 | — |
| 4 | `RECORDED_BY` | 建档操作员标识 | java.lang.Long | 19 | 0 | 否 | 否 | description3 | — |
| 5 | `PSYCHOTROPICS_ARCHIVE_CODE` | 精麻毒放档案类型 | java.lang.Long | 19 | 0 | 否 | 否 | description4 | — |
| 6 | `PSYCHOTROPICS_ARCHV_VALID_DAYS` | 精麻毒放建档有效天数 | java.lang.Integer | — | 0 | 否 | 否 | description12 | — |
| 7 | `PSYCHOTROPICS_ARCHV_EXPIRED_AT` | 精麻毒放建档有效期 | java.time.LocalDateTime | — | 0 | 否 | 否 | description13 | — |
| 8 | `AGENT_FLAG` | 有代办人标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有代办人标志 | — |
| 9 | `BIZ_ROLE_CONTACT_ID` | 代办人业务角色联系人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | description5 | — |
| 10 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 11 | `ALLERGY_DESC` | 患者过敏史 | java.lang.String | 500 | 0 | 否 | 否 | — | — |
| 12 | `USAGE_INSTRUCTIONS` | 使用说明 | java.lang.String | max | 0 | 否 | 否 | — | — |
| 13 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 14 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 15 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 16 | `PSYCHOTROPICS_STATUS_CODE` | 档案生效状态代码 | java.lang.Long | 19 | 0 | 否 | 否 | 档案生效状态 | 审核状态代码 |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PSYCHOTROPICS_ARCHIVE", projectName="winex")`，采集日期 2026-12-07。
- classId `6894ea3e-1f52-5047-cae8-d9679bf5b098` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
