# IVF_PARTNER · 亲密关系

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | b206174f-438b-25db-7569-7b4fa0b60ace |
| 表名 | `IVF_PARTNER` |
| 表说明 | 亲密关系 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 17 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `IVF_PARTNER_ID` | 亲密关系标识 | java.lang.Long | 19 | 0 | 是 | 是 | 亲密关系标识是亲密关系的主键标识 | — |
| 1 | `DEPT_PATIENT_ID` | 专科档案标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `PERSON_ID` | 人员标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 3 | `PARTNER_PERSON_ID` | 亲密对象标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 4 | `RELATIONSHIP_TYPE_CODE` | 关系类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | 关系类型代码 | 家庭关系（国标）代码 |
| 5 | `RELATIONSHIP_STATUS` | 关系状态 | java.lang.Long | 19 | 0 | 否 | 是 | 关系状态 | 戒烟情况代码 |
| 6 | `EFFECTIVE_AT` | 生效日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 7 | `ENDED_AT` | 结束日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 8 | `MARRIAGE_CERT_NO` | 结婚证书号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 9 | `MARRIAGE_CERT_VALID_FROM` | 结婚证书有效期开始日期 | java.util.Date | — | 0 | 否 | 否 | — | — |
| 10 | `MARRIAGE_CERT_VALID_TO` | 结婚证书有效期结束日期 | java.util.Date | — | 0 | 否 | 否 | — | — |
| 11 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 12 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 13 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 14 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 15 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 16 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="IVF_PARTNER", projectName="winex")`，采集日期 2026-12-07。
- classId `b206174f-438b-25db-7569-7b4fa0b60ace` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
