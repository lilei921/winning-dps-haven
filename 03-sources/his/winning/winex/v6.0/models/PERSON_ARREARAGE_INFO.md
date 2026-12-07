# PERSON_ARREARAGE_INFO · 个人欠费信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 158189a6-6743-423b-8eb5-de75b89d43aa |
| 表名 | `PERSON_ARREARAGE_INFO` |
| 表说明 | 个人欠费信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 13 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_ARREARAGE_INFO_ID` | 个人欠费信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 是个人欠费信息的主键标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人信息标识是个人信息表的唯一标识 | — |
| 2 | `ARREARAGE_HOSPITAL_SOID` | 欠费机构SOID | java.lang.Long | 19 | 0 | 否 | 是 | 欠费机构标识 | — |
| 3 | `ARREARAGE_HOSPITAL_AREA_ID` | 欠费院区标识 | java.lang.Long | 19 | 0 | 否 | 是 | 欠费院区标识 | — |
| 4 | `OUTP_ENC_ARREARAGE_AMOUNT` | 门诊挂号欠费金额 | java.lang.Long | 16 | 6 | 否 | 否 | 门诊挂号欠费金额 | — |
| 5 | `OUTP_FEE_ARREARAGE_AMOUNT` | 门诊收费欠费金额 | java.lang.Long | 16 | 6 | 否 | 否 | 门诊收费欠费金额 | — |
| 6 | `INP_ARREARAGE_AMOUNT` | 住院欠费金额 | java.lang.Long | 16 | 6 | 否 | 否 | 住院欠费金额 | — |
| 7 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 8 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 9 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 10 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 11 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 12 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSON_ARREARAGE_INFO", projectName="winex")`，采集日期 2026-12-07。
- classId `158189a6-6743-423b-8eb5-de75b89d43aa` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
