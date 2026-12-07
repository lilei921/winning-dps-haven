# GRJZS · 个人家族史

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 未获取（`queryTableInfo` / `queryEntityAndPropertyId` 未命中，可能为草稿或已废弃实体，待核实） |
| 表名 | `GRJZS` |
| 表说明 | 个人家族史 |
| 部门负责人 | 周钢 |
| 中心负责人 | 匡匆尚 |
| 字段数 | 17 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `个人家族史标识` | 个人家族史标识 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 1 | `家族遗传史` | 家族遗传史 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 2 | `家族肿瘤史` | 家族肿瘤史 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 3 | `家族传染病史` | 家族传染病史 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 4 | `智障史` | 智障史 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 5 | `畸形史` | 畸形史 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 6 | `精神病史` | 精神病史 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 7 | `体健兄弟个数` | 体健兄弟个数 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 8 | `患病兄弟个数` | 患病兄弟个数 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 9 | `逝世兄弟个数` | 逝世兄弟个数 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 10 | `体健姐妹个数` | 体健姐妹个数 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 11 | `患病姐妹个数` | 患病姐妹个数 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 12 | `逝世姐妹个数` | 逝世姐妹个数 | java.lang.String | 0 | 0 | 否 | 否 | — | — |
| 13 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 14 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 15 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 16 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 本表在设计器中没有字段被标记为主键（`isPk=false`），实际主键或唯一约束待数据库 catalog 核实。
- 本表存在以中文命名的字段（如 `个人家族史标识`），是模型设计器实际登记值，不是本文翻译；物理列名与跨库兼容性待核实。
- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="GRJZS", projectName="winex")`，采集日期 2026-12-07。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
