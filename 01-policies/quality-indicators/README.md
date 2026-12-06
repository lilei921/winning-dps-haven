# 医疗质量指标政策知识导航

## 国家基线、地方差异与 NCIS

采用 [Baseline + Overlay](../../00-docs/design/07-policy-knowledge-and-extraction.md)：national/ 完整国家基线及配套依据；local/<省市>/ 完整原件、完整提取、-解读.md 和 -差异.csv；ncis/<年度>/ 独立调查与填报要求（非行政发文层级）。国家基线要求完整保留（仓库现有资产不等于已证明完整覆盖），地方未调整继承、明确调整仅在适用地方场景覆盖、新增扩展，不删除国家基线；各地方固定实际国家基线版本。NCIS 不默认覆盖任何行政政策。以下索引指向当前实际资产。发文、生效、替代关系及实际指标差异仍待核实。

按政策自身业务属性归集原件和结构化提取。保留政策名称及实际版本，部分指南已按业务章节忠实拆分，其他原件按实际任务转换；归集、提取、解读和审批分别记录。

- [国家政策及配套依据](national/README.md)；[地方政策](local/README.md)；[NCIS 年度采集](ncis/README.md)。
- [专科及专项质控](national/03-specialty-qc/README.md)：27 份独立 PDF 及对应提取。
- [医疗技术质控](national/05-medical-technology/README.md)：原第三章资料目录归集的 5 份、原第五章资料目录归集的 16 份原件及对应提取，另已补充国卫办医发〔2022〕6号两份完整附件；不同年份不得互相替代。
- [政策指标拆分规范](policy-pdf-parser-最终版.md)；[设计 07](../../00-docs/design/07-policy-knowledge-and-extraction.md)；[迁移记录](../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/README.md)。

## 各来源入口与维护边界

- [国家基线及配套资料清单](national/README.md)：五章导航、国家评审标准及辅助资料；详细资产由各章 README 维护。
- [地方政策完整清单](local/README.md)，征求意见稿仅供预研。
- [NCIS 2025 调查资料完整清单](ncis/2025/README.md)。
- [01 质量指标核查协作.xlsx（历史固定版本）](https://github.com/lilei921/winning-dps-haven/blob/67640c089565258b0abe76f8698c440224734105/01-policies/quality-indicators/01%20%E8%B4%A8%E9%87%8F%E6%8C%87%E6%A0%87%E6%A0%B8%E6%9F%A5%E5%8D%8F%E4%BD%9C.xlsx)：已从当前分支移除，仅作为 Catalog 历史来源追溯，不作为正式政策证据。

## 五章业务导航

三级医院评审标准及数据指标采集与评价指南是整个医疗质量指标业务板块的全局性知识，覆盖五章。地方实施细则归 local/<省市>/；第一、第二章章级历史提取各一份 CSV，分别已有六节、三节指南正文摘录；核心制度与年度改进目标归第二章第二节业务范围，原件和提取仍留章级并引用。独立专科及医疗技术政策按自身业务属性组织，并可供其他质量管理场景复用。第一、二、四章保留指南分节，第三章保留指南 26 节顺序并追加 Haven 导航编号 27（核医学专业），以神经系统专业为内部拆分案例，第五章保留三节分类及节内原序号；指南未单列的独立政策原则上不强行编号，完整来源映射见对应章节 README。第五章已确认移出国家限制类技术目录的 5 份 2017 年版原件单列保存，已废止版本不得作为现行指标依据。

| 正式章节 | 业务内容 | 当前政策资产入口 |
| --- | --- | --- |
| 第一章 | 资源配置与运行数据指标 | [01-resource-operation](national/01-resource-operation/README.md)：六节指南摘录、章级 CSV |
| 第二章 | 医疗服务能力与医院质量安全指标 | [02-service-quality-safety](national/02-service-quality-safety/README.md)：三节指南摘录、章级 CSV、核心制度及年度目标 |
| 第三章 | 重点专业质量控制指标 | [03-specialty-qc](national/03-specialty-qc/README.md)：26 个指南专业 + 27 核医学（补充）；神经系统案例 |
| 第四章 | 单病种（术种）质量控制指标 | [04-single-disease](national/04-single-disease/README.md)，总体标准与指南、三节正文摘录；尚无独立政策原件 |
| 第五章 | 重点医疗技术临床应用质量控制指标 | [05-medical-technology](national/05-medical-technology/README.md)：20 个指南条目、额外技术及来源差异 |

章节业务映射不等于逐条确认政策适用性；具体指标、发文版本及正式引用范围以原件与指南核实为准。

## 总体评审标准、采集评价指南及第一、二章提取

| 文件 | 同名提取 | 说明 |
| --- | --- | --- |
| [三级医院评审标准（2025版）.pdf](national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89.pdf) | — | 总体评审依据，适用性待复核 |
| [三级医院评审标准（2025版）云南省实施细则(试行).pdf](local/%E4%BA%91%E5%8D%97%E7%9C%81/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E4%BA%91%E5%8D%97%E7%9C%81%E5%AE%9E%E6%96%BD%E7%BB%86%E5%88%99%28%E8%AF%95%E8%A1%8C%29.pdf) | — | 原件，适用性待复核 |
| [三级医院评审标准（2025版）数据指标采集与评价指南_合并版_.docx](national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.docx) | [Markdown](national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md) | 出版指南（2026 年 6 月第 1 版），辅助解读与采集；不等同官方标准原件。 |
| [第一章_资源配置与运行数据指标.csv](national/01-resource-operation/%E7%AC%AC%E4%B8%80%E7%AB%A0_%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87.csv) | — | 章节提取，关联评审原件及指南 |
| [第二章_医疗服务能力与医院质量安全指标.csv](national/02-service-quality-safety/%E7%AC%AC%E4%BA%8C%E7%AB%A0_%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E5%8C%BB%E9%99%A2%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8%E6%8C%87%E6%A0%87.csv) | — | 章节提取，关联评审原件及指南 |


## 独立政策与历史汇总

| 文件 | 同名提取 | 说明 |
| --- | --- | --- |
| [2025 年国家医疗质量安全改进目标.pdf](national/02-service-quality-safety/2025%20%E5%B9%B4%E5%9B%BD%E5%AE%B6%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8%E6%94%B9%E8%BF%9B%E7%9B%AE%E6%A0%87.pdf) | — | 原件，适用性待复核 |
| [医疗质量安全核心制度落实情况监测指标（2025年版）.pdf](national/02-service-quality-safety/%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8%E6%A0%B8%E5%BF%83%E5%88%B6%E5%BA%A6%E8%90%BD%E5%AE%9E%E6%83%85%E5%86%B5%E7%9B%91%E6%B5%8B%E6%8C%87%E6%A0%87%EF%BC%882025%E5%B9%B4%E7%89%88%EF%BC%89.pdf) | [CSV](national/02-service-quality-safety/%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8%E6%A0%B8%E5%BF%83%E5%88%B6%E5%BA%A6%E8%90%BD%E5%AE%9E%E6%83%85%E5%86%B5%E7%9B%91%E6%B5%8B%E6%8C%87%E6%A0%87%EF%BC%882025%E5%B9%B4%E7%89%88%EF%BC%89.csv) | 原件，适用性待复核 |
| [医疗质量管理与控制指标汇编（8.0版）.pdf](national/%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E7%AE%A1%E7%90%86%E4%B8%8E%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%E6%B1%87%E7%BC%96%EF%BC%888.0%E7%89%88%EF%BC%89.pdf) | — | 原件，适用性待复核 |
| [重点专业+核心制度.csv](national/%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%2B%E6%A0%B8%E5%BF%83%E5%88%B6%E5%BA%A6.csv) | — | 历史汇总，未重新校验 |
| [重点专业+核心制度.xlsx](national/%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%2B%E6%A0%B8%E5%BF%83%E5%88%B6%E5%BA%A6.xlsx) | [CSV](national/%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%2B%E6%A0%B8%E5%BF%83%E5%88%B6%E5%BA%A6.csv) | 历史汇总，未重新校验 |

## 知识使用顺序

先确定国家、地方或 NCIS 的适用来源及版本，再定位章、节、专业或技术；读取原件、固定来源的忠实 Markdown 及结构化提取，核验定义、公式、共享上下文和版本差异。完成政策解读与 Human Gate 1 后，再进入 [指标专题 Catalog](../../02-indicators/quality-indicators/catalog.md) 和指标解析。指南摘录、历史 CSV 和资产数量均不是审批或实际研发完成的证据。

## 专科及专项质控

[第三章政策导航](national/03-specialty-qc/README.md) 按指南原有 26 节顺序维护专业政策、结构化提取及已有专题解读入口；核医学沿历史协作表顺序补充 Haven 导航编号 27，非指南原序号；其他独立专业政策原则上不补编序号。具体文件、版本及缺失状态由第三章 README 就近维护，本总览不重复列出逐项文件。

## 医疗技术质控

[第五章政策导航](national/05-medical-technology/README.md) 按指南三节分类及节内顺序维护技术政策、原件与提取的覆盖情况，并单列指南之外或待核映射的独立政策。具体文件及版本缺口由对应分类 README 维护。不同年份原件不得互相替代，提取存在不代表已核验、适用或审批。

## 历史资料归集关系

原 hospital-assessment/README.md 的第三章 1–32、第五章 1–16 资料归集序号及文件对应关系完整保留在 [历史固定快照](https://github.com/lilei921/winning-dps-haven/blob/d2131a00ee259a83b14de826119a611473db4f1f/01-policies/quality-indicators/README.md#历史资料归集关系)；[原第三章归集顺序](https://github.com/lilei921/winning-dps-haven/blob/d2131a00ee259a83b14de826119a611473db4f1f/01-policies/quality-indicators/README.md#原第三章资料归集顺序历史来源非正式条款清单) · [原第五章归集顺序](https://github.com/lilei921/winning-dps-haven/blob/d2131a00ee259a83b14de826119a611473db4f1f/01-policies/quality-indicators/README.md#原第五章资料归集顺序历史来源非正式条款清单)。这些序号仅是历史资料来源线索，不是正式评审条款编号；原第三章归集的 5 份医疗技术原件已按业务属性归第五章。当前阅读及定位以实际指南章节与就近 README 为准，历史清单不继续维护。

[返回政策总入口](../README.md)。
