# PERSON_SEARCH_LOG · 患者检索日志

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 8b53f3c9-eff6-d4cc-e516-9d2f0e65a533 |
| 表名 | `PERSON_SEARCH_LOG` |
| 表说明 | 患者检索日志 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 22 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_SEARCH_LOG_ID` | 患者检索日志标识 | java.lang.Long | 19 | 0 | 是 | 是 | 患者检索日志标识 | — |
| 1 | `PERSON_ID` | 患者标识 | java.lang.Long | 19 | 0 | 否 | 是 | 患者标识 | — |
| 2 | `CLIENT_IP` | 客户端IP | java.lang.String | 50 | 0 | 否 | 否 | 客户端IP | — |
| 3 | `CLIENT_MAC` | 客户端MAC | java.lang.String | 50 | 0 | 否 | 否 | 客户端MAC | — |
| 4 | `SEARCH_KEYWORD` | 检索关键字 | java.lang.String | 256 | 0 | 否 | 否 | 检索关键字 | — |
| 5 | `INDEX_SEARCH_METHOD_ID` | 检索方式标识 | java.lang.Long | 19 | 0 | 否 | 否 | 检索方式标识 | — |
| 6 | `INDEX_SEARCH_METHOD_NAME` | 检索方式名称 | java.lang.String | 50 | 0 | 否 | 是 | 检索方式名称 | — |
| 7 | `APP_SYSTEM_CODE` | 所在应用系统代码 | java.lang.Long | 19 | 0 | 否 | 否 | 所在应用系统标识 | 应用系统代码 |
| 8 | `APP_SYSTEM_NAME` | 所在应用系统名称 | java.lang.String | 100 | 0 | 否 | 否 | 所在应用系统名称 | — |
| 9 | `OPERATOR_NO` | 操作人编号 | java.lang.String | 50 | 0 | 否 | 是 | 操作人编号 | — |
| 10 | `OPERATOR_NAME` | 操作人姓名 | java.lang.String | 100 | 0 | 否 | 是 | 操作人姓名 | — |
| 11 | `MENU_ID` | 操作菜单标识 | java.lang.Long | 19 | 0 | 否 | 否 | 操作菜单标识 | — |
| 12 | `MENU_NAME` | 操作菜单名称 | java.lang.String | 300 | 0 | 否 | 否 | 操作菜单名称 | — |
| 13 | `PAGE_ELEMENT_NAME` | 页面元素 | java.lang.String | 50 | 0 | 否 | 否 | 页面元素 | — |
| 14 | `REQUEST_BODY` | 请求入参 | java.lang.String | 2000 | 0 | 否 | 否 | — | — |
| 15 | `UPLOAD_FLAG` | 上传标志 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 16 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 17 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 18 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 19 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 20 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 21 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="PERSON_SEARCH_LOG", projectName="winex")`，采集日期 2026-12-07。
- classId `8b53f3c9-eff6-d4cc-e516-9d2f0e65a533` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
