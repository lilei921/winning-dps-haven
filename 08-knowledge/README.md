# Haven 知识导航

面向 Human 与 Agent，以产品领域优先、通用知识分类辅助的方式组织知识。按当前任务选择必要上下文，不要求全量加载。

| 知识领域 | 入口与职责 |
| --- | --- |
| DF 核心支撑平台 | [df/](df/README.md)：产品功能、内部模型、API、MCP、配置、操作、版本差异及部署机制 |
| BI 核心支撑平台 | [bi/](bi/README.md)：产品功能、内部模型、API、MCP、配置、操作、版本差异及部署机制 |
| WxP 元数据平台 | [wxp-mcp/](wxp-mcp/README.md)：wxp-mcp 菜单/画布/实体/血缘查询逻辑、工具速查与模型目录设计 |
| 通用技术 | [technical/](technical/README.md)：跨产品数据工程方法及规范；[ETL 场景知识](technical/etl/README.md) |
| 通用业务 | [business/](business/)：跨业务领域的通用业务知识 |
| 参考资料 | [references/](references/)：跨领域原始参考资料 |
| 实施案例 | [implementations/](implementations/)：可复用实施经验 |
| 故障诊断 | [troubleshooting/](troubleshooting/)：可复用诊断经验 |

具体工程实现及独有知识仍随 [ETL](../05-etl/README.md)、[BI](../06-bi/README.md) 资产维护；源系统、目标模型与业务定义分别见 [03-sources](../03-sources/)、[04-models](../04-models/)、[02-indicators](../02-indicators/)；研发方法与接入资产见 [09-agent-assets](../09-agent-assets/)。

知识记录至少说明适用范围、依据、规则及未核实事项（按需补充验证证据）。已有配置、源代码或知识引用能表达的内容不重复抄写；讨论记录不作为产品契约。详见 [总体架构](../00-docs/design/02-workspace-architecture.md)；DF / BI 原生能力与待验证目标见 [平台能力设计](../00-docs/design/03-platform-capabilities.md)。
