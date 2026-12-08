# 原始聊天 20 · 源系统与数据仓库模型资产

2026-12-01。保留用户原话及助手可见答复；界面组件转为 Markdown，图示转为 Mermaid，非逐字 UI 序列化。不包含内部工具调用。

## 用户

05-etl\hdw\winex\WiNEX-患者信息\WiNEX-患者信息.json
这个是df的作业，内部设计到源端的表和目标表，对应的模型也已经在excel内，思考下该如何保存到 03 04 目录

## 助手

我阅读了仓库 `main` 分支的实际作业 JSON，以及现有工作空间架构、源系统知识库设计和 DF 元数据模型。

这个案例非常适合作为 `03-sources`、`04-models`、`05-etl` 三个目录的首个贯通案例。

**我的建议是：从 DF 作业中提取源端和目标端的模型信息，形成独立、可复用的表级模型资产，而不是按照作业维度保存模型。**

### 一、明确三个目录的职责

```mermaid
flowchart TD
  S["03-sources · 业务源系统模型：PERSON / PERSONAL_ADDRESS / VALUE_SET"] --> E["05-etl · 数据集成与转换：WiNEX-患者信息.json"]
  E --> M["04-models · 标准数据仓库模型：person / person_address / person_contact"]
```

| 目录 | 核心问题 | 维护对象 |
| --- | --- | --- |
| 03-sources | 原始业务数据是什么？ | 业务系统、厂商、版本、表、字段 |
| 04-models | 标准数据应该是什么？ | HDW、ODR 表及字段定义 |
| 05-etl | 如何完成数据转换？ | Job、Task、Mapping、SQL、Schedule |
| 08-knowledge/df | DF 如何描述和执行作业？ | DF 产品内部元数据及技术知识 |

这里存在一个重要区别：**DF 作业中保存的表结构是作业使用的模型快照，而不是模型本身的唯一权威定义。**

原始 Excel 和 JSON 仍然完整保留在 05-etl，不因提取模型而删除其内部表结构，否则可能影响 DF 原生导入及作业还原。

### 二、当前作业实际涉及哪些模型

通过关联 JSON 内的 etl_task_table 和 etl_task_column，可以提取出以下信息：5 个 ETL Task、28 条表配置、841 条字段配置、9 张 WiNEX 源表、5 张 HDW 目标表、2 张公共辅助输入表。

| WiNEX 源表 | 字段数 |
| --- | ---: |
| PERSON | 95 |
| PERSON_AGGREGATE | 77 |
| PERSONAL_ADDRESS | 17 |
| PERSONAL_TELECOM | 11 |
| PERSONAL_IDENTIFICATION | 10 |
| PERSONAL_IDENTITY | 9 |
| BIZ_ROLE_CONTACT | 16 |
| ROLE | 12 |
| VALUE_SET | 16 |
| 合计 | 263 |

这些表属于 WiNEX 的 WINDBA schema，应归入 03-sources。

| HDW 目标表 | 业务含义 | 字段数 |
| --- | --- | ---: |
| person | 个人信息 | 106 |
| person_address | 个人地址信息 | 40 |
| person_contact | 个人联系方式 | 45 |
| person_identification | 个人证件标识（按表名初步理解） | 23 |
| person_identity | 个人身份（按表名初步理解） | 20 |
| 合计 | | 234 |

这五张表应归入 04-models/hdw/，不应归入 WiNEX 专属目录，因为其他源系统也可能向相同的 HDW 标准表集成数据。

| 表名 | 字段数 | 实际数据源 | 建议归属 |
| --- | ---: | --- | --- |
| value_mapping | 12 | HDW Greenplum | 04-models/hdw/ |
| basedata_organization | 44 | HDW Greenplum | 04-models/hdw/ |

虽然这两张表在 DF 中的 table_group 为 SOURCE，但其实际数据源是 HDW，而不是 WiNEX。

因此，**不能简单根据 DF 的 SOURCE 和 TARGET 标记决定模型的归属，必须根据模型实际所属系统判断。**

本次作业最终可以沉淀 16 张独立表模型，共计 553 个去重后的字段。

### 三、推荐目录结构

```text
03-sources/
└── his/
    └── winning/
        └── winex/
            └── v1.0/
                ├── README.md
                └── models/
                    ├── PERSON.md
                    ├── PERSON_AGGREGATE.md
                    ├── PERSONAL_ADDRESS.md
                    ├── PERSONAL_TELECOM.md
                    ├── PERSONAL_IDENTIFICATION.md
                    ├── PERSONAL_IDENTITY.md
                    ├── BIZ_ROLE_CONTACT.md
                    ├── ROLE.md
                    └── VALUE_SET.md
04-models/
├── hdw/
│   ├── README.md
│   ├── person.md
│   ├── person_address.md
│   ├── person_contact.md
│   ├── person_identification.md
│   ├── person_identity.md
│   ├── value_mapping.md
│   └── basedata_organization.md
└── odr/
    ├── dws/
    ├── ads/
    └── dim/
05-etl/
└── hdw/
    └── winex/
        └── WiNEX-患者信息/
            ├── README.md
            ├── WiNEX-患者信息.json
            └── WiNEX-患者信息_20261201094934.xlsx
```

其中 v1.0 来自当前 DF 作业登记的 source_sys_version，是否对应实际产品版本还需要核实；his 也是本次建议的分类。

后续其他 WiNEX 作业涉及 PERSON 表时，直接复用已有模型，不重复创建。

现阶段建议 HDW 直接采用扁平化的表级文件结构，后续随着表数量增加，再根据 HDW 正式模型体系进行主题分类。

不按照 winex、5x、upload 分类，因为这些是 ETL 的来源适配类别，而不是标准模型类别。

05-etl 只需要增加 README.md，建立源模型、目标模型与作业之间的关联。

### 四、模型文件采用什么格式

我倾向于采用 **一张表一个 Markdown 文件**。

| 格式 | 评价 |
| --- | --- |
| Excel | 保留原始资料，但不适合 Agent 按需读取和 Git Diff |
| JSON | 适合程序交换，但人工维护业务知识不方便 |
| YAML | 结构化程度高，适合后续自动化，但需要制定 Schema |
| SQL DDL | 适合建表，但不能充分表达业务语义 |
| Markdown | 兼顾 Human、Agent、Git 版本管理及业务知识积累 |

目前 Reef 的主要目的是积累工程知识、支持 Human 与 Agent 协同研发，不必提前建立一套独立的模型管理平台。

示例：03-sources/.../models/PERSONAL_ADDRESS.md。所属产品 WiNEX，Oracle，Schema WINDBA，17 字段，资料来源 WiNEX-患者信息作业，核实状态 DF 作业快照，待数据库核实。

| 字段 | 类型 | 主键标志 | 非空 |
| --- | --- | --- | --- |
| PERSONAL_ADDRESS_ID | NUMERIC(19,0) | 是 | 是 |
| PERSON_ID | NUMERIC(19,0) | 否 | 是 |
| ADDRESS_TYPE_CODE | NUMERIC(19,0) | 否 | 否 |
| ADDR_COUNTRY_CODE | NUMERIC(19,0) | 否 | 否 |
| ADDR_PROVINCE_CODE | NUMERIC(19,0) | 否 | 否 |

业务语义待结合源系统资料及数据库核实后补充；关联关系待核实实际主外键及业务关联关系。来源依据：WiNEX-患者信息.json 中的 etl_task_table、etl_task_column。

实际生成文件时，应保存完整字段，而不是只保存 ETL 已映射或选中的字段。

### 五、如何从 DF 作业提取模型

当前已有足够的结构化数据，不需要 LLM 逐个分析和生成字段定义，可以通过确定性脚本完成提取。

```mermaid
flowchart TD
    J["WiNEX-患者信息.json"] --> T["etl_task_table · 28 行"]
    J --> C["etl_task_column · 841 行"]
    T --> D["关联、归属判断、去重、检测字段定义差异"]
    C --> D
    D --> S["03-sources · 9 张 WiNEX 表"]
    D --> M["04-models · 7 张 HDW 表"]
```

| 模型属性 | DF 元数据字段 |
| --- | --- |
| 所属数据源 | datasource_id |
| Schema | schema_name |
| 表名 | table_name |
| 表说明 | table_comment |
| 字段名 | column_name |
| 字段类型 | column_type |
| 长度 | column_precision |
| 精度 | column_scale |
| 主键标志 | is_primarykey |
| 非空标志 | not_null |
| 默认值 | default_value |
| 字段说明 | column_comment |
| 字段顺序 | position |

而 DF 自身的 id、job_id、task_id、step_id、checked、column_alias 等作业配置属性，不属于独立业务模型，不需要提取到 03、04 中。

### 六、发现了一个实际的模型不一致问题

我对 JSON 中多次出现的公共表进行了字段级比较。

VALUE_SET 表被五个 Task 使用，其中 VALUE_NO 字段存在长度差异：

| Task | 字段 | 长度 |
| --- | --- | ---: |
| person | VALUE_NO | 128 |
| person_address | VALUE_NO | 128 |
| person_contact | VALUE_NO | 32 |
| person_identification | VALUE_NO | 128 |
| person_identity | VALUE_NO | 128 |

另外两张公共表 value_mapping、basedata_organization 的重复记录，在本次检查的模型属性上是一致的。

这进一步说明独立维护模型的必要性。

对于 VALUE_NO，不能直接选择出现次数最多的 128 作为真实字段长度，而应通过 Oracle 数据库元数据核实，判断是 DF 作业缓存过期、配置差异还是其他原因。

**提取模型、核实模型、修复 ETL 配置，是三个不同的动作。**

### 七、模型与作业如何关联

建议暂时不引入独立的血缘 Registry，不创建额外的 lineage.json 或 mapping.yaml。

因为 DF 作业本身已经保存了较完整的字段映射关系，包括 etl_task_mapping：234 条字段映射记录；etl_task_step_join：8 条 Join 配置记录；etl_task_step_hop：28 条步骤连线记录。

在 Job 的 README.md 中，通过 Markdown 链接引用源模型、HDW 模型即可。字段级映射继续由原有作业 JSON 表达。

| 研发场景 | 优先读取 |
| --- | --- |
| 分析 WiNEX 业务字段 | 03-sources |
| 设计 HDW 模型 | 04-models + 03-sources |
| 修改 DF 集成作业 | 05-etl + 相关模型 |
| 验证源端与目标端差异 | 03-sources + 04-models + 05-etl |
| 分析指标数据异常 | 从下游向上游逐级追溯 |

### 八、最终建议

遵循第一性原理、KISS、YAGNI，现阶段只需要确立五条规则：

1. **One Table, One File**：同一系统、同一模型版本下，一张物理表对应一个模型文件。
2. **Domain Ownership**：根据实际模型归属决定保存到 03 还是 04，不根据 ETL 的输入输出角色决定。
3. **Native Preservation**：05 保留 DF 原始 Excel 和结构化 JSON，保障原生作业还原。
4. **Evidence First**：DF 提取的模型属于已观察快照，经过数据库或正式模型资料核实后，才能确认为可信模型。
5. **Incremental Knowledge**：先沉淀确定的表和字段结构，再逐步丰富业务语义、数据粒度、关联关系及使用经验。

这个案例可以作为后续所有 HDW 集成作业的模型知识沉淀范例。随着作业不断归档，03-sources 和 04-models 就可以逐步形成完整、可复用的数据模型知识库，而不必一开始就进行全量模型整理。

本次已核查仓库 JSON 和相关设计文档，尚未直接核验 Oracle、Greenplum 数据库或逐 sheet 校验原始 Excel，也尚未修改仓库。目录细分和 Markdown 文件格式为本次候选设计。

## 用户

可以，保存讨论和设计
