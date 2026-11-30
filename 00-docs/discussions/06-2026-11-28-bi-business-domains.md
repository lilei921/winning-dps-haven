# BI 三个业务板块及资产组织

> 2026-11-28 · Exploration / Brainstorming。用户明确 BI 包括三个部分：运营决策、质量指标、公立医院绩效考核。三大板块为已明确的业务范围；以下英文命名、资产目录及复用方式为设计建议，尚未定稿。

## 业务板块

| 业务板块 | 英文命名候选 | 定位 |
| --- | --- | --- |
| 运营决策 | operations | 医院运营管理、资源配置及经营决策支持 |
| 质量指标 | quality-indicators | 医疗质量管理、质量控制指标及持续改进 |
| 公立医院绩效考核 | performance-assessment | 公立医院绩效考核指标、数据采集与分析 |

三个板块共用 HDW、ODR（DWS、ADS、DIM）及 ETL 资产；指标技术口径、画布、页面属于共用技术资产类型。BI 三个业务板块不等于三个独立运行平台。医院评审等政策专题按实际业务归属管理，不擅自设立第四板块。其他非 BI 数据应用仍由 07-use-cases/ 沉淀。

```mermaid
flowchart TD
  subgraph M["共享数据资产"]
    H["HDW 医院数据中心"]
    O["ODR 临床数据仓库：DWS / ADS / DIM"]
  end
  E["ETL / DF 加工资产"] -.支撑.-> M
  M --> A["运营决策"]
  M --> Q["质量指标"]
  M --> P["公立医院绩效考核"]
  subgraph B["06-bi：三个业务板块"]
    A
    Q
    P
    T["共享技术能力：指标口径 / 画布 / 页面"]
    A --- T
    Q --- T
    P --- T
  end
  B --> V["医院管理与决策支持"]
  M --> U["07-use-cases：其他数据应用场景"]
  U --> W["实际业务价值"]
```

逻辑消费关系示意，不限定实际加工链路。

## 目录组织候选

```text
06-bi/
├── operations/
│   ├── metrics/
│   ├── canvases/
│   └── pages/
├── quality-indicators/
│   ├── metrics/
│   ├── canvases/
│   └── pages/
└── performance-assessment/
    ├── metrics/
    ├── canvases/
    └── pages/
```

推荐 Domain First，以业务板块作为二级目录，在各板块内按 metrics/、canvases/、pages/ 组织实际资产。便于按业务板块检索、维护、选择发布范围、实施及回流。不要求各板块独立发版；实际发版节奏沿既有安排。旧的技术类型优先方案（06-bi/metrics/、canvases/、pages/，内部再分板块）仍可作为备选；在真实资产落地时核实两种方式的维护与检索成本。

跨板块共用的业务定义由 02-indicators/ 维护，标准模型由 04-models/ 维护，加工实现由 05-etl/ 维护，BI 技术定义在 06-bi/ 保留唯一维护位置。通过稳定标识、路径及必要版本引用复用；同名指标语义不同则由产品确认差异，不强行合并。暂不新增 shared/、Registry 或复制全量资产。01-policies、02-indicators、05-etl 是否需要相同业务分类，取决于各自真实资产粒度，暂不强制镜像 BI 目录。

## 待确认

英文目录名称、三板块内部实际资产粒度、跨板块复用方式、政策及指标归属、具体发版范围和产品现有配置结构。只更新讨论方案，不创建空目录或调整产品运行实现。
