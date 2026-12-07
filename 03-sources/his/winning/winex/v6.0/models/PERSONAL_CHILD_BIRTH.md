# PERSONAL_CHILD_BIRTH · 个人儿童出生信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | b9ca3bb8-ee65-8012-63b5-f11930f2f4ce |
| 表名 | `PERSONAL_CHILD_BIRTH` |
| 表说明 | 个人儿童出生信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 20 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_CHILD_BIRTH_ID` | 个人儿童出生信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人儿童出生信息标识是个人儿童出生信息的主键标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人信息标识 | — |
| 2 | `PHY_EXAM_WT` | 出生体重（g） | java.lang.Long | 5 | 0 | 否 | 否 | — | — |
| 3 | `GRAVIDITY` | 孕次 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 4 | `PARITY` | 产次 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 5 | `GESTATION_WEEK` | 孕周（周） | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 6 | `GESTATION_DAY` | 孕周（天） | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 7 | `DLVR_CODE` | 分娩方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 分娩方式代码 | 分娩方式代码 |
| 8 | `FATHER_EDUCATION_CODE` | 父亲学历代码 | java.lang.Long | 19 | 0 | 否 | 否 | 父亲学历代码 | 学历（国标）代码 |
| 9 | `MOTHER_EDUCATION_CODE` | 母亲学历代码 | java.lang.Long | 19 | 0 | 否 | 否 | 母亲学历代码 | 学历（国标）代码 |
| 10 | `FATHER_HGT` | 父亲身高（CM） | java.lang.Long | 5 | 0 | 否 | 否 | — | — |
| 11 | `MOTHER_HGT` | 母亲身高（CM） | — | 5 | 0 | 否 | 否 | — | — |
| 12 | `PHY_EXAM_HGT` | 出生身高（CM） | java.lang.Long | 5 | 0 | 否 | 否 | — | — |
| 13 | `DELIVERY_FETAL_SEQ_CODE` | 分娩胎序代码 | java.lang.Long | 19 | 0 | 否 | 否 | 分娩胎序代码 | 分娩胎序代码 |
| 14 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 是 | — | — |
| 15 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 16 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 17 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 18 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 19 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_CHILD_BIRTH", projectName="winex")`，采集日期 2026-12-07。
- classId `b9ca3bb8-ee65-8012-63b5-f11930f2f4ce` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
