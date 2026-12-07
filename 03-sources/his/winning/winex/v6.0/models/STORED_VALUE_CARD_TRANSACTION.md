# STORED_VALUE_CARD_TRANSACTION · 储值卡交易

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | 85fd3d00-082a-48ec-1065-81557440cede |
| 表名 | `STORED_VALUE_CARD_TRANSACTION` |
| 表说明 | 储值卡交易 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 29 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `STORED_VALUE_CARD_TRAN_ID` | 储值卡交易标识 | java.lang.Long | 19 | 0 | 是 | 是 | 储值卡交易标识是储值卡交易的主键标识 | — |
| 1 | `CARD_NO` | 卡号 | java.lang.String | 64 | 0 | 否 | 否 | 卡号 | — |
| 2 | `TXN_SEQ_NO` | 交易流水号 | java.lang.String | 64 | 0 | 否 | 否 | 交易流水号 | — |
| 3 | `HIS_TXN_SEQ_NO` | HIS交易流水号 | java.lang.String | 64 | 0 | 否 | 否 | HIS交易流水号 | — |
| 4 | `TRANSACTION_TYPE_CODE` | 交易类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 交易类型代码 | 账户交易类型代码 |
| 5 | `TRANSACTION_TYPE_CPT_ID` | 交易类型概念标识 | java.lang.Long | 19 | 0 | 否 | 否 | 交易类型概念标识 | — |
| 6 | `TRANSACTION_STATUS_CODE` | 交易状态代码 | java.lang.Long | 19 | 0 | 否 | 否 | 交易状态代码 | 账户交易状态代码 |
| 7 | `TRANSACTION_STATUS_CPT_ID` | 交易状态概念标识 | java.lang.Long | 19 | 0 | 否 | 否 | 交易状态概念标识 | — |
| 8 | `TXN_AMOUNT` | 交易金额 | java.lang.Long | 16 | 6 | 否 | 否 | 交易金额 | — |
| 9 | `GIFT_AMOUNT` | 赠送金额 | java.lang.Long | 16 | 6 | 否 | 否 | 赠送金额 | — |
| 10 | `ACTUAL_AMOUNT` | 实际到账金额 | java.lang.Long | 16 | 6 | 否 | 否 | 实际到账金额 | — |
| 11 | `TXN_AT` | 交易日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 交易时间 | — |
| 12 | `TXN_BY` | 交易操作员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 交易操作员标识 | — |
| 13 | `CARD_BALANCE` | 交易后卡余额 | java.lang.Long | 16 | 6 | 否 | 否 | 交易后卡余额 | — |
| 14 | `PRINCIPAL_BALANCE` | 交易后本金余额 | java.lang.Long | 16 | 6 | 否 | 否 | 交易后本金余额 | — |
| 15 | `GIFT_BALANCE` | 交易后赠送余额 | java.lang.Long | 16 | 6 | 否 | 否 | 交易后赠送余额 | — |
| 16 | `RELATED_TXN_SEQ_NO` | 关联交易流水号 | java.lang.String | 64 | 0 | 否 | 否 | 关联交易流水号 | — |
| 17 | `RELATED_TRANSACTION_ID` | 关联交易标识 | java.lang.Long | 19 | 0 | 否 | 否 | 关联交易标识 | — |
| 18 | `CHARGE_ID` | 收款标识 | java.lang.Long | 19 | 0 | 否 | 否 | 收款标识 | — |
| 19 | `MED_INSTI_PAYMENT_METHOD_ID` | 支付方式标识 | java.lang.Long | 19 | 0 | 否 | 否 | 支付方式标识 | — |
| 20 | `POS_CODE` | 业务操作点代码 | java.lang.Long | 19 | 0 | 否 | 否 | 业务操作点 | 业务操作点代码 |
| 21 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | 备注 | — |
| 22 | `SOURCE_HOSPITAL_AREA_ID` | 来源院区标识 | java.lang.Long | 19 | 0 | 否 | 否 | 来源院区标识 | — |
| 23 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 24 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 25 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 是 | — | — |
| 26 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 27 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 28 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="STORED_VALUE_CARD_TRANSACTION", projectName="winex")`，采集日期 2026-12-07。
- classId `85fd3d00-082a-48ec-1065-81557440cede` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
