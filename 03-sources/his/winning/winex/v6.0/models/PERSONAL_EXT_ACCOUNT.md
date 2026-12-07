# PERSONAL_EXT_ACCOUNT · 个人外部账户

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | ba27764c-27c8-959e-f693-9a19963f0175 |
| 表名 | `PERSONAL_EXT_ACCOUNT` |
| 表说明 | 个人外部账户 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 16 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_EXT_ACCOUNT_ID` | 个人外部账户标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人外部账户标识 | — |
| 1 | `PERSON_ID` | 个人标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人标识 | — |
| 2 | `ACCOUNT_TYPE_CODE` | 账户类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | — | 账户类型代码 |
| 3 | `ACCOUNT_STATUS` | 账户状态 | java.lang.Long | 19 | 0 | 否 | 是 | — | 账户状态代码 |
| 4 | `ACCOUNT_BALANCE` | 账户余额 | java.lang.Long | 16 | 6 | 否 | 否 | 账户余额 | — |
| 5 | `IMPORT_FLAG` | 转入标志 | java.lang.Long | 19 | 0 | 否 | 否 | 转入标志 | — |
| 6 | `IP_ADRESS` | 终端IP | java.lang.String | 32 | 0 | 否 | 否 | 终端IP | — |
| 7 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 8 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 9 | `CREATED_AT` | 创建日期时间 | java.util.Date | — | 0 | 否 | 是 | — | — |
| 10 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 11 | `MODIFIED_AT` | 最后修改日期时间 | java.util.Date | — | 0 | 否 | 否 | — | — |
| 12 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 13 | `REG_TERMINAL_NO` | 注册终端编号 | java.lang.String | 64 | 0 | 否 | 否 | 注册终端编号 | — |
| 14 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 15 | `SOURCE_HOSPITAL_AREA_ID` | 业务来源院区标识 | java.lang.Long | 19 | 0 | 否 | 否 | 业务来源院区标识 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_EXT_ACCOUNT", projectName="winex")`，采集日期 2026-12-07。
- classId `ba27764c-27c8-959e-f693-9a19963f0175` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
