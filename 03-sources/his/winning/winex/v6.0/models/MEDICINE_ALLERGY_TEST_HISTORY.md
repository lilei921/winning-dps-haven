# MEDICINE_ALLERGY_TEST_HISTORY · 药品皮试历史

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 9A78A38F-700A-4766-80EF-57F728AF9CE3 |
| 表名 | `MEDICINE_ALLERGY_TEST_HISTORY` |
| 表说明 | 药品皮试历史 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 45 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `MEDICINE_ALLERGY_TEST_HIS_ID` | 药品皮试历史标识 | java.lang.Long | 19 | 0 | 是 | 是 | 药品皮试历史标识是药品皮试历史表的唯一标识 | — |
| 1 | `PERSONAL_ALLERGY_HISTORY_ID` | 个人过敏史标识 | java.lang.Long | 19 | 0 | 否 | 否 | 药品皮试历史中的个人过敏史标识 | — |
| 2 | `MEDICINE_ALLERGY_TEST_HIS_NO` | 药品皮试历史编码 | java.lang.String | 64 | 0 | 否 | 否 | 药品皮试历史编码的标识 | — |
| 3 | `ENCOUNTER_ID` | 就诊标识 | java.lang.Long | 19 | 0 | 否 | 否 | 药品皮试历史中的就诊标识 | — |
| 4 | `ENCOUNTER_TYPE_CODE` | 就诊类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 就诊业务类型在特定编码体系中的代码 | — |
| 5 | `MEDICINE_ID` | 药品商品标识 | java.lang.Long | 19 | 0 | 否 | 否 | 药品商品的标识 | — |
| 6 | `COMMODITY_NAME_CHINESE` | 商品名（中文） | java.lang.String | 128 | 0 | 否 | 否 | 系统中标识一种商品的唯一中文名称 | — |
| 7 | `COMMODITY_NAME_ENGLISH` | 商品名（英文） | java.lang.String | 64 | 0 | 否 | 否 | 系统中标识一种商品的唯一英文名称 | — |
| 8 | `CADN_CODE` | 药品通用代码 | java.lang.Long | 19 | 0 | 否 | 否 | 药品通用服务在特定编码体系中的代码 | 药品服务代码 |
| 9 | `CADN_CHINESE` | 药品通用名称（中文） | java.lang.String | 128 | 0 | 否 | 否 | 系统中标识一种药品的唯一中文名称 | — |
| 10 | `CADN_ENGLISH` | 药品通用名称（英文） | java.lang.String | 128 | 0 | 否 | 否 | 系统中标识一种药品的唯一英文名称 | — |
| 11 | `ALLERGY_TEST_AT` | 皮试时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 皮试当时的公元纪年的完整日期时间 | — |
| 12 | `ALLERGY_RESULT_AT` | 皮试观察时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 皮试观察当时的公元纪年的完整日期时间 | — |
| 13 | `ALLERGY_SYMPTOM` | 过敏症状 | java.lang.String | 128 | 0 | 否 | 否 | 是人对正常物质（过敏源）的一种不正常的反应后，身体或心理发生的一种异常现象 | — |
| 14 | `ALLERGY_TEST_RESULT_CODE` | 皮试结果 | java.lang.Long | 19 | 0 | 否 | 否 | 标识药物皮试结果在特定编码体系中的代码 | — |
| 15 | `ALLERGY_TEST_RESULT_CONFIRM` | 皮试结果确认 | java.lang.Long | 19 | 0 | 否 | 否 | 皮试结果确认 | — |
| 16 | `ALLERGY_TEST_DEPT_ID` | 皮试科室 | java.lang.Long | 19 | 0 | 否 | 否 | 药品皮试历史中的皮试科室 | — |
| 17 | `ALLERGY_TEST_EXECUTION_ID` | 皮试执行人 | java.lang.Long | 19 | 0 | 否 | 否 | 药品皮试历史中的皮试执行人 | — |
| 18 | `SECOND_ALLERGY_TEST_EXE_ID` | 皮试执行人二 | java.lang.Long | 19 | 0 | 否 | 否 | 皮试执行人二 | — |
| 19 | `ALLERGY_TEST_EXECUTION_NAME` | 皮试执行人名称 | java.lang.String | 64 | 0 | 否 | 否 | 皮试执行人名称 | — |
| 20 | `ALLERGY_TEST_EXPIRED_AT` | 皮试有效期 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 药品皮试有效期当时的公元纪年的完整日期时间 | — |
| 21 | `ALLERGY_TEST_START_AT` | 皮试开始时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 患者实际皮试开始时当日的公元纪年日期和时间的完整描述 | — |
| 22 | `OPERATED_BY` | 操作人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 标识为药品皮试历史操作人员的代码 | — |
| 23 | `OPERATED_AT` | 操作日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 药品皮试操作当时的公元纪年的完整日期时间 | — |
| 24 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 25 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 26 | `ALLERGY_TEST_END_AT` | 皮试结束时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 患者实际皮试结束时当日的公元纪年日期和时间的完整描述 | — |
| 27 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 28 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 29 | `ALLERGY_TEST_STATUS` | 皮试状态 | java.lang.Long | 19 | 0 | 否 | 否 | 标识药物皮试状态在特定编码体系中的代码 | — |
| 30 | `FIRST_CHECKED_BY` | 皮试审核操作员一 | java.lang.Long | 19 | 0 | 否 | 否 | description27 | — |
| 31 | `SECOND_CHECKED_BY` | 皮试审核操作员二 | java.lang.Long | 19 | 0 | 否 | 否 | description28 | — |
| 32 | `FIRST_CHECKED_NAME` | 皮试审核操作员一名称 | java.lang.String | 64 | 0 | 否 | 否 | 皮试审核操作员一名称 | — |
| 33 | `ENTRY_PHASE_TYPE_CODE` | 录入阶段类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 录入阶段类型代码 | — |
| 34 | `MEDICINE_MFR_BATCH_NO` | 药品生产批号 | java.lang.String | 64 | 0 | 否 | 否 | 药品采购入库账单明细中用以标识一定时间内生产的一批药物的批号 | — |
| 35 | `INDURATE_AVG_DIAM` | 硬结平均直径（mm） | java.lang.Long | 6 | 0 | 否 | 否 | 药品皮试反应平均直径的长度，计量单位为mm | — |
| 36 | `SECOND_CHECKED_NAME` | 皮试审核操作员二名称 | — | 64 | 0 | 否 | 否 | 皮试审核操作员二名称 | — |
| 37 | `CLI_ORDER_NO` | 医嘱外部编码 | java.lang.String | 64 | 0 | 否 | 否 | 医嘱外部编码 | — |
| 38 | `CLI_ORDER_ID` | 医嘱标识 | java.lang.Long | 19 | 0 | 否 | 否 | 药品皮试历史中的医嘱标识 | — |
| 39 | `ALLERGY_TEST_TYPE_CODE` | 皮试业务分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识皮试业务分类在特定编码体系中的代码 | 皮试业务分类代码 |
| 40 | `CLI_ORDER_ITEM_ID` | 医嘱项标识 | java.lang.Long | 19 | 0 | 否 | 否 | 医嘱项的标识 | — |
| 41 | `ALLERGY_TEST_CHECKED_AT` | 皮试审核日期 | java.time.LocalDateTime | — | 0 | 否 | 否 | 患者皮试审核结果当日的公元纪年日期和时间的完整描述 | — |
| 42 | `SKIN_TEST_SYMPTOMS` | 皮试症状 | java.lang.String | 512 | 0 | 否 | 否 | 药品皮试症状的标识 | — |
| 43 | `SOURCE_HOSPITAL_SOID` | 业务来源医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | 业务来源医院SOID | — |
| 44 | `PRESCRIBING_DOCTOR_BY` | 处方医生标识 | java.lang.Long | 19 | 0 | 否 | 否 | 处方医生标识 | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="MEDICINE_ALLERGY_TEST_HISTORY", projectName="winex")`，采集日期 2026-12-07。
- classId `9A78A38F-700A-4766-80EF-57F728AF9CE3` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
