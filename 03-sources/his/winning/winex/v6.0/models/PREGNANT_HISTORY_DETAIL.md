# PREGNANT_HISTORY_DETAIL · 孕产史明细

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | da10a55c-62df-f26a-563e-a54ec047ec05 |
| 表名 | `PREGNANT_HISTORY_DETAIL` |
| 表说明 | 孕产史明细 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 25 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PREGNANT_HISTORY_DETAIL_ID` | 孕产史明细标识 | java.lang.Long | 19 | 0 | 是 | 是 | 孕产史明细标识是孕产史明细的主键标识 | — |
| 1 | `PERSONAL_PREGNANT_HIS_ID` | 个人怀孕史标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人怀孕史标识 | — |
| 2 | `PREGNANCIES_TIMES` | 孕次 | java.lang.Long | — | 0 | 否 | 否 | 孕次 | — |
| 3 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人信息标识 | — |
| 4 | `PARTURITION_DATE` | 分娩日期 | java.util.Date | — | 0 | 否 | 否 | 分娩日期 | — |
| 5 | `DELIVERY_MODE_CODE` | 分娩方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 分娩方式代码 | 分娩方式代码 |
| 6 | `PARTURITION_GESTATION_WEEK` | 分娩孕周 | java.lang.Integer | — | 0 | 否 | 否 | 分娩孕周 | — |
| 7 | `DELIVERY_OUTCOME_CODE` | 分娩结局代码 | java.lang.Long | 19 | 0 | 否 | 否 | 分娩结局代码 | 分娩结局代码 |
| 8 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | 备注 | — |
| 9 | `NEWBORN_DECEASED_AT` | 胎/婴儿死亡日期 | java.util.Date | — | 0 | 否 | 否 | 胎/婴儿死亡日期 | — |
| 10 | `NEWBORN_DEATH_CAUSE_DESC` | 胎/婴儿死亡原因 | java.lang.String | 256 | 0 | 否 | 否 | 胎/婴儿死亡原因 | — |
| 11 | `DELIVERY_PLACE` | 分娩地点 | java.lang.String | 256 | 0 | 否 | 否 | 分娩地点 | — |
| 12 | `NEWBORN_WEIGHT` | 新生儿体重（g） | java.lang.Long | 19 | 0 | 否 | 否 | 新生儿体重（g） | — |
| 13 | `POSTPARTUM_BLEEDING_FLAG` | 有无产后出血标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有无产后出血标志 | — |
| 14 | `SURGERY_BLOOD_FLAG` | 有无输血标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有无输血标志 | — |
| 15 | `INFECTION_FLAG` | 有无感染标志 | java.lang.Long | 19 | 0 | 否 | 否 | 有无感染标志 | — |
| 16 | `INFECTION_DESC` | 感染说明 | java.lang.String | 256 | 0 | 否 | 否 | 感染说明 | — |
| 17 | `OTHER_DESC` | 其他说明 | java.lang.String | 256 | 0 | 否 | 否 | 其他说明 | — |
| 18 | `CHILD_GENDER_CODE` | 小孩性别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 小孩性别代码 | 生理性别代码 |
| 19 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 20 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 21 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 22 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 23 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 24 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PREGNANT_HISTORY_DETAIL", projectName="winex")`，采集日期 2026-12-07。
- classId `da10a55c-62df-f26a-563e-a54ec047ec05` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
