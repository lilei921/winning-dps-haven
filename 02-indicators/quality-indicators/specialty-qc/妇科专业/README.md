# 妇科专业

## 专题定位与研发入口

检索范围：妇科疾病诊疗、手术及质量安全；关联妇科相关单病种。实际纳入对象、统计时间、计数单位、公式及标签规则以适用政策和指标清单为准，不以导航概述替代业务定义。

指标入口：[ncis/indicators.csv](ncis/indicators.csv)、[red-house/indicators.csv](red-house/indicators.csv)。

历史校验依据：[ncis/validation.md](ncis/validation.md)。校验报告不是重新审批的证据。

研发时根据指标的业务粒度和筛选条件读取本专题需求文件，按需引用 [共享语义](../../../semantics/) 和 [解析标准](../../../standards/)，再查找实际模型、ETL、BI 资产。未建立明确映射的下游实现不推定已完成。

## 来源与已有资产

本目录归集既有成果；迁移不代表重新校验或人工审批通过。

原始业务输入、适用版本和审批证据以已有成果及后续核实为准。

| 来源 | 当前文件 | 原文件名（版本线索） |
| --- | --- | --- |
| NCIS | [dictionary-requirements.csv](ncis/dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| NCIS | [indicators.csv](ncis/indicators.csv) | 指标清单_V1.2.csv |
| NCIS | [modifier-requirements.md](ncis/modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| NCIS | [tag-requirements.csv](ncis/tag-requirements.csv) | 标签需求清单_V1.2.csv |
| NCIS | [validation.md](ncis/validation.md) | 校验报告_V1.2.md |
| 红房子病种 | [indicators.csv](red-house/indicators.csv) | 指标清单_V1.0.csv |
| 红房子病种 | [tag-requirements.csv](red-house/tag-requirements.csv) | 标签需求清单_V1.0.csv |

子目录：[ncis](ncis/) · [red-house](red-house/)

[指标知识导航](../../../README.md)；[旧路径映射](../../../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/path-map.csv)。
