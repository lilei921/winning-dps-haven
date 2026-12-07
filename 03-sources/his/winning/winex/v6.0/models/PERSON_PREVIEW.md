# PERSON_PREVIEW · 预建档个人信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 0eeed621-c903-be2d-1d64-7a07d27ba1b8 |
| 表名 | `PERSON_PREVIEW` |
| 表说明 | 预建档个人信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 24 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_PREVIEW_ID` | 预建档个人信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 预建档个人信息标识是预建档个人信息的主键标识 | — |
| 1 | `FULL_NAME` | 姓名 | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 2 | `GENDER_CODE` | 性别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 性别代码 | 生理性别代码 |
| 3 | `IDCARD_TYPE_CODE` | 证件类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 证件类型代码 | 身份证件类别（卫宁标）代码 |
| 4 | `IDCARD_NO` | 证件号码 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 5 | `PHONE` | 联系电话 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 6 | `IMPORT_TYPE_CODE` | 导入类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 导入类型代码 | 特殊人员导入类型代码 |
| 7 | `PERSONNEL_CATEGORY_CODE` | 人员类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 人员类别代码 | 人员类别代码 |
| 8 | `PERSONAL_TAG_ID` | 标签标识 | java.lang.Long | 19 | 0 | 否 | 否 | 人群分类 | — |
| 9 | `EFFECTIVE_DEADLINE_AT` | 有效截止日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 10 | `CREATION_STATE_FLAG` | 建档状态标志 | java.lang.Long | 19 | 0 | 否 | 否 | 建档状态 | — |
| 11 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 12 | `INSURANCE_NO` | 保险号 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 13 | `CARD_NO` | 卡号 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 14 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 是 | — | — |
| 16 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 17 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 18 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 19 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 20 | `DEATH_DATE` | 死亡日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 21 | `REMARK` | 备注 | java.lang.String | 500 | 0 | 否 | 否 | — | — |
| 22 | `PERSON_PREVIEW_TYPE_CODE` | 预建档来源代码 | java.lang.Long | 19 | 0 | 否 | 否 | 预建档来源代码 | 预建档来源代码 |
| 23 | `BATCH_NO` | 导入批次号 | java.lang.String | 128 | 0 | 否 | 否 | 导入批次号 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSON_PREVIEW", projectName="winex")`，采集日期 2026-12-07。
- classId `0eeed621-c903-be2d-1d64-7a07d27ba1b8` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
