# DEPT_PATIENT · 专科档案

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | dbac4a96-708f-d769-38ce-984a5700bd30 |
| 表名 | `DEPT_PATIENT` |
| 表说明 | 专科档案 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 25 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `DEPT_PATIENT_ID` | 专科档案标识 | java.lang.Long | 19 | 0 | 是 | 是 | 专科档案标识是专科档案的主键标识 | — |
| 1 | `PERSON_ID` | 人员标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `SPECIALTY_CATEGORY_CODE` | 专科分类代码 | java.lang.Long | 19 | 0 | 否 | 是 | 专科分类代码 | 患者专科信息分类代码 |
| 3 | `FILE_NO` | 专科档案编号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 4 | `DEPT_PATIENT_NO` | 专科患者编号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 5 | `CHIEF_ATTENDING_DOCTOR_ID` | 主诊医生标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 6 | `REFERRAL_SOURCE_CODE` | 转介来源代码 | java.lang.Long | 19 | 0 | 否 | 否 | 转介来源代码 | 转介来源代码 |
| 7 | `REFERRAL_DOCTOR_ID` | 转介医生标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 8 | `REFERRAL_DOCTOR_NAME` | 转介医生名称 | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 9 | `HOSP_NO` | 住院号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 10 | `REMARKS` | 科室备注 | java.lang.String | 512 | 0 | 否 | 否 | — | — |
| 11 | `IVF_FILE_NO` | 辅助生育档案编号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 12 | `SINGLE_FILE_FLAG` | 单人档案标志 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 13 | `IVF_PARTNER_ID` | 亲密关系标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 14 | `PARTNER_PERSON_ID` | 亲密对象标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 15 | `RELATIONSHIP_TYPE_CODE` | 关系类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 关系类型代码 | 家庭关系（国标）代码 |
| 16 | `FIRST_VISIT_AT` | 首次看诊日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 17 | `ACTIVE_FLAG` | 档案有效标志 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 18 | `EXTERNAL_NO` | 外部系统编号 | java.lang.String | 64 | 0 | 否 | 否 | — | — |
| 19 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 20 | `CREATED_BY` | 创建人员标识 | java.lang.String | 19 | 0 | 否 | 否 | — | — |
| 21 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 22 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 23 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 24 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 是 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="DEPT_PATIENT", projectName="winex")`，采集日期 2026-12-07。
- classId `dbac4a96-708f-d769-38ce-984a5700bd30` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
