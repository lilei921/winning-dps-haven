## 用户

[原问题附图：育龄期女性癫痫患者妊娠宣教执行率。截图原文见文末附件文字记录。]

variants、v001、v002 这个设计，我觉得有点不好，
第一 名称没有意义，对于llm-wiki知识库而言，路径也是知识的内容或者标签；
第二 结构上和 winning的公版分散开，相同的逻辑分散在不同地方。

单个业务系统知识：03-sources，这个我感觉也不是很好，
从我的理解上来说，第一，专科指控首先需要确定数据来源的业务系统，这个在国家发文内就有数据来源说明。见图片上案例
第二 来源业务系统可能有不同厂商的不同版本，厂商和版本，我理解是绑定的，比如 一个版本，不同小版本之间，估计对口径的 影响没有那么大，我是这样理解的，也不见的对。
以上两点，我觉得的，目录是不是规划为

```text
03-sources/
	emr
		winning-5x
			readme.md   -- 内部解决小版本升级差异说明
		winning-60
	his
		winning-5x
		winning-60
```

## 助手

我认同你的两个修正方向。重新结合实际业务场景和 Reef 的 LLM-Wiki 定位来看，之前的设计仍然偏向传统软件工程的版本管理，没有充分考虑**目录本身就是知识、索引和上下文的一部分**。

对于 Reef，目录设计不仅要解决文件存储问题，还要让 Agent 在不读取大量文件的情况下，仅通过路径就能够理解资产的业务归属、适用范围和潜在复用价值。

因此，我建议：

- 取消 `variants/`、`v001`、`v002` 这种缺少业务语义的目录设计。
- `03-sources` 采用你提出的 `业务系统 / 厂商-产品版本系列` 两级结构。
- 专科质控的公版与第三方适配实现采用相同的组织规则，不再区分特殊的变体目录。
- 以实际数据模型和业务语义的兼容性作为版本划分依据，而不是机械地按照产品发布版本划分。

## 一、从国家政策的数据来源出发

你提供的图片实际上揭示了 Reef 知识组织的一条重要主线。

以**育龄期女性癫痫患者妊娠宣教执行率**为例：

| 政策要素 | 原文对应内容 |
|---|---|
| 业务专业 | 神经系统专业 |
| 指标 | 育龄期女性癫痫患者妊娠宣教执行率 |
| 数据来源 | 电子病历系统（EMRS）、病案首页系统 |
| 分母取数 | 住院癫痫患者、性别、年龄等信息 |
| 分子取数 | 分母患者信息、随访时间及随访记录、相关咨询内容 |
| 业务要求 | 一年内至少接受一次相关咨询 |
| 核对要求 | NCIS p13081、p13071 |

这里存在三个不同层次的知识。

```mermaid
flowchart TD
    A["国家政策与指标定义：确定需要什么数据"] --> B["业务系统及取数需求：EMR、病案、随访记录"]
    B --> C["EMR"]
    B --> D["病案系统"]
    C --> C1["winning-5x"]
    C --> C2["winning-60"]
    C --> C3["其他厂商及版本"]
    D --> D1["winning-5x"]
    D --> D2["winning-60"]
    D --> D3["其他厂商及版本"]
```

同一业务数据需求，不同产品实现

政策确定需要哪些业务数据，源系统知识库解决如何从不同产品中获得这些数据，ETL 解决如何将这些数据关联和加工为统一结果。

这里还需要保留一个细节：图片中正式列出的数据来源是 EMRS 和病案首页系统，但分子采集路径又明确提到了随访系统。因此，不能只机械提取政策中的“数据来源”栏目，还需要结合指标说明和采集路径，识别完整的数据需求。

政策声明的来源、实际所需业务数据、现场真实数据来源，三者应该关联，但不应混为一谈。

## 二、重新设计 03-sources：两级目录更合理

目前仓库的实际设计是：

```text
03-sources/
└── his/
    └── winning/
        └── winex/
            ├── unknown/
            └── v1.0/
```

这种设计虽然符合传统产品知识库的分类方式，但目录层级偏深，将厂商、产品、版本分别作为目录，实际复用价值有限。

我更倾向于你提出的方式。

```text
03-sources/
├── emr/
│   ├── README.md
│   ├── winning-5x/
│   └── winning-60/
│
├── his/
│   ├── README.md
│   ├── winning-5x/
│   └── winning-60/
│
├── medical-records/
│   ├── README.md
│   ├── winning-5x/
│   └── winning-60/
│
├── rehabilitation/
├── nursing/
├── lis/
├── pacs/
└── follow-up/
```

这里将厂商、产品和主要兼容版本合并为一个具有明确语义的目录标识。

| 目录层级 | 知识含义 | 解决的问题 |
|---|---|---|
| `03-sources` | 业务源系统知识 | 数据来自哪里 |
| `emr` | 业务系统类型 | 系统提供什么业务数据 |
| `winning-60` | 产品及兼容版本系列 | 如何获取该产品的数据 |
| `README.md` | 具体知识入口 | 版本差异、模型、业务语义 |

例如 Agent 读取政策后，知道需要 EMR 数据，那么直接定位 `03-sources/emr/` 即可，不需要扫描整个知识库。

### 2.1 业务系统本身也是知识

我建议在 `emr/`、`his/`、`medical-records/` 等业务系统目录下，逐步维护系统级别的 `README.md`。

以 EMR 为例：

```text
03-sources/emr/
├── README.md
├── winning-5x/
│   ├── README.md
│   └── models/
└── winning-60/
    ├── README.md
    └── models/
```

两个层次的 README 职责不同：

| 知识内容 | `emr/README.md` | `emr/winning-60/README.md` |
|---|---|---|
| EMR 的业务职责 | ✓ | |
| 电子病历的业务分类 | ✓ | |
| 通用业务术语 | ✓ | |
| 产品实际表结构 | | ✓ |
| 病历有效状态判定 | | ✓ |
| 产品特有编码 | | ✓ |
| 具体取数方法 | | ✓ |
| 小版本兼容性差异 | | ✓ |

例如，EMR 系统级知识可以描述入院记录、首次病程记录、日常病程记录、出院记录等业务对象及其含义。

而 Winning 60 的 EMR 知识则解决这些业务对象具体存储在哪些表、如何识别文书类型、如何提取结构化数据元等问题。

这样即便未来遇到一个完全陌生的 EMR 产品，Agent 仍然可以利用系统级业务知识指导数据探索。

这比单纯管理不同厂商的数据库表更有价值。

---

## 三、厂商、产品、版本到底应该如何绑定？

你的理解总体是合理的，但需要进一步明确一个原则：

**目录中的版本应该代表数据兼容版本系列（Compatibility Family），而不是严格的产品发布版本。**

例如：

```text
emr/
├── winning-5x/
├── winning-60/
├── vendor-a-3x/
└── vendor-a-4x/
```

如果一个厂商在同一个业务系统领域有多个产品，则补充产品标识：

```text
emr/
├── winning-5x/
├── winning-60/
├── vendor-a-product1-3x/
└── vendor-a-product2-2x/
```

不强制所有目录名包含相同数量的字段，以能够唯一识别产品及兼容版本系列为准。

### 3.1 小版本差异如何管理？

假设 Winning 60 存在以下产品发布版本：

```text
6.0.2604
6.0.2608
6.0.2612
```

不应该默认建立三个独立目录，而应首先集中维护：

```text
03-sources/emr/winning-60/
├── README.md
└── models/
    ├── inpatient_emr_set.md
    ├── inpatient_emr_content.md
    └── inpatient_emr_section.md
```

README 可以包含以下内容：

```markdown
# Winning 60 EMR

## 产品信息

- Vendor: Winning
- Product: 实际产品名称
- Compatibility Family: 60

## 已验证版本

记录实际核实过的产品版本和模型版本。

## 版本差异

记录不同小版本之间的表、字段、编码、
数据粒度、有效状态及业务语义差异。

## 已知限制

记录未验证版本和已知不兼容场景。

## 数据获取

记录经过验证的业务数据获取方法。
```

不需要因为一个版本新增了几个字段，就复制一份完整的系统知识库。

具体表的版本差异还可以直接维护在对应的表模型 Markdown 中，README 只作为入口，不重复维护相同事实。

### 3.2 什么情况下才需要拆分版本目录？

| 版本变化 | 是否需要独立目录 |
|---|---|
| 产品补丁升级 | 通常不需要 |
| 增加与当前业务无关的字段 | 不需要 |
| 增加新的业务表 | 通常不需要 |
| 部分字段名称或类型变化 | 优先记录差异 |
| 少量状态编码变化 | 优先记录差异 |
| 核心业务模型重构 | 需要考虑 |
| 数据粒度及关联体系发生重大变化 | 需要考虑 |
| 大量既有取数方法不再兼容 | 需要考虑 |

但也不能认为所有小版本一定兼容。一个很小的补丁也可能改变病案有效状态、文书存储方式、增量字段或关键编码，进而影响指标结果。

因此，产品版本号只是判断兼容性的线索，真正的依据还是实际模型与业务语义。

**同一个兼容系列内积累差异知识，只有知识与实现出现实质性分化时才拆分目录。**

---

## 四、重新思考 specialty-qc 的目录

你对 `variants/v001` 的批评是成立的。

它有两个根本问题：

1. 路径缺少语义，Agent 必须打开 README 才知道适用哪些业务系统。
2. 将公版与第三方实现人为分开，但两者本质上都是相同业务目标的不同实现。

公版不应该是一种特殊的资产类型。

全套 Winning 5X、全套 Winning 60、混合厂商系统、全第三方系统，只是不同的数据环境及适配实现。

### 4.1 先看当前真实的 SQL 资产

我重新读取了仓库。新增 Excel 现在已经转换为作业目录，神经系统专业的 5X 和 60 分别包含以下五份同名 SQL：

| SQL | Winning 5X | Winning 60 |
|---|:---:|:---:|
| `neu_qctag_inp_cag.sql` | ✓ | ✓ |
| `neu_qctag_inp_cas.sql` | ✓ | ✓ |
| `neu_qctag_inp_ci.sql` | ✓ | ✓ |
| `neu_qctag_inp_ep_cse.sql` | ✓ | ✓ |
| `neu_qctag_inp_pd.sql` | ✓ | ✓ |

这说明真正长期稳定的工程资产，不仅是神经系统专业这个 Job，还包括每一个目标标签表对应的 SQL。

所以实际上存在两种目录组织方式。

### 4.2 方案 A：Job → 系统组合 → SQL

```text
specialty-qc/
└── 神经系统专业/
    ├── winning-5x/
    │   ├── neu_qctag_inp_ci.sql
    │   └── neu_qctag_inp_ep_cse.sql
    │
    ├── winning-60/
    │   ├── neu_qctag_inp_ci.sql
    │   └── neu_qctag_inp_ep_cse.sql
    │
    └── winning-60__emr-vendor-a-3x/
        ├── README.md
        └── neu_qctag_inp_ep_cse.sql
```

所有实现处于同一个层级，不再有 `variants`。

其中：

```text
winning-60__emr-vendor-a-3x
```

表示以 Winning 60 系统组合为基础，其中 EMR 使用 Vendor-A 的 3X 产品系列。

如果有两个系统被替换：

```text
winning-60__emr-vendor-a-3x__medical-records-vendor-b-5x
```

路径本身就包含明确的适配知识。

但这个方案仍然存在一个问题：相同目标表的 SQL 分散在多个系统组合目录中。

### 4.3 方案 B：Job → Task（目标标签表）→ 系统组合

我认为这个方案更加符合 Reef 的长期目标。

```text
specialty-qc/
└── 神经系统专业/
    ├── README.md
    │
    ├── jobs/
    │   ├── winning-5x/
    │   │   ├── 原始作业.xlsx
    │   │   └── 作业.json
    │   └── winning-60/
    │       ├── 原始作业.xlsx
    │       └── 作业.json
    │
    ├── neu_qctag_inp_cag/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    │
    ├── neu_qctag_inp_cas/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    │
    ├── neu_qctag_inp_ci/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    │
    ├── neu_qctag_inp_ep_cse/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    │
    └── neu_qctag_inp_pd/
        ├── winning-5x.sql
        └── winning-60.sql
```

这里将 DF Job 的配置资产与 SQL 研发资产在同一个业务专题内分开组织。

- `jobs/` 保存原始 Excel、JSON 等完整作业配置，以及必要的作业级依赖说明。
- 各 Task 目录集中保存同一个业务加工目标的不同实现。

这不是改变 DF 作业的内部结构，只是改变 Reef 中资产的组织和检索方式。

**方案 A · 系统组合优先**

```text
神经系统专业
├── winning-5x
│   ├── CI.sql
│   └── EP_CSE.sql
├── winning-60
│   ├── CI.sql
│   └── EP_CSE.sql
└── 混合系统组合
    └── EP_CSE.sql
```

相同 SQL 的不同实现分散保存。

**方案 B · Task 优先**

```text
神经系统专业
├── jobs/
├── CI/
│   ├── winning-5x.sql
│   └── winning-60.sql
└── EP_CSE/
    ├── winning-5x.sql
    ├── winning-60.sql
    └── 混合系统组合.sql
```

相同业务逻辑的不同实现集中保存。

| 比较维度 | 方案 A | 方案 B |
|---|---|---|
| 完整 Job 部署 | 更直接 | 通过 Job 配置 |
| 同一标签表 SQL 比较 | 较差 | 优 |
| 跨厂商 SQL 研发 | 一般 | 优 |
| Task 粒度回流 | 一般 | 优 |
| 通用口径修改 | 需要跨目录查找 | 集中查找 |
| LLM 上下文局部性 | 一般 | 优 |
| 初期目录调整成本 | 低 | 略高 |
| 长期知识积累 | 一般 | 优 |

**对于以 LLM-Wiki 和知识驱动研发为目标的 Reef，我更推荐方案 B。**

---

## 五、如何表达三个不同厂商、不同版本的 SQL？

假设 `neu_qctag_inp_ep_cse` 存在以下几种实际适配环境。

| 适配环境 | 病案 | EMR | 康复 |
|---|---|---|---|
| 公司公版 5X | Winning 5X | Winning 5X | Winning 5X |
| 公司公版 60 | Winning 60 | Winning 60 | Winning 60 |
| 混合环境 A | Winning 60 | A 3X | Winning 60 |
| 混合环境 B | B 4X | A 3X | C 2X |
| 混合环境 C | B 4X | A 5X | C 2X |

可以集中保存：

```text
neu_qctag_inp_ep_cse/
├── README.md
├── winning-5x.sql
├── winning-60.sql
│
├── winning-60__emr-a-3x.sql
│
├── emr-a-3x__medical-records-b-4x__rehab-c-2x.sql
│
└── emr-a-5x__medical-records-b-4x__rehab-c-2x.sql
```

以上第三方产品、版本仅为示例。

这里采用两种语义命名：

| 类型 | 命名规则 |
|---|---|
| 标准系统组合 | `winning-5x`、`winning-60` |
| 在标准组合上进行局部适配 | `winning-60__<system>-<product-family>` |
| 多厂商独立组合 | `<system>-<product-family>__...` |

其中 `__` 分隔不同业务系统的适配条件，`-` 连接系统名称、产品及兼容版本标识。

不过，**文件名只承担快速识别和检索的职责，不承担全部适用条件的表达。**

SQL 实际使用的其他业务系统、具体模型版本、增量要求、关联约束及验证范围，仍需要在 SQL 文件头部或同目录 README 中准确记录。

否则一个涉及八九个系统的 SQL，文件名可能会过长，尤其是 Windows 环境下还会增加路径长度问题。

也不应该只因为存在不同医院或不同小版本，就增加一份新 SQL。只有当前实现无法兼容，而且确实需要长期并行维护不同实现时，才建立新的文件。

---

## 六、实际案例证明：除了源模型差异，还有业务口径漂移

我进一步比较了仓库中的两份真实 SQL：

[Winning 5X — neu_qctag_inp_ep_cse.sql](https://github.com/lilei921/winning-dps-reef/blob/main/05-etl/label-prep/specialty-qc/神经系统专业_5X/neu_qctag_inp_ep_cse.sql)

[Winning 60 — neu_qctag_inp_ep_cse.sql](https://github.com/lilei921/winning-dps-reef/blob/main/05-etl/label-prep/specialty-qc/神经系统专业_60/neu_qctag_inp_ep_cse.sql)

| Winning 5X | Winning 60 |
|---|---|
| 1,322 | 1,730 |
| SQL 行数 | SQL 行数 |

针对你图片中的指标，SQL 中已经存在 `EP_WCA_FLAG` 和 `EP_WCA_PREG_FLAG` 等标签。

但两个实现存在值得关注的差异。

| 业务要求 | 5X SQL | 60 SQL |
|---|---|---|
| 育龄期女性 | 年龄、性别判定 | 年龄、性别、月经史相关判定 |
| 年龄时间锚点 | 出院时间，缺失回退记录时间 | 注释明确采用入院年龄 |
| 妊娠宣教 | EMR 文书及文本关键词 | 护理文书或病程文本 |
| 宣教时间窗口 | 需要进一步核实 | 需要进一步核实 |
| 患者年度人数去重 | 需要检查下游实现 | 需要检查下游实现 |

5X SQL 第 1112 行的实际逻辑：

```sql
CASE
    WHEN b.GENDER_NAME = '女'
    AND EXTRACT(
        YEAR FROM AGE(
            COALESCE(b.DISCHARGE_AT, b.RECORD_AT),
            b.BIRTH_DATE
        )
    ) BETWEEN 18 AND 44
    AND COALESCE(emr.HAS_PREGNANCY_EDUCATION, 0) = 1
    THEN '98175'
    ELSE '98176'
END AS EP_WCA_PREG_FLAG
```

60 SQL 中的相关注释：

```sql
-- EP_WCA_FLAG
-- 女性、入院时满18周岁未满45周岁、
-- 入院记录月经史段落未记录绝经

-- EP_WCA_PREG_FLAG
-- 育龄期女性 且
-- 护理文书或病程文本命中妊娠/避孕宣教
```

而图片中的政策定义明确涉及：

- 年龄 18～44 岁、月经周期正常。
- 一年内至少接受一次相关咨询。
- 患者或其照料者接受咨询。
- 按人数统计，而不是简单按住院人次统计。

这里已经不仅是 Winning 5X 和 60 的表结构差异，还可能存在**业务口径不一致（Semantic Drift）**。

例如，“未记录绝经”并不必然等于“月经周期正常”；一次住院期间发现妊娠宣教文书，也不必然等价于政策要求的一年内至少一次咨询。

目前仅从 SQL 静态检查中识别出这些待核实问题，尚不能判定最终 BI 指标一定错误，因为还需要结合下游指标口径和完整加工链路。

但这个案例恰恰证明，将同一个标签表的不同实现集中保存是有价值的。

Agent 可以同时读取：

```text
neu_qctag_inp_ep_cse/
├── winning-5x.sql
└── winning-60.sql
```

结合政策定义、指标解析和目标模型，对两个实现进行横向 Review。

这对于长期保证不同厂商、不同版本下的指标一致性非常重要。

---

## 七、进一步理解 03-sources 的知识价值

我认为 `03-sources` 不应该只是一份数据库模型知识库，而应该是**面向业务数据获取的源系统知识库**。

单个业务系统的知识可以分为四类。

**Business Knowledge · 业务知识**

EMR 中有哪些业务对象，什么是入院记录、出院记录、病历数据元。

**Model Knowledge · 模型知识**

实际表、字段、关联关系、数据粒度、主键及字段含义。

**Data Access Knowledge · 取数知识**

如何获取有效病历、最终主要诊断、宣教记录、结构化临床数据。

**Compatibility Knowledge · 兼容性知识**

不同版本的模型差异、编码差异、取数方法差异和已知限制。

例如随着知识积累，EMR 的目录可能演进为：

```text
03-sources/emr/
├── README.md
│
├── winning-5x/
│   ├── README.md
│   ├── models/
│   └── data-access/
│       ├── inpatient-medical-record.md
│       └── health-education.md
│
└── winning-60/
    ├── README.md
    ├── models/
    └── data-access/
        ├── inpatient-medical-record.md
        ├── structured-data-element.md
        └── health-education.md
```

其中 `data-access/` 不必现在就创建。当 README 内的取数知识逐渐丰富，且出现多个专业反复使用的内容时，再按业务主题拆分。

例如 `health-education.md` 可以沉淀：

| 知识项 | 内容 |
|---|---|
| 业务对象 | 患者健康宣教记录 |
| 来源模型 | 实际业务表及模型引用 |
| 有效记录 | 文书状态、删除状态及完成状态 |
| 宣教对象 | 患者、照料者 |
| 时间字段 | 宣教时间、文书记录时间 |
| 内容获取 | 结构化字段或文书内容 |
| 关联方式 | 患者、就诊关联键 |
| 版本差异 | 不同小版本变化 |
| 验证证据 | 已核实的模型和取数依据 |

注意，这里不定义“癫痫患者妊娠宣教执行率”的业务口径，而是描述如何获得真实的健康宣教数据。

这样神经系统专业、护理专业、其他慢病管理场景都可以复用同一份源系统知识。

---

## 八、面向 LLM-Wiki 的整体知识关联

结合上述设计，我认为 Reef 可以形成以下知识关联体系。

```mermaid
flowchart TD
    A["01-policies：国家政策原文及数据来源说明"] --> B["02-indicators：指标、标签、所需业务数据"]
    B --> C["03-sources：源系统知识"]
    B --> D["04-models：标准模型契约"]
    C --> E
    D --> E
    subgraph E["05-etl / specialty-qc：同一标签表的多个适配实现"]
        E1["Winning 5X"]
        E2["Winning 60"]
        E3["混合厂商"]
    end
    E --> F["06-bi：统一指标计算及呈现"]
```

知识引用关系，而非物理数据加工链路。

这个结构有三条主要的知识检索路径：

| 研发任务 | Agent 检索路径 |
|---|---|
| 新指标研发 | 政策 → 指标 → 所需业务系统 → 源系统知识 → 模型 → SQL |
| 新现场实施 | 现场系统组合 → 源系统知识 → 已有 Task 实现 → 差异适配 |
| 指标错误排查 | BI 指标 → 标签表 → SQL → 源模型 → 政策口径 |

不需要独立的 Registry 或知识图谱引擎，仅通过具有语义的路径、Markdown、文件引用以及实际工程资产，就可以建立初步的知识网络。

---

## 九、现场回流如何变得更加自然？

假设实施一家医院时，发现其 EMR 是第三方产品 A 3X，而其他业务系统都是 Winning 60。

完成神经系统专业适配后，回流过程可以是：

| 新增知识或实现 | 回流位置 |
|---|---|
| 第三方 EMR 产品知识 | `03-sources/emr/a-3x/README.md` |
| 第三方 EMR 表结构 | `03-sources/emr/a-3x/models/` |
| 第三方 EMR 宣教取数方法 | `03-sources/emr/a-3x/data-access/` |
| 癫痫标签 SQL | `neu_qctag_inp_ep_cse/winning-60__emr-a-3x.sql` |
| 脑梗死标签 SQL | `neu_qctag_inp_ci/winning-60__emr-a-3x.sql` |
| 完整 DF 作业配置 | `神经系统专业/jobs/winning-60__emr-a-3x/` |
| 跨系统关联经验 | `08-knowledge/technical/etl/` |

如果下一家医院使用 A 3X 的另一个小版本：

首先读取 `03-sources/emr/a-3x/`，核实模型及语义差异，再判断是否可以直接复用已有 SQL。

如果只需要补充一个兼容版本的说明，那么只更新对应知识文档，不增加 SQL。

如果新知识表明此前实现存在一个通用错误，则修复所有受影响的实现，而不是为每个医院不断增加新文件。

这就形成了真正的知识积累闭环。

---

## 十、最终建议的目录结构

综合上述分析，我建议将两部分设计统一起来。

```text
reef/
├── 03-sources/
│   ├── emr/
│   │   ├── README.md
│   │   ├── winning-5x/
│   │   │   ├── README.md
│   │   │   └── models/
│   │   └── winning-60/
│   │       ├── README.md
│   │       └── models/
│   │
│   ├── his/
│   │   ├── README.md
│   │   ├── winning-5x/
│   │   └── winning-60/
│   │
│   └── medical-records/
│       ├── README.md
│       ├── winning-5x/
│       └── winning-60/
│
├── 04-models/
│
└── 05-etl/
    └── label-prep/
        └── specialty-qc/
            ├── README.md
            │
            └── 神经系统专业/
                ├── README.md
                │
                ├── jobs/
                │   ├── winning-5x/
                │   └── winning-60/
                │
                ├── neu_qctag_inp_cag/
                │   ├── winning-5x.sql
                │   └── winning-60.sql
                │
                ├── neu_qctag_inp_cas/
                │   ├── winning-5x.sql
                │   └── winning-60.sql
                │
                ├── neu_qctag_inp_ci/
                │   ├── winning-5x.sql
                │   └── winning-60.sql
                │
                ├── neu_qctag_inp_ep_cse/
                │   ├── winning-5x.sql
                │   └── winning-60.sql
                │
                └── neu_qctag_inp_pd/
                    ├── winning-5x.sql
                    └── winning-60.sql
```

## 十一、提炼为 Reef 的设计原则

我认为本次讨论可以进一步提炼出几个适用于整个 Reef 的设计原则，而不仅仅适用于专科质控。

| 原则 | 含义 |
|---|---|
| **Semantic Path** | 路径本身是知识，使用具有业务含义的命名 |
| **Business First** | 按稳定的业务对象组织资产 |
| **Compatibility First** | 按实际兼容性划分版本，而非产品发布次数 |
| **Knowledge Locality** | 相同业务逻辑的不同实现集中维护 |
| **Equal Implementation** | 公版与第三方适配采用统一资产结构 |
| **Knowledge Reuse** | 优先积累可跨场景复用的业务、模型及取数知识 |
| **Minimal Sufficient** | 不预建空目录、不复制兼容实现、不引入不必要的框架 |

尤其是 Semantic Path 和 Knowledge Locality，我认为对于 LLM-Wiki 非常重要。

传统工程目录主要是为了管理文件；Reef 的目录还需要帮助 Agent 理解知识之间的关系。

**最终目标不是管理越来越多的 SQL 版本，而是让相同业务目标、不同系统实现、不同版本差异，以及相关知识能够被集中发现、理解、比较和复用。**

本次已经核查仓库当前目录、源系统知识设计及两份真实 SQL。尚未通过数据库 MCP 验证产品小版本兼容性，也没有修改仓库。Task 优先的目录结构是本次新增的设计建议，仍需确认后再进行迁移，并处理现有 Job 配置、SQL 与依赖清单之间的引用关系。

---

## 附件文字记录

原问题附图（image(1).webp）。原图二进制未上传，本节按可见截图转录，供保留问题上下文；不是政策原始文件。

6. 育龄期女性癫痫患者妊娠宣教执行率

指标定义　单位时间内，住院育龄期（18~44岁，月经周期正常）女性癫痫患者（或照料者）在一年内至少接受过1次关于癫痫及治疗如何影响避孕或妊娠的咨询者占同期育龄期女性住院癫痫患者的比例。

计算公式　育龄期女性癫痫患者妊娠宣教执行率=每年至少接受过1次关于癫痫及其治疗如何影响避孕或妊娠的咨询的育龄期女性住院癫痫患者（或其照料者）数/同期育龄期女性住院癫痫患者总数×100%

数据来源　电子病历系统（EMRS）、病案首页系统。

指标说明　咨询包括生殖内分泌情况的评估或相应的药物调整、避孕教育、围孕期叶酸增补知识普及、孕期癫痫及抗癫痫药物潜在风险讨论、妊娠安全教育、哺乳知识普及、针对妊娠需求进行药物评估或调整，及其他相关问题。分子需与既往年度NCIS上报的住院育龄期女性癫痫患者（或照料者）在一年内至少接受过1次关于癫痫及治疗如何影响避孕或妊娠咨询的人数（p13081）进行核对，分母需与既往年度NCIS上报的育龄期住院癫痫患者总数（p13071）进行核对。

采集路径

分子：登录EMRS，结合分母表中患者信息，编写SQL，提取随访系统患者相应随访时间及记录等信息，导出明细表，筛选出癫痫及治疗如何影响避孕或妊娠的咨询者数，形成明细表并计数，即为分子。

分母：结合“同期住院癫痫患者总数明细表”中患者信息（含身份证号、性别、入院时间），筛选出住院期间年龄在18~44周岁的女性，另形成明细表并计数，即为分母。

佐证材料　每年至少接受过1次关于癫痫及其治疗如何影响避孕或妊娠的咨询者数明细表、同期育龄期女性住院癫痫患者总数明细表。

导向及意义　高优。该指标用于监测育龄期女性癫痫患者有关治疗对避孕和妊娠影响的宣教情况，有助于减少妊娠风险，保障母婴安全。

7. 癫痫患者择期手术在院死亡率
