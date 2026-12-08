# 20 · 源系统与数据仓库模型资产

2026-12-01，用户提出 WiNEX 患者信息 DF 作业已包含源端和目标端表及字段模型，讨论如何保存到 03-sources 和 04-models。用户确认保存讨论与设计。

## 结论

采用表级模型 Markdown，按实际系统归属而非作业角色分类。03-sources 维护业务源系统知识；04-models 维护 HDW/ODR 标准模型；05-etl 保留原生 Excel 和模型化 JSON，Job README 按需引用相关模型；08-knowledge/df 维护产品内部元数据知识。One Table, One File、Domain Ownership、Native Preservation、Evidence First、Incremental Knowledge。先从已有作业提取结构候选，再核实实际数据库与正式标准模型，逐步积累语义。不引入额外 Registry 或 DSL。现行规范见 [05](../design/05-source-system-knowledge.md#表级模型资产)。

## 案例证据

作业：[WiNEX-患者信息.json](../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)；原始 Excel 同目录。分析依据为作业 JSON（未逐 sheet 对照 Excel，未直连数据库）。5 个 Task、28 条表配置、841 条字段配置、234 条映射、8 条 Join、28 条步骤连线。去重后 16 张表、553 个已观察字段。

| 所属系统 | 表名 | 字段数 |
| --- | --- | ---: |
| WiNEX / WINDBA | PERSON | 95 |
| WiNEX / WINDBA | PERSON_AGGREGATE | 77 |
| WiNEX / WINDBA | PERSONAL_ADDRESS | 17 |
| WiNEX / WINDBA | PERSONAL_TELECOM | 11 |
| WiNEX / WINDBA | PERSONAL_IDENTIFICATION | 10 |
| WiNEX / WINDBA | PERSONAL_IDENTITY | 9 |
| WiNEX / WINDBA | BIZ_ROLE_CONTACT | 16 |
| WiNEX / WINDBA | ROLE | 12 |
| WiNEX / WINDBA | VALUE_SET | 16 |
| HDW / public | person | 106 |
| HDW / public | person_address | 40 |
| HDW / public | person_contact | 45 |
| HDW / public | person_identification | 23 |
| HDW / public | person_identity | 20 |
| HDW / public | value_mapping | 12 |
| HDW / public | basedata_organization | 44 |

WiNEX 9 表 263 字段；HDW 5 个目标表 234 字段、2 个辅助输入表 56 字段。辅助输入表虽然 table_group=SOURCE，但实际数据源是 HDW Greenplum，归 04-models。

重复的 VALUE_SET.VALUE_NO 在 person_contact 中 column_precision=32，在 person、person_address、person_identification、person_identity 中为 128；真实长度待 Oracle 元数据核实，不以多数值覆盖。value_mapping、basedata_organization 在本次按字段名比较的模型属性上一致。

## 候选路径

- `03-sources/his/winning/winex/v1.0/models/<TABLE>.md`：9 个 WiNEX 表。his 分类为候选；v1.0 来自 DF 登记的 source_sys_version，实际产品版本待确认。
- `04-models/hdw/<table>.md`：7 个 HDW 表，初期扁平组织。
- `05-etl/hdw/winex/WiNEX-患者信息/README.md`：后续模型落地时增加必要引用，现有 JSON 和 Excel 保持不变。

表字段以 Markdown 表格表达，保存来源、适用范围、快照状态和冲突；未知语义及约束不猜测。提取可采用确定性脚本，不用 LLM 手写字段。不在本次保存设计时批量生成模型或实现脚本。

原始聊天：[20](transcripts/20-2026-12-01-source-and-warehouse-model-assets.html)（界面组件以文字、表格及 Mermaid 表达）。
