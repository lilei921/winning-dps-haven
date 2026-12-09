# 医疗质量指标业务知识库

## 定位与目标

面向 Human 与 Agent 的医疗质量指标业务知识入口，支撑质量监测、评价、持续改进、政策应用及数据产品研发。指标业务定义与政策原文、技术实现及运行结果分离。业务对象决定知识归属，业务语义决定是否复用，政策来源决定适用范围。

## 质量指标概览（Catalog）

[**catalog.md**](catalog.md) 是按医院评审五章组织的跨领域专题级业务索引，包含指南章节、版本、页码、历史协作数量及覆盖边界，不等同现行政策总量、审批或研发进度。历史协作 Excel、列筛选及备注分类依据保留于 [原始来源与历史整理记录](https://github.com/lilei921/winning-dps-haven/blob/d4cc7a14cd99e95f9d50954c77d91afbbce5dbc0/02-indicators/quality-indicators/README.md#质量指标概览catalog)。后续根据已确认政策与专题资产维护 Catalog。

## 七个业务知识领域与综合应用入口

| 领域 | 职责与业务范围 |
| --- | --- |
| [资源配置与运行](resource-operation/README.md) | 医院资源、人员、床位及运行指标 |
| [医疗服务能力与医院质量安全](service-quality-safety/README.md) | 医疗服务能力及质量安全业务定义；复用核心制度、专业及管理知识 |
| [专科质控](specialty-qc/README.md) | 临床、医技、护理、药事及专项质量控制 |
| [医疗技术](medical-technology/README.md) | 移植、内镜、ECMO、限制类等技术临床应用质量 |
| [单病种](single-disease/README.md) | 病种与诊疗路径的过程、质量及结局 |
| [核心制度](core-systems/README.md) | 医疗质量安全核心制度落实情况监测 |
| [医院管理](hospital-management/README.md) | 跨专业、跨制度的综合管理质量指标 |

[医院评审](hospital-assessment/README.md) 是跨领域指标应用入口，保存完整评审清单、选用关系及重庆成组交付，不另建基础指标定义。

上述为知识维护边界，不代表医学分类互斥。一个指标可被多个场景选用。同一业务编码仅维护一份权威定义；新增或真实差异需经过业务确认。

## 政策依据与医院评审

按 [质量指标政策入口](../../01-policies/quality-indicators/README.md) 选择实际适用来源及版本；评审五章与业务领域的对应关系见 [Catalog](catalog.md) 及 [医院评审](hospital-assessment/README.md)。

## 多来源及复用

国家、地方、医院及 NCIS 指标按真实业务语义组织，固定实际政策版本。完全同口径引用既有编码；真实计算差异及新增单独定义，评价差异和上报编码通过应用映射表达。只有成组且需并行维护时才增加来源子目录；单一来源平级保存不扩大适用范围。保留现有完整交付，不未经验证裁剪、改写编码或合并口径。适用规则见 [指标业务设计](../../00-docs/design/09-indicator-knowledge-and-analysis.md)。

## 指标知识资产与研发入口

| 文件 | 作用 |
| --- | --- |
| [catalog.md](catalog.md) | 专题级跨领域概览、指南章节/版本/页码及历史协作数量，不是指标定义清单 |
| indicators.csv | 指标定义、统计粒度、公式、筛选、来源及依赖；完成解析后的主要业务入口 |
| tag-requirements.csv | 标签业务需求及判定条件 |
| dictionary-requirements.csv | 待建或待确认字典需求，不等于正式值域 |
| modifier-requirements.md / modifier-candidates.csv | 修饰词候选需求，按实际格式保留 |
| atomic-candidates.csv | 原子候选需求，不视为已启用原子 |
| validation.md / 来源校验报告 | 实际校验记录及未决项，不代替业务审批 |
| *-reuse.csv / 对照表 | 按需表达来源、指标复用及差异 |
| 原始调研 Excel | 保留调研和交付证据，不视为重新校验结果 |

[指标解析标准](../standards/) · [共享原子、修饰词、字典及维度](../semantics/)

## 使用与维护

从任务涉及的专题进入，保留实际政策来源、版本、审批引用及验证证据。具体指标、标签需求及已知下游实现关系由对应专题 README 维护；源系统差异不改变业务定义。不以历史报告、目录迁移或已有 SQL 代替业务确认与验收。

## 年度医疗质量安全改进目标

年度改进目标是阶段性政策和指标应用关系，不是独立指标业务领域。政策原件在 01-policies；已确认指标及标签业务定义按实际业务对象维护，年度选用关系引用已有指标编码。实际改进任务及进度由对应管理系统维护。

| 资产 | 说明 |
| --- | --- |
| [2025 年国家医疗质量安全改进目标.pdf](../../01-policies/quality-indicators/national/02-service-quality-safety/2025%20%E5%B9%B4%E5%9B%BD%E5%AE%B6%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8%E6%94%B9%E8%BF%9B%E7%9B%AE%E6%A0%87.pdf) | 政策原件，具体适用性待核实 |
| [年度改进目标_调研落地清单_V2.1.xlsx](%E5%B9%B4%E5%BA%A6%E6%94%B9%E8%BF%9B%E7%9B%AE%E6%A0%87_%E8%B0%83%E7%A0%94%E8%90%BD%E5%9C%B0%E6%B8%85%E5%8D%95_V2.1.xlsx) | 指标标签解析落地的原始调研成果，保留原文件名、版本线索及内容；Excel 对应年度、业务输入和审批证据以实际核实为准 |

原 quality-improvement/ 中的 Excel 已上移至本目录，原目录 README 的来源及限制在此保留。迁移不代表重新校验或人工审批通过。后续按实际内容将新增业务定义及标签需求归入对应专题，不因年度目标变化重复定义指标。

[指标知识导航](../README.md)
