# 技能资产目录（09-agent-assets/skills）

本目录组织 Haven 面向 Agent 的专业 Skill 工程资产及使用入口，按独立专业职责组织。Skill 提供可复用的场景化执行方法，引用专业知识与原生工具，不重复维护业务标准或平台执行能力。

## 当前 Skill 资产

| Skill | 职责 | 状态 |
| --- | --- | --- |
| [policy-pdf-parser](policy-pdf-parser/SKILL.md) | 大型政策专题拆分、忠实转换、原文定位、7 列提取、指标级解读与差异 | 候选 Skill，已有 SKILL.md，待真实任务验证 |
| [df-api-service](../../.agents/skills/df-api-service/SKILL.md) | 基于 OpenAPI 和 Restish 的 DF 通用 API 调用方法、认证、机构上下文和原生结果 | Restish 唯一 Runtime 已切换；真实环境验收待完成 |
| [df-etl-development](../../.agents/skills/df-etl-development/SKILL.md) | 基于 DF 原生能力的 ETL 创建、复用、修改、校验、调试、诊断及构建 | SKILL.md 与本地对象研发 references 已实现并分发，真实研发闭环及 Multica 验收待完成 |
| [df-log-diagnosis](../../.agents/skills/df-log-diagnosis/SKILL.md) | 基于 df-api-service 的 DF 调度中心与单作业只读报错日志巡检、强制机构确认、时间窗查询、实时流下钻、异常脱敏提取与配置快照联动分析 | SKILL.md、报错对照表与只读脚本已实现并分发至 `.agents/skills/` 与 `.claude/skills/`，已在卫宁集团 / 2604-winex 真机验证 |
| [bi-api-service](../../.agents/skills/bi-api-service/SKILL.md) | BI Metric / Server 原生契约发现、认证及 Restish 调用方法 | 契约派生一致性通过，源路径参数异常已报告；真实 Restish、认证及路由待验收 |
| [bi-development](../../.agents/skills/bi-development/SKILL.md) | BI 口径、加工、指标、模型、画布、组件及页面研发与验证 | SKILL.md 与对象研发 references 已实现；真实研发闭环待验证 |

## 历史参考

原有 1–7 号 Skill 及发布包已迁至 [历史 Skill 参考资料](../../00-docs/references/skills/)，统一纳入 [参考资料使用与修改约束](../../00-docs/references/README.md)。仅供阅读、对照及复用方法，不作为当前 Skill 清单或默认编排。

## 使用与维护

- 按专业职责创建 Skill，优先使用产品原生能力；按需引用相关知识、工程规范和环境配置。
- DF 与 BI Skill 的可执行定义以 `.agents/skills/` 为维护入口，`.claude/skills/` 保持同内容分发。其他候选 Skill 的执行定义可就近维护；正式设计统一见 [Skill 专项设计](../../00-docs/design/skills/)。待实现的设计不视为可执行 Skill。
- 仓库内的 Skill 不等于已安装、已发布或已验证；按实际环境验证后再决定安装和发布。
- 不提交真实凭据、患者明细或运行环境敏感配置。
