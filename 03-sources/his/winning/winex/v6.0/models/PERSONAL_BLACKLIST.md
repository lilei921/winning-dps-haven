# PERSONAL_BLACKLIST · 黑名单

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 15AC48AE-AC24-47F7-BD2A-0D1074AC38C3 |
| 表名 | `PERSONAL_BLACKLIST` |
| 表说明 | 黑名单 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 22 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_BLACKLIST_ID` | 黑名单标识 | java.lang.Long | 19 | 0 | 是 | 是 | 黑名单标识是黑名单表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 2 | `IDCARD_TYPE_CODE` | 身份证件类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 身份证件类型代码 | — |
| 3 | `IDCARD_NO` | 身份证件号码 | java.lang.String | 64 | 0 | 否 | 否 | 身份证件号码 | — |
| 4 | `BLACKLIST_TYPE_CODE` | 黑名单类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 5 | `BLACKLIST_REASON` | 黑名单原因 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 6 | `OPERATION_RESTRICTION_CODE` | 操作限制方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 7 | `PROMPT_CONTENT` | 提醒内容 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 8 | `ADDED_BY` | 添加人 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 9 | `ADDED_AT` | 添加日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | — | — |
| 10 | `AUTO_ADDED_BACKLIST_FLAG` | 黑名单自动添加标志 | java.lang.Long | 19 | 0 | 否 | 否 | 黑名单自动添加标志 | — |
| 11 | `REMOVED_BY` | 移除人 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 12 | `REMOVED_AT` | 移除日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | — | — |
| 13 | `AUTO_REMOVED_BACKLIST_FLAG` | 黑名单自动移除标志 | java.lang.Long | 19 | 0 | 否 | 否 | description16 | — |
| 14 | `BEGIN_AT` | 开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 15 | `END_AT` | 结束日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 16 | `SPECIAL_PER_TAG_ID` | 特殊患者标签标识 | java.lang.Long | 19 | 0 | 否 | 否 | 特殊患者标签标识 | — |
| 17 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 18 | `LIMIT_DAY` | 限制天数 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 19 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 20 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 21 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSONAL_BLACKLIST", projectName="winex")`，采集日期 2026-12-07。
- classId `15AC48AE-AC24-47F7-BD2A-0D1074AC38C3` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
