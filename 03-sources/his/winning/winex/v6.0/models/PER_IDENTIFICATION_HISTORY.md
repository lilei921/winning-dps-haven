# PER_IDENTIFICATION_HISTORY · 个人证件信息历史表

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 4906c9e7-b857-46cd-9247-11e8e22de37b |
| 表名 | `PER_IDENTIFICATION_HISTORY` |
| 表说明 | 个人证件信息历史表 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 18 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PER_IDENTIFICATION_HIS_ID` | 个人证件历史信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人证件信息标识是个人证件信息表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人证件信息中的个人信息标识 | — |
| 2 | `IDCARD_TYPE_CODE` | 身份证件类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体身份证件所属类别在特定编码体系中的代码 | 身份证件类别（卫宁标）代码 |
| 3 | `PERSONAL_IDENTIFICATION_ID` | 个人证件信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人证件信息标识 | — |
| 4 | `IDCARD_NO` | 身份证件号码 | java.lang.String | 64 | 0 | 否 | 否 | 个体的身份证件上的唯一法定标识符 | — |
| 5 | `IDENTIFICATION_SOURCE_CODE` | 证件信息来源代码 | java.lang.Long | 19 | 0 | 否 | 否 | 证件信息来源在特定编码体系中的代码 | 证件信息来源代码 |
| 6 | `IDENTIFICATION_EXPIRED_AT` | 证件有效期截止日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 证件有效期截止当时的公元纪年日期时间的完整描述 | — |
| 7 | `MED_INSTI_INSUR_ID` | 证件费别标识 | java.lang.Long | 19 | 0 | 否 | 否 | 只有证件类型是医保就医凭证的时候才会关联医疗机构的医疗保险标识 | — |
| 8 | `IDENTIFICATION_EFFECTIVE_AT` | 证件有效期开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 证件有效期开始日期时间 | — |
| 9 | `ISSUE_AT` | 签发日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 签发时间 | — |
| 10 | `ISSUE_PLACE` | 签发地 | java.lang.String | 256 | 0 | 否 | 否 | 签发地 | — |
| 11 | `DEFAULT_FLAG` | 默认标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否默认的标志 | — |
| 12 | `FRONT_IMG_URL` | 证件照正面路径地址 | java.lang.String | 256 | 0 | 否 | 否 | 证件照正面 | — |
| 13 | `BACK_IMG_URL` | 证件照反面路径地址 | java.lang.String | 256 | 0 | 否 | 否 | 证件照反面 | — |
| 14 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 16 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 17 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PER_IDENTIFICATION_HISTORY", projectName="winex")`，采集日期 2026-12-07。
- classId `4906c9e7-b857-46cd-9247-11e8e22de37b` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
