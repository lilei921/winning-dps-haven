# PERSONAL_PREGNANT_HISTORY · 个人孕产史

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | BE782C29-BBF5-4749-BF94-079F1B90ED20 |
| 表名 | `PERSONAL_PREGNANT_HISTORY` |
| 表说明 | 个人孕产史 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 27 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_PREGNANT_HIS_ID` | 个人怀孕史标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人怀孕史标识是个人孕产史表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 2 | `GRAVIDITY` | 孕次 | java.lang.Boolean | 0 | 0 | 否 | 否 | — | — |
| 3 | `PARTURITION_DATE` | 分娩日期 | java.time.LocalDate | 0 | 0 | 否 | 否 | — | — |
| 4 | `PARTURITION_TIME` | 分娩时间 | java.sql.Time | 0 | 0 | 否 | 否 | — | — |
| 5 | `DELIVERY_MODE_CODE` | 分娩方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 6 | `PARTURITION_GESTATION_WEEK` | 分娩孕周 | java.lang.Boolean | 0 | 0 | 否 | 否 | — | — |
| 7 | `DELIVERY_OUTCOME_CODE` | 分娩结局代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 8 | `NATURAL_ABORTION_COUNT` | 自然流产次数 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 9 | `INDUCED_ABORTION_COUNT` | 人工流产次数 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 10 | `CESAREAN_SECTION_COUNT` | 剖宫产次 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 11 | `VAGINAL_DELIVERY_COUNT` | 阴道产次 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 12 | `EXIST_MALE_CHILD_COUNT` | 现有子女（男） | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 13 | `EXIST_FEMALE_CHILD_COUNT` | 现有子女（女) | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 14 | `FULL_TERM_DELIVERY_COUNT` | 足月产次 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 15 | `PREMATURE_DELIVERY_COUNT` | 早产次 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 16 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 17 | `CHILD_GENDER_CODE` | 小孩性别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 小孩性别代码 | 生理性别代码 |
| 18 | `STILLBIRTHS_NUM` | 死胎数 | java.lang.Integer | — | 0 | 否 | 否 | 死胎数 | — |
| 19 | `CHILDBIRTH_STILLBIRTHS_NUM` | 死产数 | java.lang.Integer | — | 0 | 否 | 否 | 死产数 | — |
| 20 | `NEWBORN_DEATH_NUM` | 新生儿死亡数 | java.lang.Integer | — | 0 | 否 | 否 | 新生儿死亡数 | — |
| 21 | `OTHER_BAD_PREGNANT_NUM` | 其他不良孕产史数 | java.lang.Integer | — | 0 | 否 | 否 | 其他不良孕产史数 | — |
| 22 | `OTHER_BAD_PREGNANT_DESC` | 其他既往不良妊娠描述 | java.lang.String | 256 | 0 | 否 | 否 | 其他既往不良妊娠描述 | — |
| 23 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 24 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 25 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 26 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_PREGNANT_HISTORY", projectName="winex")`，采集日期 2026-12-07。
- classId `BE782C29-BBF5-4749-BF94-079F1B90ED20` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
