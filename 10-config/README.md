# 现场与环境上下文

## 定位与目录

按实际使用场景聚合上下文，而非按文件格式划分目录。

```text
10-config/
├── README.md
├── env/                         # 非现场专属通用环境
│   └── dev-96.yaml              # 现有配置
└── sites/                       # Site Context
    ├── README.md
    ├── systems.template.md
    └── <site-id>/               # 逻辑示意，真实现场在获准私有环境
        ├── systems.md
        ├── prod.yaml
        └── uat.yaml
```

env 组织通用 DEV、UAT 等环境；sites 按现场聚合部署事实与该现场专属执行配置。现场 Profile 不再放入全局 env 或单独建立现场 env 子目录；只有实际需要时创建文件。不同环境部署事实及适用范围一致时共享清单，不同时按需区分。公共仓库只提供非敏感模板、示意及获准公开引用，不创建假设现场目录。

## 资产归属与关联

| 内容 | 唯一维护入口 |
| --- | --- |
| 现场业务系统、厂商、产品、实际版本、实例、数据提供方式 | Site System Inventory（systems.md） |
| MCP 工具、数据源配置及资源绑定 | Environment Profile（YAML；通用 env/ 或现场 sites/<site-id>/） |
| 通用源模型、业务语义、取数及兼容性知识 | 03-sources |
| 实际连接、认证、权限及运行事实 | 原生平台、获准本地/私有配置 |

Environment Profile 沿用现有 dev-96.yaml 的 mcpServers、dataSources、resources 三层职责；resources 关联业务系统实例与实际数据源及工具，一个资源可按实际需要关联多个数据源，多个系统可共用一个数据源。现场清单不重复维护实际数据源 ID、连接参数；Profile 不重复登记厂商、产品、版本。现有原生资源清单可引用而非复制。

Markdown 便于 Human/Agent 维护现场清单，YAML 便于执行环境结构化读取。若以后确需机器读取清单，可转换为结构化唯一维护入口，不同时人工维护两份同一事实。关联示例见 [sites](sites/README.md)，现场清单契约见 [实施可信业务交付 · 现场业务系统清单](../00-docs/design/06-implementation-delivery.md#42-现场业务系统清单site-system-inventory)。Source Model 不足时，通过 [业务源系统知识入口](../03-sources/README.md) 获取 Source Discovery 专业规则。

## 任务环境绑定

环境定义、现场事实及本次任务绑定各自维护：Profile 描述工具与资源，Site System Inventory 描述实际现场系统，本次任务引用所需环境与输入，不复制配置。执行环境（Execution Environment）是 Agent 实际使用的 Workspace、工具及连接；目标环境（Target Environment）是本次选型、部署或回流涉及的现场。两者按实际需要区分，例如选型目标为医院生产环境，但执行环境可以仅有知识/工程资产访问。

设计研发通过 TFS 任务引用实际环境（例如 `environment: dev-96` 对应 `env/dev-96.yaml`），可引用需求级明确绑定，任务有差异时显式指定。现场检索、部署、回流通过明确任务引用现场标识、适用现场清单及必要 Profile；检索不默认连接现场库。离线设计可仅明确 Workspace 和必要知识访问。例子是语义示意，不强制新 TFS 字段或 YAML 协议。

任务启动机制优先使用已授权原生配置准备实际连接、工具及 Workspace；环境责任人维护 Profile，Agent 按 [05 Entry Gate](../00-docs/design/05-roles-and-collaboration.md#82-entry-gate准入门禁) 核实专业准备及资源身份。明确绑定无法解析、有冲突、工具不可用或权限不足时，不猜测或自动切换环境；反馈受影响条件。Profile 本身不授予权限。不预设 Runtime 动态加载能力，固定已配置环境也可承接。

## 安全与实施边界

真实现场清单、可识别部署信息、网络地址、账号、凭据和患者明细在获准私有环境或原生系统维护；连接权限与认证由实际工具控制。Profile 的示例引用不赋予权限，不代表已支持自动切换或解析；不建设配置管理平台。现有 dev-96.yaml 保持原样，本次不迁移实际连接资源。
