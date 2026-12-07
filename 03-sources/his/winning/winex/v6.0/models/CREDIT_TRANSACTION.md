# CREDIT_TRANSACTION · 信用账户交易

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | E25721BF-AD2C-4F68-B386-9D45697F88E2 |
| 表名 | `CREDIT_TRANSACTION` |
| 表说明 | 信用账户交易 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 15 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `ACCOUNT_TRANSACTION_ID` | 账户交易标识 | java.lang.Long | 19 | 0 | 是 | 是 | 信用账户交易CREDIT_TRANSACTION实体的主键 | — |
| 1 | `CHARGE_ID` | 收款标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 2 | `BIZ_OPERATION_REASON_ID` | 业务操作原因标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 3 | `AVAILABLE_CREDIT` | 可用额度 | java.lang.Double | 16 | 6 | 否 | 否 | — | — |
| 4 | `EXPIRED_AT` | 失效日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | — | — |
| 5 | `QUOTA_SOURCE_TYPE_CODE` | 额度来源类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | description10 | — |
| 6 | `QUOTA_SOURCE_ID` | 额度来源标识 | java.lang.Long | 19 | 0 | 否 | 否 | description11 | — |
| 7 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 8 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 9 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 10 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 11 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 12 | `MED_INSTI_PAYMENT_METHOD_ID` | 医疗机构支付方式标识 | java.lang.Long | 19 | 0 | 否 | 否 | 医疗机构支付方式标识 | — |
| 13 | `MED_INSTI_PAYMENT_METHOD_CODE` | 支付方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 支付方式代码 | — |
| 14 | `LATEST_REPAY_FLAG` | 最新还款标志 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="CREDIT_TRANSACTION", projectName="winex")`，采集日期 2026-12-07。
- classId `E25721BF-AD2C-4F68-B386-9D45697F88E2` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
