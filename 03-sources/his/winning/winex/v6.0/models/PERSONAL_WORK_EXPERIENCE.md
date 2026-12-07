# PERSONAL_WORK_EXPERIENCE · 个人工作经历信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | E23EEB60-CE1A-4DD8-8131-CB35D5B4A4EF |
| 表名 | `PERSONAL_WORK_EXPERIENCE` |
| 表说明 | 个人工作经历信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 18 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_WORK_EXP_ID` | 个人工作经历信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人工作经历信息中的个人工作经历信息标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人工作经历信息中的个人信息标识 | — |
| 2 | `PERSONAL_ADDRESS_ID` | 地址信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人工作经历信息中的地址信息标识 | — |
| 3 | `PERSONAL_WORK_START_DATE` | 入职日期 | java.time.LocalDate | 0 | 0 | 否 | 否 | 入职当时的公元纪年的完整日期时间 | — |
| 4 | `PERSONAL_WORK_END_DATE` | 离职日期 | java.time.LocalDate | 0 | 0 | 否 | 否 | 离职当时的公元纪年的完整日期时间 | — |
| 5 | `CONTRACT_COMPANY_ID` | 合同单位标识 | java.lang.Long | 19 | 0 | 否 | 否 | 合同单位标识 | — |
| 6 | `MED_INSUR_COMPANY_ID` | 医保单位标识 | java.lang.Long | 19 | 0 | 否 | 否 | 医保单位标识 | — |
| 7 | `NCMS_COMPANY_ID` | 新农合单位标识 | java.lang.Long | 19 | 0 | 否 | 否 | 新农合单位标识 | — |
| 8 | `COMPANY_NAME` | 工作单位名称 | java.lang.String | 128 | 0 | 否 | 否 | 卫生服务对象工作单位的组织机构名称 | — |
| 9 | `COMPANY_ID` | 工作单位标识 | java.lang.Long | 19 | 0 | 否 | 否 | 工作单位标识 | — |
| 10 | `COMPANY_TELEPHONE` | 工作单位电话号码 | java.lang.String | 24 | 0 | 否 | 否 | 患者当前所在的工作单位的电话号码，包括国际、国内区号和分机号 | — |
| 11 | `OCCUPATION_CODE` | 职业分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 职业分类代码 | — |
| 12 | `COMPANY_NATURE_CODE` | 单位性质 | java.lang.Long | 19 | 0 | 否 | 否 | 单位性质代码 | — |
| 13 | `COMPANY_TAX_NO` | 工作单位税号 | java.lang.String | 30 | 0 | 否 | 否 | 工作单位税号 | — |
| 14 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 16 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 17 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_WORK_EXPERIENCE", projectName="winex")`，采集日期 2026-12-07。
- classId `E23EEB60-CE1A-4DD8-8131-CB35D5B4A4EF` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
