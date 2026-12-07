# PERSON_ACTION_LOG · 个人信息操作

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 4A7CC4D3-CE49-413F-BDE8-1834C627A439 |
| 表名 | `PERSON_ACTION_LOG` |
| 表说明 | 个人信息操作 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 16 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_ACTION_LOG_ID` | 个人信息操作标识 | java.lang.Long | 19 | 0 | 是 | 是 | — | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `OPERATED_AT` | 操作日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | — | — |
| 3 | `OPERATED_BY` | 操作人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `INFORMATION_CHANGE_TYPE_CODE` | 信息变更类型代码 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 5 | `PERSON_INFO_CLASS_CODE` | 个人信息分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | description11 | — |
| 6 | `OPERATED_NAME` | 操作人员名称 | java.lang.String | 64 | 0 | 否 | 否 | 操作人员名称 | — |
| 7 | `MEMO` | 备注 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 8 | `MODIFY_SOURCE_CODE` | 修改渠道代码 | java.lang.Long | 19 | 0 | 否 | 否 | 修改渠道代码 | — |
| 9 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 10 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 11 | `OPERATED_BY_HOSPITAL_SOID` | 操作医院机构 | java.lang.Long | 19 | 0 | 否 | 否 | 操作医院机构 | — |
| 12 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 13 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 14 | `MAC_ADDRESS` | mac地址 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 15 | `IP_ADDRESS` | ip地址 | java.lang.String | 256 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSON_ACTION_LOG", projectName="winex")`，采集日期 2026-12-07。
- classId `4A7CC4D3-CE49-413F-BDE8-1834C627A439` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
