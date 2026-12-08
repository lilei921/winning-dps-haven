# 原始聊天 18 · DF、BI 核心支撑平台知识目录

2026-12-01。保存可见讨论原话，界面图示转换为等价 Mermaid；不包含内部工具调用。原始路径按讨论当时状态保留。

## 用户

df 和 bi是很重要的支撑和基础平台，`08-knowledge/df/`  `08-knowledge/bi/` ，这样设计目录是不是合理些

## 助手

我更倾向于你的新方案。**DF、BI 不仅是普通的技术知识分类，而是整个 Reef 数据工程体系的核心支撑平台，值得在 `08-knowledge/` 下拥有独立的一级子目录。**

之前将 DF、BI 归入 `technical/`，主要是从知识属性出发；现在从整个 Reef 的架构定位来看，直接按产品组织更合理。

## 一、建议调整后的目录

```text
08-knowledge/
├── README.md
├── df/                         # DF 产品知识
│   ├── README.md
│   ├── references/
│   ├── models/
│   ├── api/
│   ├── mcp/
│   └── configuration-schema.md
├── bi/                         # BI 产品知识
│   ├── README.md
│   ├── references/
│   ├── models/
│   ├── api/
│   └── mcp/
├── technical/                  # 跨产品通用技术知识
│   └── etl/
│       ├── README.md
│       └── hdw.md
├── business/
├── references/
├── implementations/
└── troubleshooting/
```

## 二、为什么这样更加合理？

| 对比维度 | `technical/df/` | `08-knowledge/df/` |
|---|---|---|
| 组织视角 | 知识属性 | 核心产品领域 |
| 产品定位 | 普通技术知识分类 | 基础支撑平台 |
| 知识范围 | 偏向技术实现 | 产品功能、模型、接口、操作及研发知识 |
| 目录层级 | 较深 | 更简洁 |
| Agent 检索 | 先定位技术领域 | 直接定位目标产品 |
| 后续扩展 | 一般 | 更适合形成完整产品知识库 |

DF、BI 产品知识未来不一定全部属于技术知识，还可能涉及产品功能、使用规范、产品版本差异、部署机制等内容。因此，`technical` 作为它们的父目录，反而有一定的语义局限。

## 三、从整体架构理解 DF、BI 的定位

```mermaid
flowchart TD
    B["业务需求与数据知识：政策 / 指标 / 源系统 / 数据模型"] --> E
    B --> I
    subgraph A["数据工程资产"]
        E["05-etl：作业 · 加工 · 调度"]
        I["06-bi：指标 · 画布 · 页面"]
    end
    subgraph P["核心支撑平台知识"]
        D["DF：Models · API · MCP / 08-knowledge/df/"]
        Q["BI：Models · API · MCP / 08-knowledge/bi/"]
    end
    D -->|平台支撑| E
    Q -->|平台支撑| I
```

从这个视角来看，DF 和 BI 是数据产品研发的基础设施，而 `05-etl` 和 `06-bi` 是依托这些基础设施形成的工程资产。

## 四、`technical/` 是否还有保留的必要？

有必要，但需要收敛其职责，定位为**不依赖具体产品的通用技术知识**。

| 目录 | 核心职责 |
|---|---|
| `08-knowledge/df/` | DF 产品专有知识 |
| `08-knowledge/bi/` | BI 产品专有知识 |
| `08-knowledge/technical/` | 通用数据工程方法及技术规范 |
| `08-knowledge/business/` | 跨业务领域的通用业务知识 |
| `08-knowledge/references/` | 跨领域参考资料 |
| `08-knowledge/implementations/` | 可复用的实施案例 |
| `08-knowledge/troubleshooting/` | 可复用的故障诊断经验 |

例如，增量抽取、数据一致性校验、数据粒度控制等知识，并不专属于 DF 产品，因此仍然适合保存在 `technical/`。

而 DF 如何配置增量抽取任务，则属于 `df/` 下的产品知识。

## 五、建议实施范围

按照 KISS、YAGNI 原则，本次只需要：

- 将 `08-knowledge/technical/df/` 移动至 `08-knowledge/df/`。
- 将 `08-knowledge/technical/bi/` 移动至 `08-knowledge/bi/`。
- 增加 `08-knowledge/README.md` 作为统一知识导航。
- 同步更新设计文档、研发入口及相关文件引用。
- 保留历史讨论和原始聊天中的原有路径，不修改历史记录。

不需要增加 `platforms/` 等中间目录，也不需要重新组织其他知识资产。

**最终采用产品领域优先、通用知识分类辅助的组织方式。** 这既体现了 DF、BI 在 Reef 中的重要地位，也延续了之前确认的 Domain Ownership / Context Locality 原则。

本轮尚未修改仓库。

## 用户

可以，修改方案并记录讨论过程
