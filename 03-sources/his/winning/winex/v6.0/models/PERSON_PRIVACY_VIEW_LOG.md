# PERSON_PRIVACY_VIEW_LOG · 患者脱敏信息查看日志

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 6d2a1921-7527-347c-548d-ace98bd05795 |
| 表名 | `PERSON_PRIVACY_VIEW_LOG` |
| 表说明 | 患者脱敏信息查看日志 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 19 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_PRIVACY_VIEW_LOG_ID` | 患者脱敏信息查看日志标识 | java.lang.Long | 19 | 0 | 是 | 是 | PERSON_PRIVACY_VIEW_LOG_ID是患者脱敏信息查看日志的主键标识 | — |
| 1 | `PERSON_ID` | 人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 人员标识 | — |
| 2 | `APP_SYSTEM_CODE` | 应用系统代码 | java.lang.Long | 19 | 0 | 否 | 否 | 应用系统代码 | 应用系统代码 |
| 3 | `APP_SYSTEM_NAME` | 应用系统名称 | java.lang.String | 256 | 0 | 否 | 否 | 应用系统名称 | — |
| 4 | `APP_MENU_ID` | 菜单标识 | java.lang.Long | 19 | 0 | 否 | 否 | 菜单标识 | — |
| 5 | `APP_MENU_NAME` | 菜单名称 | java.lang.String | 256 | 0 | 否 | 否 | 菜单名称 | — |
| 6 | `DATA_ITEM_CODES` | 数据项代码集合 | java.lang.String | 1024 | 0 | 否 | 否 | 患者隐私数据项 | 患者隐私数据项代码 |
| 7 | `DATA_ITEM_NAMES` | 数据项名称集合 | java.lang.String | 2000 | 0 | 否 | 否 | 数据项名称集合 | — |
| 8 | `EMPLOYEE_ID` | 员工标识 | java.lang.Long | 19 | 0 | 否 | 是 | 员工标识 | — |
| 9 | `EMPLOYEE_NO` | 员工编码 | java.lang.String | 128 | 0 | 否 | 否 | 员工编号 | — |
| 10 | `EMPLOYEE_NAME` | 员工名称 | java.lang.String | 256 | 0 | 否 | 否 | 员工名称 | — |
| 11 | `OPERATED_AT` | 查询日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 查询时间 | — |
| 12 | `HOSPITAL_AREA_ID` | 院区标识 | java.lang.Long | 19 | 0 | 否 | 否 | 操作院区标识 | — |
| 13 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 14 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 16 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 17 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 18 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSON_PRIVACY_VIEW_LOG", projectName="winex")`，采集日期 2026-12-07。
- classId `6d2a1921-7527-347c-548d-ace98bd05795` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
