# 医疗质量指标业务知识库

## 定位与目标

面向 Human 与 Agent 的医疗质量指标业务知识入口，支撑质量监测、评价、持续改进、政策应用及数据产品研发。指标业务定义与政策原文、技术实现及运行结果分离。业务对象决定知识归属，业务语义决定是否复用，政策来源决定适用范围。

## 六个业务领域

| 领域 | 职责与业务范围 |
| --- | --- |
| [医院评审](hospital-assessment/README.md) | 评审独有定义及五章应用关系；资源配置、运行、医疗服务能力与质量安全 |
| [专科质控](specialty-qc/README.md) | 临床、医技、护理、药事及专项质量控制 |
| [医疗技术](medical-technology/README.md) | 移植、内镜、ECMO、限制类等技术临床应用质量 |
| [单病种](single-disease/README.md) | 病种与诊疗路径的过程、质量及结局 |
| [核心制度](core-systems/README.md) | 医疗质量安全核心制度落实情况监测 |
| [医院管理](hospital-management/README.md) | 跨专业、跨制度的综合管理质量指标 |

上述为知识维护边界，不代表医学分类互斥。一个指标可被多个场景选用。同一业务编码仅维护一份权威定义；新增或真实差异需经过业务确认。

## 政策依据与医院评审

[质量指标政策总览](../../01-policies/quality-indicators/README.md) 收录医疗质量管理与控制指标汇编、评审标准及指南、核心制度、年度改进目标及专业与技术政策。按实际版本核实原件、提取及审批依据。

| 评审章节 | 知识入口 |
| --- | --- |
| 第一章 | [资源配置与运行](hospital-assessment/%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/README.md) |
| 第二章 | [医疗服务能力与医院质量安全](hospital-assessment/%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E5%8C%BB%E9%99%A2%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/README.md)及相关专题 |
| 第三章 | [专科质控](specialty-qc/README.md)、相关[医疗技术](medical-technology/README.md) |
| 第四章 | [单病种](single-disease/README.md) |
| 第五章 | [医疗技术](medical-technology/README.md) |

## 多来源及复用

国家、地方、医院政策来源及 NCIS 采集应用通过实际专题 README、版本和必要复用映射关联。国家基线完整保留；地方未调整继承、明确调整在地方场景覆盖、新增扩展，不删除国家定义；地方仅维护真实计算差异及新增，评价差异和上报编码通过应用映射表达。NCIS 不是行政发文层级，不能默认覆盖国家或地方口径。固定实际国家与地方政策版本，按场景选用，详见设计 07、08。完全同口径引用既有编码；真实语义差异单独定义；只有成组且需要并行维护时才增加来源子目录。单一来源平级保存不扩大适用范围。保留现有完整地方、医院及 NCIS 交付，不未经验证裁剪、改写编码或合并口径。

## 指标知识资产与研发入口

| 文件 | 作用 |
| --- | --- |
| indicators.csv | 指标定义、统计粒度、公式、筛选、来源及依赖；完成解析后的主要业务入口 |
| tag-requirements.csv | 标签业务需求及判定条件 |
| dictionary-requirements.csv | 待建或待确认字典需求，不等于正式值域 |
| modifier-requirements.md / modifier-candidates.csv | 修饰词候选需求，按实际格式保留 |
| atomic-candidates.csv | 原子候选需求，不视为已启用原子 |
| validation.md / 来源校验报告 | 实际校验记录及未决项，不代替业务审批 |
| *-reuse.csv / 对照表 | 按需表达来源、指标复用及差异 |
| 原始调研 Excel | 保留调研和交付证据，不视为重新校验结果 |

[指标解析标准](../standards/) · [共享原子、修饰词、字典及维度](../semantics/) · [通用指标设计](../../00-docs/design/08-indicator-knowledge-and-analysis.md) · [目录与导航规则](../../00-docs/design/10-quality-indicator-directory-design.md)

## 下游研发导航

按任务渐进加载专题 README、政策、指标及标签需求，再读取实际 [源系统知识](../../03-sources/README.md)、[模型资产](../../04-models/)、[ETL 工程资产](../../05-etl/README.md) 和 [BI 工程资产](../../06-bi/README.md)。已观察的 [神经系统标签前置](../../05-etl/quality-indicators/specialty-qc/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E4%B8%93%E4%B8%9A/) 和 [门诊管理标签前置](../../05-etl/quality-indicators/specialty-qc/%E9%97%A8%E8%AF%8A%E7%AE%A1%E7%90%86%E4%B8%93%E4%B8%9A/) 可作为复用检索入口，具体指标映射及验证仍须核实。源系统差异不改变业务定义。

## 使用与维护

从任务涉及的业务对象直接进入，避免全量加载；共享规则只引用权威位置。保留来源、版本、原始证据和审批引用，不以目录迁移、历史报告或已存在 SQL 代替产品确认或数据验收。真实业务差异按设计 08 评审，运行及任务事实由对应系统维护。

## 年度医疗质量安全改进目标

年度改进目标是阶段性政策和指标应用关系，不是独立指标业务领域。政策原件在 01-policies；已确认指标及标签业务定义按实际业务对象维护，年度选用关系引用已有指标编码。实际改进任务及进度由对应管理系统维护。

| 资产 | 说明 |
| --- | --- |
| [2025 年国家医疗质量安全改进目标.pdf](../../01-policies/quality-indicators/national/2025%20%E5%B9%B4%E5%9B%BD%E5%AE%B6%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8%E6%94%B9%E8%BF%9B%E7%9B%AE%E6%A0%87.pdf) | 政策原件，具体适用性待核实 |
| [年度改进目标_调研落地清单_V2.1.xlsx](%E5%B9%B4%E5%BA%A6%E6%94%B9%E8%BF%9B%E7%9B%AE%E6%A0%87_%E8%B0%83%E7%A0%94%E8%90%BD%E5%9C%B0%E6%B8%85%E5%8D%95_V2.1.xlsx) | 指标标签解析落地的原始调研成果，保留原文件名、版本线索及内容；Excel 对应年度、业务输入和审批证据以实际核实为准 |

原 quality-improvement/ 中的 Excel 已上移至本目录，原目录 README 的来源及限制在此保留。迁移不代表重新校验或人工审批通过。后续按实际内容将新增业务定义及标签需求归入对应专题，不因年度目标变化重复定义指标。

[指标知识导航](../README.md) · [质量指标目录设计](../../00-docs/design/10-quality-indicator-directory-design.md) · [旧路径映射及后续调整记录](../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/README.md)
