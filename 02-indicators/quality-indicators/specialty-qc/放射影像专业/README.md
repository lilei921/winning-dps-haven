# 放射影像专业

## 专题定位与研发入口

检索范围：影像检查、危急值、报告及图像质量。实际纳入对象、统计时间、计数单位、公式及标签规则以适用政策和指标清单为准，不以导航概述替代业务定义。

指标入口：[indicators.csv](indicators.csv)、[tianjin-indicators.csv](tianjin-indicators.csv)。

历史校验依据：[tianjin-validation.md](tianjin-validation.md)、[validation.md](validation.md)。校验报告不是重新审批的证据。

天津历史报告记录 7 个发文指标、21 行解析结果全部复用国家版；保留完整天津输出，待核实映射及可生成性后再处理冗余。

研发时根据指标的业务粒度和筛选条件读取本专题需求文件，按需引用 [共享语义](../../../semantics/) 和 [解析标准](../../../standards/)，再查找实际模型、ETL、BI 资产。未建立明确映射的下游实现不推定已完成。

## 来源与已有资产

本目录归集既有成果；迁移不代表重新校验或人工审批通过。

政策提取：[放射影像专业医疗质量控制指标（2024 年版）.csv](../../../../01-policies/quality-indicators/national/03-specialty-qc/23-%E6%94%BE%E5%B0%84%E5%BD%B1%E5%83%8F%E4%B8%93%E4%B8%9A/%E6%94%BE%E5%B0%84%E5%BD%B1%E5%83%8F%E4%B8%93%E4%B8%9A%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%EF%BC%882024%20%E5%B9%B4%E7%89%88%EF%BC%89.csv)。 原件：[放射影像专业医疗质量控制指标（2024 年版）.pdf](../../../../01-policies/quality-indicators/national/03-specialty-qc/23-%E6%94%BE%E5%B0%84%E5%BD%B1%E5%83%8F%E4%B8%93%E4%B8%9A/%E6%94%BE%E5%B0%84%E5%BD%B1%E5%83%8F%E4%B8%93%E4%B8%9A%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%EF%BC%882024%20%E5%B9%B4%E7%89%88%EF%BC%89.pdf)。

| 来源 | 当前文件 | 原文件名（版本线索） |
| --- | --- | --- |
| 原国家基线（归档） | [dictionary-requirements.csv](dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 原国家基线（归档） | [indicators.csv](indicators.csv) | 指标清单_V1.2.csv |
| 原国家基线（归档） | [modifier-requirements.md](modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| 原国家基线（归档） | [tag-requirements.csv](tag-requirements.csv) | 标签需求清单_V1.2.csv |
| 天津质量指标 | [tianjin-atomic-candidates.csv](tianjin-atomic-candidates.csv) | 新增原子候选清单_V1.2.csv |
| 天津质量指标 | [tianjin-indicators.csv](tianjin-indicators.csv) | 指标清单_V1.2.csv |
| 天津质量指标 | [tianjin-modifier-candidates.csv](tianjin-modifier-candidates.csv) | 新增修饰词清单_V1.2.csv |
| 天津质量指标 | [tianjin-validation.md](tianjin-validation.md) | 校验报告_V1.2.md |
| 原国家基线（归档） | [validation.md](validation.md) | 校验报告_V1.2.md |
| 指标标签解析落地 | [放射影像_调研落地清单_V2.1.xlsx](%E6%94%BE%E5%B0%84%E5%BD%B1%E5%83%8F_%E8%B0%83%E7%A0%94%E8%90%BD%E5%9C%B0%E6%B8%85%E5%8D%95_V2.1.xlsx) | 放射影像_调研落地清单_V2.1.xlsx |

原天津校验报告记载 7 个发文指标复用国家版；保留完整天津输出，未重新确认复用关系。

[指标知识导航](../../../README.md)；[旧路径映射](../../../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/path-map.csv)。
