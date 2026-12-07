# BIZ_ROLE_INSURANCE · 业务角色保险信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | B66A83D9-F576-4FF4-AD8D-74844DC0C221 |
| 表名 | `BIZ_ROLE_INSURANCE` |
| 表说明 | 业务角色保险信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 18 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `BIZ_ROLE_INSURANCE_ID` | 业务角色保险信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | — | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人信息标识 | — |
| 2 | `BIZ_ROLE_ID` | 业务角色标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 3 | `MED_INSTI_INSUR_ID` | 医疗机构的医疗保险标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `MEDICAL_INSURANCE_CODE` | 医疗保险代码 | java.lang.Long | 19 | 0 | 否 | 否 | 医疗保险代码 | — |
| 5 | `MED_INSUR_USE_MODE_CODE` | 医疗保险的使用场景代码 | java.lang.Long | 19 | 0 | 否 | 否 | description9 | — |
| 6 | `COVERAGE_TYPE_CODE` | 医疗费用保险结算方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 医疗费用保险结算方式代码 | 医保结算方式代码 |
| 7 | `INSUR_PLACE_PROV_CODE` | 参保地-省代码 | java.lang.Long | 19 | 0 | 否 | 否 | 参保地-省代码 | — |
| 8 | `INSUR_PLACE_CITY_CODE` | 参保地-市代码 | java.lang.Long | 19 | 0 | 否 | 否 | 参保地-市代码 | — |
| 9 | `INSUR_PLACE_COUNTY_CODE` | 参保地-县代码 | java.lang.Long | 19 | 0 | 否 | 否 | 参保地-县代码 | — |
| 10 | `DEFAULT_FLAG` | 是否默认 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 11 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 12 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 13 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 14 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 15 | `OPERATED_BY` | 操作员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 操作员标识 | — |
| 16 | `FEE_START_AT` | 费别开始有效日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 费别有效期起 | — |
| 17 | `FEE_END_AT` | 费别结束有效日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 费别有效期止 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="BIZ_ROLE_INSURANCE", projectName="winex")`，采集日期 2026-12-07。
- classId `B66A83D9-F576-4FF4-AD8D-74844DC0C221` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
