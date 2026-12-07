# CONSUME_TRANSACTION · 消费交易

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | 1071CC53-3398-48D1-8D62-6FEF3B70F554 |
| 表名 | `CONSUME_TRANSACTION` |
| 表说明 | 消费交易 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 15 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `ACCOUNT_TRANSACTION_ID` | 账户交易标识 | java.lang.Long | 19 | 0 | 是 | 是 | 消费交易CONSUME_TRANSACTION实体的主键 | — |
| 1 | `REFUNDABLE_AMOUNT` | 可退费金额 | java.lang.Double | 16 | 6 | 否 | 是 | — | — |
| 2 | `MERCHANT_ID` | 商户标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 3 | `CHARGE_ID` | 收款标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `MERCHANT_BUSINESS_NO` | 商户业务号 | java.lang.String | 64 | 0 | 否 | 是 | — | — |
| 5 | `TXN_TITLE` | 交易标题 | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 6 | `BALANCE` | 待还款金额 | java.lang.Long | 16 | 6 | 否 | 否 | 待还款金额 | — |
| 7 | `TXN_DESCRIPTION` | 交易描述 | java.lang.String | 512 | 0 | 否 | 否 | — | — |
| 8 | `CONSUME_SELF_ACCOUNT_FLAG` | 消费本人账户标志 | java.lang.Long | 19 | 0 | 否 | 否 | description11 | — |
| 9 | `CONSUMED_BY` | 消费人员信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | description12 | — |
| 10 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 11 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 12 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 13 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 14 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="CONSUME_TRANSACTION", projectName="winex")`，采集日期 2026-12-07。
- classId `1071CC53-3398-48D1-8D62-6FEF3B70F554` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
