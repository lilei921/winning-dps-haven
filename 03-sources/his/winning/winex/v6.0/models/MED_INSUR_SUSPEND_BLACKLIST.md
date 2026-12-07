# MED_INSUR_SUSPEND_BLACKLIST · 医保停保黑名单

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 38b830c5-2fbb-af25-3891-7e7585d49abb |
| 表名 | `MED_INSUR_SUSPEND_BLACKLIST` |
| 表说明 | 医保停保黑名单 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 13 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_BLACKLIST_ID` | 黑名单标识 | java.lang.Long | 19 | 0 | 是 | 是 | 黑名单标识 | — |
| 1 | `FULL_NAME` | 姓名 | java.lang.String | 128 | 0 | 否 | 否 | 姓名 | — |
| 2 | `IDCARD_TYPE_CODE` | 身份证件类型 | java.lang.Long | 19 | 0 | 否 | 否 | 身份证件类型 | 身份证件类别（卫宁标）代码 |
| 3 | `IDCARD_NO` | 身份证件号 | java.lang.String | 64 | 0 | 否 | 否 | 身份证件号 | — |
| 4 | `INSURANCE_IDENTITY_TYPE` | 患者身份类型 | java.lang.Long | 19 | 0 | 否 | 否 | 患者身份类型 | 医保停保患者类型代码 |
| 5 | `INSURANCE_CARD_NO` | 医保卡号 | java.lang.String | 64 | 0 | 否 | 否 | 医保卡号 | — |
| 6 | `SUSPEND_START_AT` | 停保开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 停保开始日期时间 | — |
| 7 | `SUSPEND_END_AT` | 停保结束日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 停保结束日期时间 | — |
| 8 | `ENABLED_FLAG` | 启用标志 | java.lang.Long | 19 | 0 | 否 | 否 | 启用标志 | — |
| 9 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | 医院SOID | — |
| 10 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 是 | 逻辑删除 | — |
| 11 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | 创建日期时间 | — |
| 12 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 最后修改日期时间 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="MED_INSUR_SUSPEND_BLACKLIST", projectName="winex")`，采集日期 2026-12-07。
- classId `38b830c5-2fbb-af25-3891-7e7585d49abb` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
