# 现场与环境上下文

| 逻辑位置 | 作用 |
| --- | --- |
| [sites/](sites/README.md) | Site System Inventory 模板，描述现场实际业务系统、厂商、产品、版本及核实依据，用于选型 |
| [env/](env/) | Environment Profile，描述实际执行环境与获准资源引用，用于查询、调试和验证 |

环境配置按需引用适用清单及系统实例，不重复登记厂商、产品和版本。实际环境、连接、认证和权限仍由原生平台管理；不因模板存在就视为工具能力已验证。

当前公共仓库只新增非敏感清单模板及说明，真实医院部署清单、可识别信息、敏感连接和凭据、患者明细留在获准私有环境。已有环境资产保留原样，本次不修改连接配置。详见 [02 工作空间架构](../00-docs/design/02-workspace-architecture.md)、[13 实施验证工作流程](../00-docs/design/13-implementation-validation-workflow.md)。
