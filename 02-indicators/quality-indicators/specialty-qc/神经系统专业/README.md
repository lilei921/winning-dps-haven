# 神经系统专业

## 专题定位与研发入口

检索范围：癫痫与惊厥性癫痫持续状态、脑梗死、帕金森病、颈动脉支架置入术、脑血管造影术。实际纳入对象、统计时间、计数单位、公式及标签规则以适用政策和指标清单为准，不以导航概述替代业务定义。

指标入口：[其余四个子专题指标清单](indicators.csv)（204 条记录）、[癫痫专题](癫痫与惊厥性癫痫持续状态/README.md)（60 条记录）。原专业级完整 264 条记录及 102 项标签见[固定指标快照](https://github.com/lilei921/winning-dps-haven/blob/6b0034ea34a6fba96e9f9d1f98a785ef7ba45cb3/02-indicators/quality-indicators/specialty-qc/神经系统专业/indicators.csv)、[固定标签快照](https://github.com/lilei921/winning-dps-haven/blob/6b0034ea34a6fba96e9f9d1f98a785ef7ba45cb3/02-indicators/quality-indicators/specialty-qc/神经系统专业/tag-requirements.csv)；不作为第二套日常维护入口。

专业根目录继续维护其他四个专题及共享标签、字典与修饰词候选。癫痫 22 项专属标签移至子专题，跨专题的“术后并发症标志”仍由本目录维护；字典和修饰词候选不物理拆分。历史校验、调研 Excel 保持原样。

历史校验依据：[validation.md](validation.md)。校验报告不是重新审批的证据。

历史校验报告记录 88 个复合指标、176 个派生指标、205 个独立编码、102 项标签需求、107 项新增修饰词需求、101 项新增字典需求。

| 子专题 | 复合指标 | 派生指标 | 已有标签前置加工入口 |
| --- | ---: | ---: | --- |
| [癫痫与惊厥性癫痫持续状态](癫痫与惊厥性癫痫持续状态/README.md) | 20 | 40 | [neu_qctag_inp_ep_cse](../../../../05-etl/quality-indicators/specialty-qc/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E4%B8%93%E4%B8%9A/neu_qctag_inp_ep_cse/) |
| 脑梗死 | 31 | 62 | [neu_qctag_inp_ci](../../../../05-etl/quality-indicators/specialty-qc/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E4%B8%93%E4%B8%9A/neu_qctag_inp_ci/) |
| 帕金森病 | 11 | 22 | [neu_qctag_inp_pd](../../../../05-etl/quality-indicators/specialty-qc/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E4%B8%93%E4%B8%9A/neu_qctag_inp_pd/) |
| 颈动脉支架置入术 | 19 | 38 | [neu_qctag_inp_cas](../../../../05-etl/quality-indicators/specialty-qc/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E4%B8%93%E4%B8%9A/neu_qctag_inp_cas/) |
| 脑血管造影术 | 7 | 14 | [neu_qctag_inp_cag](../../../../05-etl/quality-indicators/specialty-qc/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E4%B8%93%E4%B8%9A/neu_qctag_inp_cag/) |

业务数据检索涉及诊断、诊疗事件、手术操作、检查检验、药物、评估及随访。按实际标签定义确认数据粒度及可获得性，不以现有 SQL 倒推指标口径。现有 ETL 仅表示资产存在，不代表业务验收。

研发时根据指标的业务粒度和筛选条件读取本专题需求文件，按需引用 [共享语义](../../../semantics/) 和 [解析标准](../../../standards/)，再查找实际模型、ETL、BI 资产。未建立明确映射的下游实现不推定已完成。

[癫痫政策专题](../../../../01-policies/quality-indicators/national/03-specialty-qc/05-神经系统专业/癫痫与惊厥性癫痫持续状态/README.md)：已建立专题转换、提取和待确认解读；并非 Human Gate 1 通过。

[癫痫政策影响分析](%E7%99%AB%E7%97%AB%E6%94%BF%E7%AD%96%E5%BD%B1%E5%93%8D%E5%88%86%E6%9E%90.md)：20项政策条款与现有复合/分子/分母编码的映射，以及 NEU-EPI-06 标签与两套 SQL 的静态影响追溯；待业务确认。

## 来源与已有资产

本目录归集既有成果；迁移不代表重新校验或人工审批通过。

政策提取：[神经系统疾病医疗质量控制指标（2020 年版）.csv](../../../../01-policies/quality-indicators/national/03-specialty-qc/05-神经系统专业/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E7%96%BE%E7%97%85%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%EF%BC%882020%20%E5%B9%B4%E7%89%88%EF%BC%89.csv)。 原件：[神经系统疾病医疗质量控制指标（2020 年版）.pdf](../../../../01-policies/quality-indicators/national/03-specialty-qc/05-神经系统专业/%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F%E7%96%BE%E7%97%85%E5%8C%BB%E7%96%97%E8%B4%A8%E9%87%8F%E6%8E%A7%E5%88%B6%E6%8C%87%E6%A0%87%EF%BC%882020%20%E5%B9%B4%E7%89%88%EF%BC%89.pdf)。

| 来源 | 当前文件 | 原文件名（版本线索） |
| --- | --- | --- |
| 原国家基线（归档） | [dictionary-requirements.csv](dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 原国家基线（归档） | [indicators.csv](indicators.csv)（其他四个专题）及[癫痫指标](癫痫与惊厥性癫痫持续状态/indicators.csv) | 指标清单_V1.2.csv |
| 原国家基线（归档） | [modifier-requirements.md](modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| 原国家基线（归档） | [tag-requirements.csv](tag-requirements.csv)（其他及共享）及[癫痫专属标签](癫痫与惊厥性癫痫持续状态/tag-requirements.csv) | 标签需求清单_V1.2.csv |
| 原国家基线（归档） | [validation.md](validation.md) | 校验报告_V1.2.md |
| 指标标签解析落地 | [神经系统_调研落地清单_V2.1.xlsx](%E7%A5%9E%E7%BB%8F%E7%B3%BB%E7%BB%9F_%E8%B0%83%E7%A0%94%E8%90%BD%E5%9C%B0%E6%B8%85%E5%8D%95_V2.1.xlsx) | 神经系统_调研落地清单_V2.1.xlsx |

[指标知识导航](../../../README.md)；[旧路径映射](../../../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/path-map.csv)。
