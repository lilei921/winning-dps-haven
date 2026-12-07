# BIZ_ROLE_IDENTITY_INDEX · 业务角色身份标识索引信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | CC786753-1833-42AE-9E86-25006BA6239C |
| 表名 | `BIZ_ROLE_IDENTITY_INDEX` |
| 表说明 | 业务角色身份标识索引信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 12 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `BIZ_ROLE_IDENTITY_INDEX_ID` | 业务角色身份标识索引标识 | java.lang.Long | 19 | 0 | 是 | 是 | 业务角色身份标识索引标识是业务角色身份标识索引信息表的唯一标识 | — |
| 1 | `BIZ_ROLE_ID` | 业务角色标识 | java.lang.Long | 19 | 0 | 否 | 是 | 业务角色的标识 | — |
| 2 | `IDENTITY_TYPE_CODE` | 身份标识类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 身份标识类型在特定编码体系中的代码 | 身份标识类型代码 |
| 3 | `IDENTITY_NO` | 身份标识号码 | java.lang.String | 64 | 0 | 否 | 否 | 标识患者身份的信息在编码体系中的代码 | — |
| 4 | `EXPIRED_AT` | 有效期截止日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 有效期截止当时的公元纪年日期时间 | — |
| 5 | `ENABLED_FLAG` | 启用标志 | java.lang.Long | 19 | 0 | 否 | 否 | 标识业务角色身份标识索引信息是否启用 | 标志代码 |
| 6 | `MED_INSTI_INSUR_ID` | 医疗机构的医疗保险标识 | java.lang.Long | 19 | 0 | 否 | 否 | 医疗机构的医疗保险标识 | — |
| 7 | `IDENTITY_COMPANY_ID` | 身份单位标识 | java.lang.Long | 19 | 0 | 否 | 否 | 身份公司标识 | — |
| 8 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 9 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 10 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 11 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="BIZ_ROLE_IDENTITY_INDEX", projectName="winex")`，采集日期 2026-12-07。
- classId `CC786753-1833-42AE-9E86-25006BA6239C` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
