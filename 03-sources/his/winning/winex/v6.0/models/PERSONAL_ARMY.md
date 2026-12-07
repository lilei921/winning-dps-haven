# PERSONAL_ARMY · 患者军人信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 1a89a863-a14d-33ce-4480-d2f517b3aa10 |
| 表名 | `PERSONAL_ARMY` |
| 表说明 | 患者军人信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 32 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_ARMY_ID` | 患者军人信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 患者军人信息的主键标识 | — |
| 1 | `PERSON_ID` | 患者标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 2 | `PERSONAL_CATEGORY_CODE` | 人员类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 人员类别代码 | 军队人员类型代码 |
| 3 | `SUBORDINATE_UNIT_CODE` | 隶属单位代码 | java.lang.Long | 19 | 0 | 否 | 否 | 人员类别代码 | 军人隶属大单位代码 |
| 4 | `DUTY_CODE` | 勤务代码 | java.lang.Long | 19 | 0 | 否 | 否 | 勤务代码 | 军人勤务类型代码 |
| 5 | `HEALTH_SYSTEM_CODE` | 医疗体系代码 | java.lang.Long | 19 | 0 | 否 | 否 | 医疗体系代码 | 军人所属医疗体系类型代码 |
| 6 | `SUPPORT_CATEGORY_CODE` | 保障类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 保障类别 | 军人保障类别代码 |
| 7 | `ARMY_ID_CODE` | 军人身份代码 | java.lang.Long | 19 | 0 | 否 | 否 | 军人身份代码 | 军人身份代码 |
| 8 | `ACTIVE_DUTY_CODE` | 军人在职状态代码 | java.lang.Long | 19 | 0 | 否 | 否 | 军人在职状态代码 | 军人在职状态代码 |
| 9 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 10 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 11 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 12 | `RECUP_CERT_TYPE_CODE` | 疗养证种类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 疗养证种类代码 | 疗养证种类代码 |
| 13 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 14 | `RECUP_CERT_NO` | 疗养证号 | java.lang.String | 50 | 0 | 否 | 否 | 疗养证号 | — |
| 15 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 16 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 17 | `RECUPERATION_CATEGORY_CODE` | 疗养类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 疗养类别代码 | 疗养类别代码 |
| 18 | `RECUPERATION_FORM_CODE` | 疗养形式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 疗养形式代码 | 疗养形式代码 |
| 19 | `SP_DUTY_RECUP_CATEGORY_CODE` | 特勤疗养类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 特勤疗养类别代码 | 特勤疗养类别代码 |
| 20 | `RANK_CODE` | 职级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 职级代码 | 军队职级代码 |
| 21 | `RECUPERATION_METHOD` | 疗养方法 | java.lang.String | 256 | 0 | 否 | 否 | 疗养方法 | 疗养方法代码 |
| 22 | `POSITION_NAME` | 职务 | java.lang.String | 256 | 0 | 否 | 否 | 职务 | — |
| 23 | `TROOP_NAME` | 部队 | java.lang.String | 256 | 0 | 否 | 否 | 部队 | — |
| 24 | `EQUIPMENT_NAME` | 执掌装备 | java.lang.String | 1024 | 0 | 否 | 否 | 执掌装备 | — |
| 25 | `RECUP_CERT_ISSUING_ORG_ID` | 发证机关标识 | java.lang.Long | 19 | 0 | 否 | 否 | 发证机关标识 | 组织类型代码 |
| 26 | `RECUPERATION_AREA_ORG_ID` | 疗养区标识 | java.lang.Long | 19 | 0 | 否 | 否 | 疗养区标识 | 组织类型代码 |
| 27 | `EQUIPMENT_MASTER_START_AT` | 执执掌装备开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 执掌装备开始日期时间 | — |
| 28 | `EQUIPMENT_MASTER_TOTAL_VALUE` | 执掌装备累计时长 | java.lang.Long | 19 | 2 | 否 | 否 | 执掌装备累计时长 | — |
| 29 | `EQUIP_MASTER_TOTAL_UNIT_CODE` | 执掌装备累计时间单位代码 | java.lang.Long | 19 | 0 | 否 | 否 | 执掌装备累计时间单位代码 | 时间单位代码 |
| 30 | `RECUP_CERT_START_AT` | 疗养证开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 疗养证开始日期时间 | — |
| 31 | `RECUP_CERT_END_AT` | 疗养证结束日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 疗养证结束日期时间 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_ARMY", projectName="winex")`，采集日期 2026-12-07。
- classId `1a89a863-a14d-33ce-4480-d2f517b3aa10` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
