# 汇报与讲解材料

用于领导汇报、团队介绍及交流，不是正式工程规范。权威设计见 [design](../design/)，原始讨论见 [transcripts](../discussions/transcripts/)。

现行专项设计入口：[02 总体架构](../design/02-workspace-architecture.md)、[04 数据研发工程化](../design/04-data-engineering.md)、[06 实施可信业务交付](../design/06-implementation-delivery.md)、[07 可复用知识与工程增量回流](../design/07-asset-feedback-and-reuse.md)。汇报材料中的固定 Commit 证据链接保持原样，用于追溯当时的设计基线；现行规则以上述正式设计为准。

现有汇报母版及 HTML 是下述固定 Commit 的历史汇报视图，尚未按现行六大建设目标（AI-Native 化、知识资产化、研发工程化、协作专业化、交付可信化、回流持续化）重新编排；新汇报以现行 02 为准。

## Haven 建设方案与实践规划（2026-12-08）

| 文件 | 用途 |
|---|---|
| [presentation-plan.md](haven-overview/presentation-plan.md) | 汇报规划、受众、章节及实施说明 |
| [overview.md](haven-overview/overview.md) | 统一内容母版、来源与讲解依据 |
| [leadership.html](haven-overview/leadership.html) | 领导汇报版，24 页，约 20–30 分钟 |
| [team.html](haven-overview/team.html) | 团队内部讲解版，52 页，约 60–90 分钟 |

将两个 HTML 下载或随仓库检出至同一目录，用浏览器直接打开。GitHub 文件页可能仅显示源码；本地 HTML 支持离线阅读、目录、上一页/下一页、方向键、演示模式、打印全部页及展开讲解备注。HTML 内部的 GitHub 证据链接需联网访问。

设计基线：[`977f10f081cb47d8a7d4708df881d729c145abd8`](https://github.com/lilei921/winning-dps-haven/commit/977f10f081cb47d8a7d4708df881d729c145abd8)。状态：设计与验证，非生产发布。开场新增 AI-Native 定义、转型必要性、DF/BI/知识图谱产品级演进及 Haven 体系级转型，团队版展开六项能力要求；保留 Agent 平台整合、研发反馈及研发度量，完整闭环仍待实证。已同步 02 总体架构的九章结构、跨域机制、知识工程闭环、三个流程层次及架构验证路线。所有真实证据、审批与运行情况以 TFS、Git、DF/BI/DB 各权威来源为准；虚构检出表不代表真实医院数据。
