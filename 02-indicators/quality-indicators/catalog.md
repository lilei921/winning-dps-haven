# 医疗质量指标 Catalog

> 专题级业务知识索引：供 Human 与 Agent 查找评审章节、业务专题、指南出处与历史协作数量。不是指标定义、政策审批、研发进度或已上线指标清单。

## 1. 来源及统计边界

| 来源 | 用途 | 版本与追溯 |
| --- | --- | --- |
| [01 质量指标核查协作.xlsx](../../01-policies/quality-indicators/01%20质量指标核查协作.xlsx) | 保留原有 49 条专题记录及历史复合指标数量 | 「目录」Sheet；源 Git Blob `b603ca61d56ac4546d3639ad5db61a473e4bf1ae`；保留原表行号 |
| [三级医院评审标准（2025版）数据指标采集与评价指南（DOCX）](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.docx) | 出版指南原件；核对章节、目录、病种名称 | 武汉大学出版社，2026 年 6 月第 1 版；Git Blob `1f328dbe1bea7ef4f9ee1a53a0a3afad5697dd65` |
| [同指南（Markdown）](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md) | 正文导航、原书页码、章节及表 9 索引 | Git Blob `2a189492ce80009e9143cc744bbff741eb531508` |

- 以业务专题为索引单位，按指南五章展示；既有协作表中的额外专题继续保留，不能据此认定属于 2025 版评审范围。
- 协作表数量是原 Excel 的历史复合指标数；`—` 表示该来源未提供对应记录、数量或页码，不是 0。指南仅提供版本、目录、页码和病种/技术索引，不将 55 个病种、技术条目或分节数当作复合指标数，不按 4 项通用维度推算指标总量。
- 指南为出版物而非国家卫健委评审标准原件。指南所列版本是检索线索；实际国家基线、地方差异、NCIS 应用和审批按设计 07、08 及政策原件确认。原书页码保留原目录线索，疑似 OCR 字符注明待核。
- 不预建空目录，不增造编码，不重复保存公式和 ICD 编码；已解析的指标、标签及口径仍由实际专题维护。业务归属见 [质量指标总览](README.md)。

## 2. 覆盖概览

| 章节 | 协作表专题数 | 原表有数量专题 | 原表复合指标数 | 指南补充范围 |
| --- | ---: | ---: | ---: | --- |
| 第一章 | 1 | 1 | 34 | 6 个分节 |
| 第二章 | 3 | 3 | 109 | 3 个分节；核心制度与年度目标定位到医院质量指标 |
| 第三章 | 27 | 27 | 705 | 26 个专业，核对版本、页码及重点子专题；核医学保留为原表额外专题 |
| 第四章 | 0 | 0 | — | 表 9 全部 55 个病种（术种），4 项通用评价维度及管理要求 |
| 第五章 | 18 | 7 | 111 | 12 项国家限制类医疗技术、7 项人体器官捐献/获取/移植条目、1 项消化内镜；保留原表额外技术及汇总项 |
| 合计（仅协作表口径） | 49 | 38 | 959 | 11 个原表专题未登记数量 |

本表覆盖本次两个来源的目录信息，不宣称已覆盖全部现行国家、地方、医院或 NCIS 指标，也不重复统计子专题。

## 3. 第一章 医院资源配置与运行指标

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 资源配置与运行 | hospital-assessment | [第一章](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1) | 1 | 资源配置与运行 | 34 | 2 |

### 指南分节（上表专题的下级索引）

| 序号 | 分节 | 原书页码 | 业务范围 |
| --- | --- | --- | --- |
| 一 | [床位配置](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1-section-1) | 1 | 核定床位、实际开放床位、院区床位及新增量 |
| 二 | [卫生技术人员配备](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1-section-2) | 2 | 卫生技术人员、护士、感染管理人员、药学人员配置 |
| 三 | [部分科室资源配置](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1-section-3) | 4 | 儿科、精神科、急诊、重症、麻醉、中医、康复、感染性疾病、全科 |
| 四 | [运行指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1-section-4) | 14 | 手术量、床位使用率、人员支出、四级手术、CMI |
| 五 | [科研指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1-section-5) | 16 | 每百名卫生技术人员科技成果转化金额 |
| 六 | [信息化指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-1-section-6) | 16 | 医院信息平台与省级平台互通共享 |

## 4. 第二章 医疗服务能力与医院质量安全指标

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 医疗服务能力与医院质量安全 | hospital-assessment | [第二章](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-2) | 17 | 医疗服务能力与医院质量安全指标 | 60 | 3 |
| 核心制度 | core-systems | [第二章二（一）医疗质量安全核心制度落实情况](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-2-section-2) | 18 | 核心制度 | 35 | 5 |
| 年度改进目标 | —（应用关系） | [第二章二（二）年度国家医疗质量安全目标改进情况](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-2-section-2) | 31 | 年度改进目标 | 14 | 4 |

### 指南分节（不另计复合指标数）

| 序号 | 分节 | 原书页码 | 业务范围 |
| --- | --- | --- | --- |
| 一 | [医疗服务能力](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-2-section-1) | 17 | 收治病种、住院术种、DRG 组数、CMI、时间及费用消耗指数 |
| 二 | [医院质量指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-2-section-2) | 18 | 核心制度、年度目标、死亡率、非预期再入院、非预期再手术 |
| 三 | [医疗安全指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-2-section-3) | 43 | 术后并发症、产伤、压力性损伤、输血输注反应、跌倒及感染等 |

## 5. 第三章 重点专业质量控制指标

按指南顺序组织；临床检验专业和药事管理专业分别保留协作表旧发文线索，并单列指南 2025 年版，不覆盖既有历史数量或业务定义。

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 临床检验专业 | specialty-qc | [一、临床检验专业医疗质量控制指标(2025年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-1) | 66 | 一、临床检验专业医疗质量控制指标（2015 年版） | 14 | 6 |
| 临床用血 | specialty-qc | [二、临床用血质量控制指标(2019年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-2) | 71 | 二、临床用血质量控制指标(国卫办医函〔2019〕620号) | 10 | 7 |
| 呼吸内科专业 | specialty-qc | [三 、呼吸内科专业医疗质量控制指标(2019年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-3) | 75 | 三、呼吸内科专业医疗质量控制指标(国卫办医函〔2019〕854 号) | 20 | 9 |
| 产科专业 | specialty-qc | [四、产科专业医疗质量控制指标(2019年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-4) | 82 | 四、产科专业医疗质量控制指标(国卫办医函〔2019〕854号) | 12 | 8 |
| 神经系统专业 | specialty-qc | [五、神经系统疾病医疗质量控制指标(2020年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-5) | 87 | 五、神经系统疾病医疗质量控制指标(国卫办医函〔2020〕13 号) | 88 | 10 |
| 肾病专业 | specialty-qc | [六、肾病专业医疗质量控制指标(2020年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-6) | 124 | 六、肾病专业医疗质量控制指标(国卫办医函〔2020〕13号) | 44 | 11 |
| 护理专业 | specialty-qc | [七、护理专业医疗质量控制指标(2020年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-7) | 142 | 七、护理专业医疗质量控制指标(国卫办医函〔2020〕654号) | 33 | 12 |
| 药事管理专业 | specialty-qc | [八、药事管理专业医疗质量控制指标(2025年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-8) | 154 | 八、药事管理专业医疗质量控制指标(国卫办医函〔2020〕654 号) | 27 | 13 |
| 病案管理 | specialty-qc | [九、病案管理质量控制指标(2021年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-9) | 164 | 九、病案管理质量控制指标(国卫办医函〔2021〕28号) | 27 | 14 |
| 心血管系统疾病相关专业 | specialty-qc | [十、心血管系统疾病相关专业医疗质量控制指标(2021年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-10) | 17e（原目录，待核） | 十、心血管系统疾病相关专业医疗质量控制指标(国卫办医函 〔2021〕70号) | 105 | 15 |
| 超声诊断专业 | specialty-qc | [十一、超声诊断专业医疗质量控制指标(2022年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-11) | 218 | 十一、超声诊断专业医疗质量控制指标(国卫办医函〔2022〕 161号) | 13 | 16 |
| 康复医学专业 | specialty-qc | [十二、康复医学专业医疗质量控制指标(2022年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-12) | 223 | 十二、康复医学专业医疗质量控制指标(国卫办医函〔2022〕161 号) | 22 | 17 |
| 临床营养专业 | specialty-qc | [十三、临床营养专业医疗质量控制指标(2022年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-13) | 232 | 十三、临床营养专业医疗质量控制指标(国卫办医函〔2022〕 161号) | 12 | 18 |
| 麻醉专业 | specialty-qc | [十四、麻醉专业医疗质量控制指标(2022年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-14) | 237 | 十四、麻醉专业医疗质量控制指标(国卫办医函〔2022〕161 号 ) | 27 | 19 |
| 肿瘤专业 | specialty-qc | [十五、肿瘤专业医疗质量控制指标(2023年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-15) | 247 | 十五、肿瘤专业医疗质量控制指标(国卫办医政函〔2023〕66 号 ) | 114 | 20 |
| 感染性疾病专业 | specialty-qc | [十六、感染性疾病专业医疗质量控制指标(2023年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-16) | 290 | 十六、感染性疾病专业医疗质量控制指标(国卫办医政函 〔2023〕404号) | 10 | 21 |
| 健康体检与管理专业 | specialty-qc | [十七、健康体检与管理专业医疗质量控制指标(2023年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-17) | 294 | 十七、健康体检与管理专业医疗质量控制指标(国卫办医政函〔2023〕404号) | 8 | 22 |
| 疼痛专业 | specialty-qc | [十八、疼痛专业医疗质量控制指标(2023年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-18) | 296 | 十八、疼痛专业医疗质量控制指标(国卫办医政函〔2023〕404 号 ) | 12 | 23 |
| 整形美容专业 | specialty-qc | [十九、整形美容专业医疗质量控制指标(2023年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-19) | 301 | 十九、整形美容专业医疗质量控制指标(国卫办医政函〔2023〕 404号) | 8 | 24 |
| 急诊医学专业 | specialty-qc | [二十、急诊专业医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-20) | 304 | 二十、急诊医学专业医疗质量控制指标(国卫办医政函〔2024〕 150号) | 15 | 25 |
| 脑损伤评价 | specialty-qc | [二十一、脑损伤评价医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-21) | 311 | 二十一、脑损伤评价医疗质量控制指标(国卫办医政函〔2024〕 150号) | 10 | 26 |
| 病理专业 | specialty-qc | [二十二、病理专业医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-22) | 316 | 二十二、病理专业医疗质量控制指标(国卫办医政函〔2024〕 150号) | 13 | 27 |
| 放射影像专业 | specialty-qc | [二十三、放射影像专业医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-23) | 322 | 二十三、放射影像专业医疗质量控制指标(国卫办医政函〔2024〕150号) | 7 | 28 |
| 门诊管理 | specialty-qc | [二十四、门诊管理医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-24) | 324 | 二十四、门诊管理医疗质量控制指标(国卫办医政函〔2024〕 150号) | 11 | 29 |
| 医院感染管理 | specialty-qc | [二十五、医院感染管理医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-25) | 328 | 二十五、医院感染管理医疗质量控制指标(国卫办医政函 〔2024〕150号) | 13 | 30 |
| 重症医学专业 | specialty-qc | [二十六、重症医学专业医疗质量控制指标(2024年版)](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-3-section-26) | 333 | 二十六、重症医学专业医疗质量控制指标(国卫办医政函 〔2024〕338号) | 22 | 31 |
| 核医学专业 | specialty-qc | —（指南第三章未单列） | — | 二十七、核医学 | 8 | 32 |

### 重点专业的下级主题导航

| 专业 | 指南下级主题（按目录顺序，非独立计数） |
| --- | --- |
| 呼吸内科专业 | 急性肺血栓栓塞症；慢性阻塞性肺疾病急性加重；住院成人社区获得性肺炎 |
| 神经系统专业 | 癫痫与惊厥性癫痫持续状态；脑梗死；帕金森病；颈动脉支架置入术；脑血管造影术 |
| 肾病专业 | IgA 肾病；血液净化技术 |
| 护理专业 | 床护比；护患比；平均护理时数；护士配置；离职率；身体约束；跌倒；压力性损伤；非计划拔管；导管相关感染；VAP；护理级别 |
| 药事管理专业 | 医师与药师人数比；临床药师配置；处方审核与点评；药学监护；静脉用药；抗菌药物；不良反应上报；用药错误报告 |
| 病案管理 | 人力资源配置；病历书写时效性；重大检查记录；诊疗行为记录；病历归档质量 |
| 心血管系统疾病相关专业 | 急性 ST 段抬高型心肌梗死；心房颤动；心力衰竭；高血压；冠状动脉旁路移植术；二尖瓣手术；主动脉瓣手术；主动脉腔内修复术；先心病介入；冠心病介入；心律失常介入 |
| 肿瘤专业 | 乳腺癌；肺癌；肝癌；宫颈癌；胃癌；结直肠癌；食管癌；甲状腺癌；前列腺癌；肾癌 |

下级主题按业务检索名称简化；不建立独立指标定义，指南中的疑似 OCR 字符不作为业务口径。

## 6. 第四章 单病种（术种）质量控制指标

业务领域：[single-disease](single-disease/README.md)。指南第四章包含以下三节；55 个病种（术种）属于评审应用索引，而非已建专题目录或 55 个复合指标。

| 分节 | 原书页码 | 内容 |
| --- | --- | --- |
| [一、单病种（术种）质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-1) | 342 | 出院人数、平均住院费用、平均住院日、死亡率（按指南描述） |
| [二、55个单病种（术种）名称及编码](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) | 343 | 表 9，55 个病种（术种） |
| [三、单病种（术种）管理要求](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-3) | 346 | 管理要求与数据上报；不是独立指标专题 |

### 表 9 病种（术种）索引

名称按 DOCX 与 Markdown 表 9 文本核对，去除断行空格；原始序号保持不变。序号 19 的“杜区”、34 的“官颈”等疑似 OCR 原字保留在来源列，检索名称仅作显式文字规范化，不修改原文、编码或计算口径。原书表 9 起始页 343，具体编码查看原件并与正式标准核验。

| 表 9 序号 | 病种（术种） | 原书名称（有规范化差异时） | 来源 |
| --- | --- | --- | --- |
| 1 | 急性心肌梗死(ST段抬高型，首次住院) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 2 | 心力衰竭 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 3 | 冠状动脉旁路移植术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 4 | 房颤 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 5 | 主动脉瓣置换术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 6 | 二尖瓣置换术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 7 | 房间隔缺损手术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 8 | 室间隔缺损手术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 9 | 脑梗死(首次住院) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 10 | 短暂性脑缺血发作 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 11 | 脑出血 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 12 | 脑膜瘤(初发，手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 13 | 胶质瘤(初发，手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 14 | 垂体腺瘤(初发，手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 15 | 急性动脉瘤性蛛网膜下腔出血(初发，手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 16 | 惊厥性癫痫持续状态 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 17 | 帕金森病 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 18 | 社区获得性肺炎(成人，首次住院) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 19 | 社区获得性肺炎(儿童.首次住院) | 杜区获得性肺炎(儿童.首次住院) | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 20 | 慢性阻塞性肺疾病(急性发作，住院) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 21 | 哮喘(成人，急性发作，住院) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 22 | 哮喘(儿童，住院) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 23 | 髋关节置换术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 24 | 膝关节置换术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 25 | 发育性髋关节发育不良(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 26 | 剖宫产 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 27 | 异位妊娠(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 28 | 子宫肌瘤(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 29 | 肺癌(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 30 | 甲状腺癌(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 31 | 乳腺癌(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 32 | 胃癌(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 33 | 结肠癌(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 34 | 宫颈癌(手术治疗) | 官颈癌(手术治疗) | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 35 | 糖尿病肾病 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 36 | 终末期肾病血液透析 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 37 | 终末期肾病腹膜透析 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 38 | 舌鳞状细胞癌(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 39 | 腮腺肿瘤(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 40 | 口腔种植术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 41 | 原发性急性闭角型青光眼(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 42 | 复杂性视网膜脱离(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 43 | 围手术期预防感染 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 44 | 围手术期预防深静脉血栓栓塞 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 45 | 住院精神疾病 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 46 | 中高危风险患者预防静脉血栓栓塞症 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 47 | 感染性休克早期治疗 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 48 | 儿童急性淋巴细胞白血病(初始诱导化疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 49 | 儿童急性早幼粒细胞白血病(初始化疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 50 | 甲状腺结节(手术治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 51 | HBV感染分娩母婴阻断 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 52 | 急性肺血栓栓塞症 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 53 | 主动脉腔内修复术 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 54 | 急性呼吸窘迫综合征 | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |
| 55 | 急性重症胰腺炎(初始治疗) | — | [表 9](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-4-section-2) |

## 7. 第五章 重点医疗技术临床应用质量控制指标

### 7.1 国家限制类医疗技术（指南 12 项）

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 异基因造血干细胞移植技术 | medical-technology | [(一)异基因造血干细胞移植技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 348 | 异基因造血干细胞移植技术 | 10 | 37 |
| 同种胰岛移植技术 | medical-technology | [(二)同种胰岛移植技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 352 | 同种胰岛移植技术 | — | 46 |
| 同种异体运动系统结构性组织移植技术 | medical-technology | [(三)同种异体运动系统结构性组织移植技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 354 | 同种异体运动系统结构性组织移植技术 | — | 49 |
| 同种异体角膜移植技术 | medical-technology | [(四)同种异体角膜移植技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 357 | 同种异体角膜移植技术 | — | 47 |
| 性别重置技术 | medical-technology | [(五)性别重置技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 361 | 性别重置技术 | — | 51 |
| 质子和重离子加速器放射治疗技术 | medical-technology | [(六)质子和重离子加速器放射治疗技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 365 | — | — | — |
| 放射性粒子植入治疗技术 | medical-technology | [(七)放射性粒子植入治疗技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 368 | 放射性粒子植入治疗技术 | 21 | 36 |
| 肿瘤消融治疗技术 | medical-technology | [(八)肿瘤消融治疗临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 375 | 肿瘤消融治疗技术 | 12 | 35 |
| 心室辅助技术 | medical-technology | [(九)心室辅助技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 379 | 心室辅助技术 | — | 50 |
| 人工智能辅助治疗技术 | medical-technology | [(十)人工智能辅助治疗技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 386 | 人工智能辅助治疗技术 | 11 | 33 |
| 体外膜肺氧合技术 | medical-technology | [(十一)体外膜肺氧合(ECMO)技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 389 | 体外膜肺氧合技术 | 15 | 38 |
| 自体器官移植技术 | medical-technology | [(十二)自体器官移植技术临床应用质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-1) | 394 | 自体器官移植技术 | — | 53 |

### 7.2 人体器官捐献、获取与移植技术（指南 7 项）

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 潜在器官捐献者报送人数与院内死亡人数比 | medical-technology | [(一)向人体器官获取组织报送的潜在器官捐献者人数与院内死亡人数比](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 401 | — | — | — |
| 实现器官捐献人数与院内死亡人数比 | medical-technology | [(二)实现器官捐献的人数与院内死亡人数比](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 401 | — | — | — |
| 人体器官获取组织质量控制 | medical-technology | [(三)人体器官获取组织质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 401 | — | — | — |
| 肝脏移植技术 | medical-technology | [(四)肝脏移植技术医疗质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 405 | — | — | — |
| 肾脏移植技术 | medical-technology | [(五)肾脏移植技术医疗质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 416 | — | — | — |
| 心脏移植技术 | medical-technology | [(六)心脏移植技术医疗质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 420 | — | — | — |
| 肺脏移植技术 | medical-technology | [(七)肺脏移植技术医疗质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 424 | — | — | — |

原协作表将人体器官捐献获取与移植技术合并为一个专题，20 个历史复合指标不能分配到上述七项，保留原记录如下，不重复计算。

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 人体器官捐献获取与移植技术 | medical-technology | [第二节整体（协作表汇总项）](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-2) | 401 | 人体器官捐献获取与移植技术 | 20 | 34 |

### 7.3 其他重点医疗技术（指南 1 项）

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 消化内镜 | medical-technology | [消化内镜诊疗技术医疗质量控制指标](../../01-policies/quality-indicators/national/%E4%B8%89%E7%BA%A7%E5%8C%BB%E9%99%A2%E8%AF%84%E5%AE%A1%E6%A0%87%E5%87%86%EF%BC%882025%E7%89%88%EF%BC%89%E6%95%B0%E6%8D%AE%E6%8C%87%E6%A0%87%E9%87%87%E9%9B%86%E4%B8%8E%E8%AF%84%E4%BB%B7%E6%8C%87%E5%8D%97_%E5%90%88%E5%B9%B6%E7%89%88_.md#guide-chapter-5-section-3) | 429 | 消化内镜 | 22 | 39 |

### 7.4 协作表额外技术专题（指南第五章未单列）

以下为原 Excel 中的专题线索，不认定其属于指南的国家限制类医疗技术。

| 专题 | 业务领域 | 指南对应条目 / 版本 | 原书页码 | 协作表原名称 | 协作表复合指标数 | 协作表行号 |
| --- | --- | --- | --- | --- | --- | --- |
| 口腔颌面部肿瘤颌颈联合根治技术 | medical-technology | —（指南第五章未单列） | — | 口腔颌面部肿瘤颌颈联合根治技术 | — | 43 |
| 颅颌面畸形颅面外科矫治技术 | medical-technology | —（指南第五章未单列） | — | 颅颌面畸形颅面外科矫治技术 | — | 44 |
| 人工智能辅助诊断技术 | medical-technology | —（指南第五章未单列） | — | 人工智能辅助诊断技术 | — | 45 |
| 同种异体皮肤移植技术 | medical-technology | —（指南第五章未单列） | — | 同种异体皮肤移植技术 | — | 48 |
| 肿瘤深部热疗和全身热疗技术 | medical-technology | —（指南第五章未单列） | — | 肿瘤深部热疗和全身热疗技术 | — | 52 |

## 8. 维护规则

新增或调整专题时，以已确认政策、指南与真实业务资产为依据，登记业务领域、名称、来源和版本；不同来源的数量单列，不覆盖历史数据。政策差异、适用版本、指标计算语义及审批由对应专业资产维护。年度目标为应用关系；不因 Catalog 新增条目就创建空目录或宣称已研发完成。地方、NCIS、医院来源的完整性在后续结合其实际政策和业务资产补充。

[质量指标总览](README.md) · [质量指标目录设计](../../00-docs/design/10-quality-indicator-directory-design.md)
