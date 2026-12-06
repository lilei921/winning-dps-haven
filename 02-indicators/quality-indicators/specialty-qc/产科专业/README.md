# 产科专业

## 专题定位与研发入口

检索范围：孕产妇、分娩及围产期诊疗质量；关联单病种中的剖宫产。实际纳入对象、统计时间、计数单位、公式及标签规则以适用政策和指标清单为准，不以导航概述替代业务定义。

指标入口：[indicators.csv](indicators.csv)、[red-house/indicators.csv](red-house/indicators.csv)。

历史校验依据：[validation.md](validation.md)。校验报告不是重新审批的证据。

研发时根据指标的业务粒度和筛选条件读取本专题需求文件，按需引用 [共享语义](../../../semantics/) 和 [解析标准](../../../standards/)，再查找实际模型、ETL、BI 资产。未建立明确映射的下游实现不推定已完成。

## 来源与已有资产

本目录归集既有成果；迁移不代表重新校验或人工审批通过。

政策提取：[产科专业医疗质量控制指标（2019 年版）.csv](../../../../01-policies/quality-indicators/national/03-specialty-qc/04-%E4%BA%A7%E7%A7%91%E4%B8%93%E4%B8%9A/%E4%BA%A7%E7%A7%91%E4%B8%93%E4%B8%9A%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%EF%BC%882019%20%E5%B9%B4%E7%89%88%EF%BC%89.csv)。 原件：[产科专业医疗质量控制指标（2019 年版）.pdf](../../../../01-policies/quality-indicators/national/03-specialty-qc/04-%E4%BA%A7%E7%A7%91%E4%B8%93%E4%B8%9A/%E4%BA%A7%E7%A7%91%E4%B8%93%E4%B8%9A%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%EF%BC%882019%20%E5%B9%B4%E7%89%88%EF%BC%89.pdf)。

| 来源 | 当前文件 | 原文件名（版本线索） |
| --- | --- | --- |
| 原国家基线（归档） | [dictionary-requirements.csv](dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 原国家基线（归档） | [indicators.csv](indicators.csv) | 指标清单_V1.2.csv |
| 红房子病种 | [indicators.csv](red-house/indicators.csv) | 指标清单_V1.0.csv |
| 红房子病种 | [tag-requirements.csv](red-house/tag-requirements.csv) | 标签需求清单_V1.0.csv |
| 原国家基线（归档） | [tag-requirements.csv](tag-requirements.csv) | 标签需求清单_V1.2.csv |
| 原国家基线（归档） | [validation.md](validation.md) | 校验报告_V1.2.md |
| 指标标签解析落地 | [产科专业_调研落地清单_V2.1.xlsx](%E4%BA%A7%E7%A7%91%E4%B8%93%E4%B8%9A_%E8%B0%83%E7%A0%94%E8%90%BD%E5%9C%B0%E6%B8%85%E5%8D%95_V2.1.xlsx) | 产科专业_调研落地清单_V2.1.xlsx |

子目录：[red-house](red-house/)

[指标知识导航](../../../README.md)；[旧路径映射](../../../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/path-map.csv)。
