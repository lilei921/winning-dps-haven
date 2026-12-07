# ACCOUNT · 账户

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `账户中心`（canvasId `A9E2FA9C-C220-4666-B63B-FCB1F15B2AAA`） |
| 实体 classId | `60A7D599-CF91-4B62-964A-881A940022B3`（`model_query_entity_property_id` 命中） |
| 表名 | `ACCOUNT` |
| 表说明 | 账户 |
| 部门负责人 | 段浩东 |
| 中心负责人 | 匡匆尚 |
| 字段数 | 30 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `ACCOUNT_ID` | 账户标识 | java.lang.Long | 19 | 0 | 是 | 是 | 账户标识是账户表的唯一标识 | — |
| 1 | `ACCOUNT_TYPE_CODE` | 账户类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | — | 账户类型代码 |
| 2 | `ACCOUNT_OWNER_ID` | 账户户主标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 3 | `ACCOUNT_TYPE_CPT_ID` | 账户类型概念标识 | java.lang.Long | 19 | 0 | 否 | 是 | description11 | — |
| 4 | `ACCOUNT_OWNER_TYPE_CODE` | 账户户主类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | — | 账户户主类型代码 |
| 5 | `ACCOUNT_STATUS` | 账户状态 | java.lang.Long | 19 | 0 | 否 | 是 | — | 账户状态代码 |
| 6 | `ACCOUNT_OWNER_TYPE_CPT_ID` | 账户户主类型概念标识 | java.lang.Long | 19 | 0 | 否 | 是 | description12 | — |
| 7 | `SECURITY_CODE_HASH` | 密码 | java.lang.String | 32 | 0 | 否 | 否 | — | — |
| 8 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 9 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 10 | `ACCOUNT_STATUS_CPT_ID` | 账户状态概念标识 | java.lang.Long | 19 | 0 | 否 | 是 | description13 | — |
| 11 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 12 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 13 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 14 | `SOURCE_HOSPITAL_AREA_ID` | 业务来源院区标识 | java.lang.Long | 19 | 0 | 否 | 否 | 业务来源院区标识 | — |
| 15 | `PERSON_ID` | 个人标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人标识 | — |
| 16 | `FULL_NAME` | 名称 | java.lang.String | 128 | 0 | 否 | 否 | 名称 | — |
| 17 | `PINYIN` | 拼音码 | — | 64 | 0 | 否 | 否 | 拼音码 | — |
| 18 | `WUBI` | 五笔码 | java.lang.String | 64 | 0 | 否 | 否 | 五笔码 | — |
| 19 | `GENDER_CODE` | 性别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 性别代码 | 生理性别代码 |
| 20 | `AGE` | 年龄 | java.lang.String | 32 | 0 | 否 | 否 | 年龄 | — |
| 21 | `BIRTH_DATE` | 出生日期 | java.util.Date | — | 0 | 否 | 否 | 出生日期 | — |
| 22 | `NATIONALITY_CODE` | 国籍代码 | java.lang.Long | 19 | 0 | 否 | 否 | 国籍代码 | 世界各国和地区名称代码 |
| 23 | `NATION_CODE` | 民族代码 | java.lang.Long | 19 | 0 | 否 | 否 | 民族代码 | 民族类别代码 |
| 24 | `IDCARD_TYPE_CODE` | 身份证件类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 身份证件类型代码 | 身份证件类别（卫宁标）代码 |
| 25 | `IDCARD_NO` | 身份证件号码 | java.lang.String | 64 | 0 | 否 | 否 | 身份证件号码 | — |
| 26 | `TELEPHONE_NO` | 电话号码 | java.lang.String | 32 | 0 | 否 | 否 | 电话号码 | — |
| 27 | `OMRN` | 门（急）诊病历号 | java.lang.String | 30 | 0 | 否 | 否 | 门急诊病历号 | — |
| 28 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | 备注 | — |
| 29 | `REG_TERMINAL_NO` | 注册终端编号 | java.lang.String | 64 | 0 | 否 | 否 | 注册终端编号 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="ACCOUNT", projectName="winex")`，采集日期 2026-12-07。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=账户中心`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
