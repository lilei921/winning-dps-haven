# PSYCHOTROPICS_AUDIT · 精麻毒档案审核

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 021001d1-814a-3445-7358-3e874b255a70 |
| 表名 | `PSYCHOTROPICS_AUDIT` |
| 表说明 | 精麻毒档案审核 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 20 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PSYCHOTROPICS_AUDIT_ID` | 精麻毒档案审核标识 | java.lang.Long | 19 | 0 | 是 | 是 | 精麻毒档案审核标识是精麻毒档案审核的主键标识 | — |
| 1 | `PERSON_ID` | 患者标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `PSYCHOTROPICS_ARCHIVE_ID` | 精麻毒档案标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 3 | `APPLY_BY` | 申请人标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `APPLY_DATE` | 申请日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 5 | `APPLY_BY_NAME` | 申请人姓名 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 6 | `APPLY_AUDIT_CODE` | 审核状态代码 | java.lang.Long | 19 | 0 | 否 | 否 | 审核结果状态 | 审核状态代码 |
| 7 | `AUDIT_BY` | 审核人标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 8 | `APPLY_AUDIT_STATUS_DES` | 审核状态名称 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 9 | `AUDIT_DATE` | 审核日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 10 | `AUDIT_REMARK` | 审批备注 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 11 | `EXP_BEGIN_DATE` | 有效期开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 12 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 13 | `AUDIT_BY_NAME` | 审批人姓名 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 14 | `EXP_END_DATE` | 有效期结束日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 16 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 17 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 18 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 19 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PSYCHOTROPICS_AUDIT", projectName="winex")`，采集日期 2026-12-07。
- classId `021001d1-814a-3445-7358-3e874b255a70` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
