# 现场业务系统清单

Site System Inventory 是实施选型的输入，记录实际部署事实，不是通用源模型或连接配置。字段、核实状态、生命周期及选型契约见 [13 实施验证工作流程](../../00-docs/design/13-implementation-validation-workflow.md#31-现场业务系统清单site-system-inventory)。

使用 [systems.template.md](systems.template.md) 作为 Markdown 清单模板。在获准的私有现场记录中按实际范围维护，逻辑路径为 sites/<site-id>/systems.md；已有可靠清单可直接引用，不重复建立。使用 [医院系统字典](../../03-sources/医院系统字典.md) 的正式系统代码，源产品、兼容族及取数知识引用 03-sources。未映射系统保留实际名称并待确认。

实施验证角色负责组织核实和更新，现场责任方确认事实，数据开发核实兼容性。每次选型在 TFS 引用当时的清单版本或核实记录，实际系统变化后复核受影响 Job/Task。

公共仓库仅维护模板和虚构示例，不在本目录提交真实现场清单、医院可识别信息、网络地址、连接凭据、敏感证据或患者数据。不为假设现场建立目录；现阶段不建设现场资产数据库或统一 Schema。
