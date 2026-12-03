# 医院评审指标与应用关系

医院评审是指标应用体系，兼有独有业务定义。评审选用关系与指标权威定义分离；按业务对象复用，保留原文、章节、版本及真实差异。第一、二章已改用稳定业务名称，章节及政策关系仍保留。第三至五章不另建国家重复指标目录。

[评审政策及五章政策索引](../../../01-policies/quality-indicators/README.md) · [质量指标总览](../README.md)

| 评审章节 | 业务知识入口 |
| --- | --- |
| 第一章 资源配置与运行 | [资源配置与运行](%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/README.md) |
| 第二章 医疗服务能力与医院质量安全 | [医疗服务能力与医院质量安全](%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E5%8C%BB%E9%99%A2%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/README.md)，按需关联核心制度及其他专业 |
| 第三章 重点专业质控 | [专科质控](../specialty-qc/README.md)及[医疗技术](../medical-technology/README.md) |
| 第四章 单病种 | [单病种](../single-disease/README.md) |
| 第五章 医疗技术 | [医疗技术](../medical-technology/README.md) |

完整评审清单：[三级医院评审（2025年版）指标清单.csv](%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%EF%BC%882025%E5%B9%B4%E7%89%88%EF%BC%89%E6%8C%87%E6%A0%87%E6%B8%85%E5%8D%95.csv)。它是评审应用和历史交付入口，不自动成为第二套业务定义。

## 重庆评审成果

[chongqing/](chongqing/) 现有五章完整成果保留；历史报告含跨章引用、47 列差异输出及独立业务口径（如血培养污染率计量对象差异）。待产品核实政策、公式树及复用关系后再归并，不直接拆分。


按实际政策及来源版本识别适用范围。既有成果和历史校验不能替代人工审批；共享语义和解析规则见 [semantics](../../semantics/) 与 [standards](../../standards/)。


## 原始来源与版本线索


本目录归集既有成果；迁移不代表重新校验或人工审批通过。

评审依据候选：[《三级医院评审标准（2025年版）》.pdf](../../../01-policies/quality-indicators/%E3%80%8A%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E5%B9%B4%E7%89%88%EF%BC%89%E3%80%8B.pdf)；[三级医院评审标准（2025版）数据指标采集与评价指南_合并版_.docx](../../../01-policies/quality-indicators/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.docx)。实际适用版本待核实。

原始业务输入、适用版本和审批证据以已有成果及后续核实为准。

| 来源 | 当前文件 | 原文件名（版本线索） |
| --- | --- | --- |
| 重庆 | [dictionary-requirements.csv](chongqing/%E7%AC%AC%E4%B8%80%E7%AB%A0%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 重庆 | [indicators.csv](chongqing/%E7%AC%AC%E4%B8%80%E7%AB%A0%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/indicators.csv) | 指标清单_V1.2.csv |
| 重庆 | [modifier-requirements.md](chongqing/%E7%AC%AC%E4%B8%80%E7%AB%A0%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| 重庆 | [tag-requirements.csv](chongqing/%E7%AC%AC%E4%B8%80%E7%AB%A0%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/tag-requirements.csv) | 标签需求清单_V1.2.csv |
| 重庆 | [validation.md](chongqing/%E7%AC%AC%E4%B8%80%E7%AB%A0%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/validation.md) | 校验报告_V1.2.md |
| 重庆 | [dictionary-requirements.csv](chongqing/%E7%AC%AC%E4%B8%89%E7%AB%A0%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%E8%B4%A8%E6%8E%A7%E6%8C%87%E6%A0%87/dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 重庆 | [indicators.csv](chongqing/%E7%AC%AC%E4%B8%89%E7%AB%A0%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%E8%B4%A8%E6%8E%A7%E6%8C%87%E6%A0%87/indicators.csv) | 指标清单_V1.2.csv |
| 重庆 | [modifier-requirements.md](chongqing/%E7%AC%AC%E4%B8%89%E7%AB%A0%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%E8%B4%A8%E6%8E%A7%E6%8C%87%E6%A0%87/modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| 重庆 | [tag-requirements.csv](chongqing/%E7%AC%AC%E4%B8%89%E7%AB%A0%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%E8%B4%A8%E6%8E%A7%E6%8C%87%E6%A0%87/tag-requirements.csv) | 标签需求清单_V1.2.csv |
| 重庆 | [validation.md](chongqing/%E7%AC%AC%E4%B8%89%E7%AB%A0%E9%87%8D%E7%82%B9%E4%B8%93%E4%B8%9A%E8%B4%A8%E6%8E%A7%E6%8C%87%E6%A0%87/validation.md) | 校验报告_V1.2.md |
| 重庆 | [dictionary-requirements.csv](chongqing/%E7%AC%AC%E4%BA%8C%E7%AB%A0%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 重庆 | [indicators.csv](chongqing/%E7%AC%AC%E4%BA%8C%E7%AB%A0%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/indicators.csv) | 指标清单_V1.2.csv |
| 重庆 | [modifier-requirements.md](chongqing/%E7%AC%AC%E4%BA%8C%E7%AB%A0%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| 重庆 | [tag-requirements.csv](chongqing/%E7%AC%AC%E4%BA%8C%E7%AB%A0%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/tag-requirements.csv) | 标签需求清单_V1.2.csv |
| 重庆 | [validation.md](chongqing/%E7%AC%AC%E4%BA%8C%E7%AB%A0%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/validation.md) | 校验报告_V1.2.md |
| 重庆 | [指标清单_第五章_V1.csv](chongqing/%E7%AC%AC%E4%BA%94%E7%AB%A0%20%E9%99%90%E5%88%B6%E7%B1%BB%E6%8A%80%E6%9C%AF/%E6%8C%87%E6%A0%87%E6%B8%85%E5%8D%95_%E7%AC%AC%E4%BA%94%E7%AB%A0_V1.csv) | 指标清单_第五章_V1.csv |
| 重庆 | [新增修饰词需求_第五章_V1.csv](chongqing/%E7%AC%AC%E4%BA%94%E7%AB%A0%20%E9%99%90%E5%88%B6%E7%B1%BB%E6%8A%80%E6%9C%AF/%E6%96%B0%E5%A2%9E%E4%BF%AE%E9%A5%B0%E8%AF%8D%E9%9C%80%E6%B1%82_%E7%AC%AC%E4%BA%94%E7%AB%A0_V1.csv) | 新增修饰词需求_第五章_V1.csv |
| 重庆 | [新增原子需求_第五章_V1.csv](chongqing/%E7%AC%AC%E4%BA%94%E7%AB%A0%20%E9%99%90%E5%88%B6%E7%B1%BB%E6%8A%80%E6%9C%AF/%E6%96%B0%E5%A2%9E%E5%8E%9F%E5%AD%90%E9%9C%80%E6%B1%82_%E7%AC%AC%E4%BA%94%E7%AB%A0_V1.csv) | 新增原子需求_第五章_V1.csv |
| 重庆 | [标签需求_第五章_V1.csv](chongqing/%E7%AC%AC%E4%BA%94%E7%AB%A0%20%E9%99%90%E5%88%B6%E7%B1%BB%E6%8A%80%E6%9C%AF/%E6%A0%87%E7%AD%BE%E9%9C%80%E6%B1%82_%E7%AC%AC%E4%BA%94%E7%AB%A0_V1.csv) | 标签需求_第五章_V1.csv |
| 重庆 | [校验报告_第五章_V1.md](chongqing/%E7%AC%AC%E4%BA%94%E7%AB%A0%20%E9%99%90%E5%88%B6%E7%B1%BB%E6%8A%80%E6%9C%AF/%E6%A0%A1%E9%AA%8C%E6%8A%A5%E5%91%8A_%E7%AC%AC%E4%BA%94%E7%AB%A0_V1.md) | 校验报告_第五章_V1.md |
| 重庆 | [dictionary-requirements.csv](chongqing/%E7%AC%AC%E5%9B%9B%E7%AB%A0%20%E5%8D%95%E7%97%85%E7%A7%8D/dictionary-requirements.csv) | 需要新建的数据字典清单_V1.2.csv |
| 重庆 | [indicators.csv](chongqing/%E7%AC%AC%E5%9B%9B%E7%AB%A0%20%E5%8D%95%E7%97%85%E7%A7%8D/indicators.csv) | 指标清单_V1.5.csv |
| 重庆 | [modifier-requirements.md](chongqing/%E7%AC%AC%E5%9B%9B%E7%AB%A0%20%E5%8D%95%E7%97%85%E7%A7%8D/modifier-requirements.md) | 修饰词新建需求清单_V1.2.md |
| 重庆 | [tag-requirements.csv](chongqing/%E7%AC%AC%E5%9B%9B%E7%AB%A0%20%E5%8D%95%E7%97%85%E7%A7%8D/tag-requirements.csv) | 标签需求清单_V1.5.csv |
| 重庆 | [validation.md](chongqing/%E7%AC%AC%E5%9B%9B%E7%AB%A0%20%E5%8D%95%E7%97%85%E7%A7%8D/validation.md) | 校验报告_V1.2.md |
| 三级医院评审（2025年版）指标清单.csv | [三级医院评审（2025年版）指标清单.csv](%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%EF%BC%882025%E5%B9%B4%E7%89%88%EF%BC%89%E6%8C%87%E6%A0%87%E6%B8%85%E5%8D%95.csv) | 三级医院评审（2025年版）指标清单.csv |

子目录：[chongqing](chongqing/) · [第一章_资源配置与运行](%E8%B5%84%E6%BA%90%E9%85%8D%E7%BD%AE%E4%B8%8E%E8%BF%90%E8%A1%8C/) · [第二章_医疗服务能力与医院质量安全](%E5%8C%BB%E7%96%97%E6%9C%8D%E5%8A%A1%E8%83%BD%E5%8A%9B%E4%B8%8E%E5%8C%BB%E9%99%A2%E8%B4%A8%E9%87%8F%E5%AE%89%E5%85%A8/)

[指标知识导航](../../README.md)；[旧路径映射](../../../00-docs/discussions/assets/2026-12-02-policy-indicator-migration/path-map.csv)。
