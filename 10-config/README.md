# 机构与环境上下文

## 定位与目录

按机构聚合上下文，研发机构与医院现场平级。DEV、UAT、PROD 是环境用途，不是机构分类。

```text
10-config/
├── README.md
├── environment.template.yaml  # 统一 Environment Profile 模板
├── systems.template.md        # 统一业务系统清单模板
├── winning-96/
│   └── dev.yaml             # 现有研发环境
├── winning-150/
│   └── uat.yaml             # 现有测试环境
└── <organization>/            # 其他真实获准机构（逻辑示意）
    ├── systems.md              # 按需维护业务系统清单
    ├── uat.yaml                # 按需维护实际环境
    └── prod.yaml
```

机构目录以明确的机构标识命名；环境文件以机构内环境标识命名，常用环境使用 dev.yaml、uat.yaml、prod.yaml；文件名（不含扩展名）与 Profile 的 id 一致，type 表达实际环境用途。机构标识与环境标识共同定位环境。同一机构可有多个相同用途的环境。只有真实需要时创建机构目录、环境配置或清单，不为假设机构建目录。真实医院配置在获准私有环境维护。

## 资产归属与关联

| 内容 | 唯一维护入口 |
| --- | --- |
| 实际业务系统、厂商、产品、版本、实例、数据提供方式 | System Inventory（systems.md） |
| MCP 工具、数据源配置及资源绑定 | Environment Profile（10-config/<organization>/<environment>.yaml） |
| 通用源模型、业务语义、取数及兼容性知识 | 03-sources |
| 实际连接、认证、权限及运行事实 | 原生平台、获准本地/私有配置 |

### System Inventory

使用 [systems.template.md](systems.template.md)；已有可靠清单可直接引用。使用 [医院系统字典](../03-sources/医院系统字典.md) 的正式系统代码，核实实际系统、厂商、产品、版本、实例、范围、供数方式及依据。供数方式可描述业务库、中间库或接口，不重复维护实际数据源 ID、连接参数。

同一机构的不同环境只有在实际部署事实及适用范围一致时才共享 systems.md；有差异时按需区分适用范围或分别维护清单（例如 systems-uat.md、systems-prod.md），由任务明确引用适用清单。不设计继承和覆盖引擎。现场准备由实施验证角色组织，可由获准 Agent 完成调查；按本次范围检查必要事实，未知不等同未建设或兼容。现场检索、部署及回流的专业准备规则见 [06](../00-docs/design/06-implementation-delivery.md) 和 [07](../00-docs/design/07-asset-feedback-and-reuse.md)。

### Environment Profile

使用统一 [environment.template.yaml](environment.template.yaml)，现有 [winning-96/dev.yaml](winning-96/dev.yaml) 为现有研发环境配置，[winning-150/uat.yaml](winning-150/uat.yaml) 为现有测试环境配置。沿用 mcpServers、dataSources、resources 三层职责：

| 层次 | 职责 |
| --- | --- |
| mcpServers | 原生 MCP 接入配置 |
| dataSources | 数据源定义或获准原生数据源引用 |
| resources | 逻辑资源与实际工具、数据源及必要知识引用的关联 |

多个系统可以共用一个数据源；一个实例需要多个数据源时按实际支持的资源表达或多个逻辑资源映射处理。Profile 不重复登记厂商、产品、版本；机构由目录路径定位，实际资源身份由原生工具核实。已有原生资源清单可引用而非复制。模板注释是结构说明，不是可直接运行的环境配置，不强制引入未经验证的 Schema 或 Runtime 字段。

Markdown 便于维护系统清单，YAML 便于结构化读取环境。若以后需要机器读取清单，可转换为结构化唯一维护入口，不同时人工维护两份同一事实。Source Model 不足时，从适用 Profile 定位获准 Data Source，按 [Source Discovery](../00-docs/design/11-source-system-knowledge.md#源系统探索source-discovery) 探索，通用源模型及语义归 03-sources。

## 任务环境绑定

环境定义、系统事实及本次任务绑定各自维护。任务引用机构、环境及必要清单版本，不复制配置。执行环境（Execution Environment）是 Agent 实际使用的 Workspace、工具及连接；目标环境（Target Environment）是本次选型、部署或回流涉及的机构环境。例如选型目标为医院生产环境，但执行环境可以仅有知识/工程资产访问，不默认连接现场库。

设计研发通过 TFS 任务引用实际环境，例如：

```yaml
organization: winning-96
environment: dev
```

对应 `10-config/winning-96/dev.yaml`。四个场景统一采用 `10-config/<organization>/<environment>.yaml` 定位环境，可引用需求级明确绑定，任务有差异时显式指定；目标环境与执行环境不同时分别明确引用。离线设计可仅明确 Workspace 和必要知识访问。示例是语义表达，不强制新 TFS 字段或 YAML 协议。

任务启动机制优先使用已授权原生配置准备实际连接、工具及 Workspace；环境责任人维护 Profile，Agent 按 [05 Entry Gate](../00-docs/design/05-roles-and-collaboration.md#82-entry-gate准入门禁) 核实专业准备及资源身份。绑定无法解析、有冲突、工具不可用或权限不足时，不猜测或自动切换环境；反馈受影响条件。Profile 本身不授予权限。固定已配置环境也可承接，不预设 Runtime 动态加载能力。

## 安全与实施边界

真实医院清单、可识别部署信息、网络地址、账号、凭据及患者明细在获准私有环境或原生系统维护；连接权限与认证由实际工具控制。共享仓库仅维护非敏感模板、示意及获准配置引用。系统变化时更新获准记录，核实受影响资产，已完成任务保留当时的清单引用和证据。现有环境的连接资源由环境责任人核实及维护；不建设环境注册中心、配置管理平台或配置代理。
