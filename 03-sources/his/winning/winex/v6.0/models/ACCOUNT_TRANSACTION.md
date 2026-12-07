# ACCOUNT_TRANSACTION · 账户交易

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | 1432FFAE-6E38-44FE-B4B3-6CC9F8C7AE94 |
| 表名 | `ACCOUNT_TRANSACTION` |
| 表说明 | 账户交易 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 39 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `IDCARD_IMG_URL` | 身份证正面图片路径地址 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 1 | `ACCOUNT_TRANSACTION_ID` | 账户交易标识 | java.lang.Long | 19 | 0 | 是 | 是 | 账户交易ACCOUNT_TRANSACTION实体的主键 | — |
| 2 | `PORTRAIT_IMG_URL` | 人像图片路径地址 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 3 | `SETTLEMENT_ID` | 结算单标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `ACCOUNT_ID` | 账户标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 5 | `OLD_ACCOUNT_ID` | 旧账户标识 | java.lang.Long | 19 | 0 | 否 | 否 | 旧账户标识 | — |
| 6 | `ACCOUNT_TXN_SEQ_NO` | 交易流水号 | java.lang.String | 64 | 0 | 否 | 是 | — | — |
| 7 | `PERSONAL_IDENTITY_ID` | 身份标识信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 8 | `TXN_TYPE_CODE` | 交易类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | — | 账户交易类型代码 |
| 9 | `ACCOUNT_TRANSACTION_STATUS` | 账户交易状态 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 10 | `ORIGINAL_TXN_AMOUNT` | 原始交易金额 | java.lang.Long | 16 | 6 | 否 | 否 | 原始交易金额 | — |
| 11 | `TXN_AMOUNT` | 交易金额 | java.lang.Double | 16 | 6 | 否 | 是 | — | — |
| 12 | `TXN_AT` | 交易日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 是 | — | — |
| 13 | `TXN_BY` | 交易操作员标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 14 | `BALANCE_BEFORE_TXN` | 交易前账户金额 | java.lang.Double | 16 | 6 | 否 | 是 | — | — |
| 15 | `POS_CODE` | 业务操作点代码 | java.lang.Long | 19 | 0 | 否 | 否 | 业务操作点代码 | — |
| 16 | `BALANCE_AFTER_TXN` | 交易后账户余额 | java.lang.Double | 16 | 6 | 否 | 是 | — | — |
| 17 | `RELATED_TXN_SEQ_NO` | 关联交易流水号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 18 | `RELATED_ACCOUNT_TRANSACTION_ID` | 关联账户交易标识 | java.lang.Long | 19 | 0 | 否 | 否 | 关联账户交易标识 | — |
| 19 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 20 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 21 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 22 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 23 | `POS_NO` | 交易终端编码 | java.lang.String | 128 | 0 | 否 | 否 | 交易终端编码 | — |
| 24 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 25 | `TXN_TYPE_CPT_ID` | 交易类型概念标识 | java.lang.Long | 19 | 0 | 否 | 是 | description18 | — |
| 26 | `ACCT_TRANSACTION_STATUS_CPT_ID` | 账户交易状态概念标识 | java.lang.Long | 19 | 0 | 否 | 是 | description19 | — |
| 27 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 28 | `SOURCE_HOSPITAL_AREA_ID` | 业务来源院区标识 | java.lang.Long | 19 | 0 | 否 | 否 | 业务来源院区标识 | — |
| 29 | `CLEARED_FLAG` | 结转完成标志 | java.lang.Long | 19 | 0 | 否 | 否 | 结转完成标志 | — |
| 30 | `CANCELLED_FLAG` | 取消标志 | java.lang.Long | 19 | 0 | 否 | 否 | 取消标志 | — |
| 31 | `INVOICE_DISPLAY_NO` | 票据显示号 | java.lang.String | 128 | 0 | 否 | 否 | 票据显示号 | — |
| 32 | `CARRY_OVER_SCENE_CODE` | 结转场景代码 | java.lang.Long | 19 | 0 | 否 | 否 | 结转场景代码 | — |
| 33 | `BUSINESS_SCENE_CODE` | 业务场景代码 | java.lang.Long | 19 | 0 | 否 | 否 | 业务场景代码 | — |
| 34 | `UNFREEZE_REASON_ID` | 取消冻结原因标识 | java.lang.Long | 19 | 0 | 否 | 否 | 取消冻结原因标识 | — |
| 35 | `LOCK_FLAG` | 锁定有效标志 | java.lang.Long | 19 | 0 | 否 | 否 | 锁定有效标志 | — |
| 36 | `LOCK_BIZ_ID` | 锁定业务标识 | java.lang.Long | 19 | 0 | 否 | 否 | 锁定业务标识 | — |
| 37 | `LOCK_BIZ_TYPE_CODE` | 锁定业务类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 锁定业务类型代码 | 账户交易业务锁定代码 |
| 38 | `PATIENT_CARD_ID` | 关联就诊卡标识 | java.lang.Long | 19 | 0 | 否 | 否 | 关联就诊卡标识 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="ACCOUNT_TRANSACTION", projectName="winex")`，采集日期 2026-12-07。
- classId `1432FFAE-6E38-44FE-B4B3-6CC9F8C7AE94` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
