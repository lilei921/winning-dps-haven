# FREEZE_TRANS_RELIEVE_APP · 冻结记录解冻申请

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | 4f3c5f49-18a9-fe22-fea2-7aac07253f35 |
| 表名 | `FREEZE_TRANS_RELIEVE_APP` |
| 表说明 | 冻结记录解冻申请 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 16 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `FREEZE_TRANS_RELIEVE_APP_ID` | 冻结记录解冻申请标识 | java.lang.Long | 19 | 0 | 是 | 是 | 冻结记录解冻申请标识是冻结记录解冻申请表的主键标识 | — |
| 1 | `ACCOUNT_TRANSACTION_ID` | 账户交易标识 | java.lang.Long | 19 | 0 | 否 | 是 | 账户交易标识 | — |
| 2 | `APPLIED_BY` | 申请人标识 | java.lang.Long | 19 | 0 | 否 | 否 | 申请人标识 | — |
| 3 | `AUDITED_BY` | 审核人标识 | java.lang.Long | 19 | 0 | 否 | 否 | 审核人标识 | — |
| 4 | `APPLIED_AT` | 申请日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 申请时间 | — |
| 5 | `AUDITED_AT` | 审核日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 审核时间 | — |
| 6 | `PERSON_ID` | 患者标识 | java.lang.Long | 19 | 0 | 否 | 否 | 患者标识 | — |
| 7 | `ACCOUNT_ID` | 账户标识 | java.lang.Long | 19 | 0 | 否 | 否 | 账户标识 | — |
| 8 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | 备注 | — |
| 9 | `APPLIED_STATUS` | 申请状态 | java.lang.Long | 19 | 0 | 否 | 否 | 申请状态 | 申请状态代码 |
| 10 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 11 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 12 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 13 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 14 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 15 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="FREEZE_TRANS_RELIEVE_APP", projectName="winex")`，采集日期 2026-12-07。
- classId `4f3c5f49-18a9-fe22-fea2-7aac07253f35` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
