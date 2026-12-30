# BI Development 设计

## 1. 研发对象与职责

BI 研发将已确认的业务定义、数据模型及技术口径转化为可正确计算、分析及展示的配置和工程资产。以专业对象而非微服务为边界。沿用现有 [Data Engineer 专业责任](../05-roles-and-collaboration.md#23-数据开发data-engineer)，无需因此新设 Agent。实际任务可按专业范围使用 `df-etl-development` 和 `bi-development`。

| 对象 | 研发能力 | 主要服务 |
| --- | --- | --- |
| Caliber | 公共口径、统计条件、计算规则、SQL | Metric |
| Processing | DWD/DWS/ADS/DIM 加工节点、依赖及调试 | Metric |
| Metric | 原子/复合指标、维度、下钻及指标计算 | Metric |
| Data Model | 数据模型、参数及数据绑定 | Server |
| Calculation | 试算、模型计算、分子分母明细 | Metric / Server |
| Canvas / Component / Page | 画布、组件、过滤器、页面、联动 | Server |

Agent 负责专业决策、业务规则应用、实现和验收；Skill 提供可复用方法，API Service 提供原生调用方法，CLI/DB/原生平台承担确定性执行及事实获取。产品归属不等于业务资产归属；工程资产的实际归属与唯一维护入口统一依据 [04 数据研发工程化](../04-data-engineering.md#42-bi-原生研发反馈)，本 Skill 不另行定义目录规则。

专业对象按实际对象身份及影响范围区分。画布组件实例与公共/个人组件定义不是同一保存对象；实际页面读取中的画布 config 包含组件配置，DvGraphsChart 则声明归属、版本等定义字段。相关原生保存行为须按契约及实测核实，专业方法见 [组件研发](../../../.agents/skills/bi-development/references/component.md)。

## 2. 研发反馈闭环

沿用 [数据研发工程化](../04-data-engineering.md#42-bi-原生研发反馈) 的真实平台反馈，不引入独立编译器、DSL、强制编排或新浏览器 Skill。

| 阶段 | 实际工作 |
| --- | --- |
| Inspect | 定位对象、当前配置及依赖，核对任务语义、已有可复用资产 |
| Prepare | 明确变更范围、依赖、实际环境、数据粒度、基线和预期 |
| Edit | 按实际原生 DTO 或原生配置编辑，保留未涉及字段、类型及关联 |
| Validate | 检查、保存、原生回读；核对身份、引用、字段和并发差异 |
| Test | 实际计算、独立验数、适用的展示与交互验证 |
| Diagnose | 区分口径、数据、计算、关联、绑定及展示问题；修复后复验 |
| Build | 按需回读/导出已验证实际配置，形成可追溯工程资产 |

只读查询或局部配置变更按任务范围执行，不强制走完整流程。

### 2.1 分层验证

| 层次 | 证据 |
| --- | --- |
| L1 配置 | 保存后的对象身份、实际字段与关联 |
| L2 计算/运行 | BI 真实计算、参数、运行实例（异步时）及终态 |
| L3 数据 | 独立 SQL、可信基线或业务样本，对照 Expected vs Actual，必要时核对分子分母、粒度、维度、时间 |
| L4 展示/交互 | 实际页面渲染，过滤联动、下钻、绑定、单位格式 |

修改名称一般只需 L1；公式/口径、加工逻辑变更需 L1 + L2 + L3；布局需 L1 + L4；计算绑定及完整应用按影响覆盖四层。原生 API 返回配置或计算正确不能替代实际浏览器展示。试算按实际任务范围选择当前数据校验或重新抽取并校验，使用真实 runId 关联结果；具体目标、范围、执行模式及实例验证见 [指标研发](../../../.agents/skills/bi-development/references/metric.md)。

## 3. 原生工程资产

优先评估产品原生 DTO 与原生导出包（JSON/SQL/资源）。Swagger 可见 IndicatorInfoNewReq、PublicCaliberReq、DvDataModel、DvScreenSaveDto、DvGraphsChart、DvPageConfigSaveReq 等；查询 DTO、保存 DTO 与原生导出包各自遵循实际产品契约；保存 DTO 不等于完整可迁移资产。已有指标详情采集包含 caliberDefineList[].caliberDetailList，而 IndicatorInfoNewReq 保存请求包含 detailList，需通过实际保存与回读验证其字段映射，不直接重放读取响应或擅自转换 JSON 字符串。

- 先采集原生导出包及必要对象，核实依赖、资源、ID/环境绑定、真实导入及配置回读。
- 若包内可读结构允许直接编辑及可逆打包，按其原生文件结构版本化；若原生 DTO 可作为完整保存、回读及恢复的实际输入，则维护 Native DTO。仅保留一个工程维护入口，未经验证不定型资产格式。
- Build 从已满足必要验证的实际对象回读/导出；记录真实配置与版本证据。采集、导出或 HTTP 成功不能证明研发验收通过，未验证的产物仅作为候选基线或暂存资产。
- 实际工程目录按资产语义组织，不为了 BI 与 DF 形式一致预建目录或强行拆分原生包。

## 4. 最小研发验证计划

依赖 [bi-api-service](bi-api-service.md) 的本次目标服务和实际接口验证。研发闭环与跨环境复用闭环分别验收，互不构成不必要的前置门禁。

1. DEV 研发：选择已存在、获准且影响范围明确的隔离指标；查询指标、口径、必要依赖，依据实际保存契约定向修改并回读。
2. 执行必要计算并对照独立预期，按需修复复验；通过后 Build、Review / Commit，核对已验证的实际配置及工程产物。
3. 跨环境复用：独立选择 UAT 稳定指标，只读采集原生包及必要依赖，部署到获准 DEV，验证实际身份、依赖、回读及计算结果。仅证明读取或导出成功不等于可部署。
4. 画布、ODR BI 加工与 DF 调度按实际任务分别开展相应闭环，不提前建设统一转换或编排框架。

当前已实现完整两层结构的 [Skill 执行定义](../../../.agents/skills/bi-development/SKILL.md)、13 篇 `$WORK` 级端到端场景 SOP（`references/workflows/`）、[公共属性与字典绑定](../../../.agents/skills/bi-development/references/attribute-binding.md) 与 7 篇对象研发参考（并同步至 `.claude/skills/bi-development/`，全部接口路径与相对链接均已核验通过）；已完成 **P1/P2 全量只读溯源与属性绑定（含 8 项字典方向核实、公共口径 `getDetail`+`previewSql`、下钻/维度表、画布/组件/页面配置查询）、P3 原子/派生/复合三类临时草稿指标两段保存与既有口径明细修改/清理回读、P4 同步只读计算与 P5 指标/画布 ZIP 导出** 真机验收（`deliverGuide/trial-runs` 因 `16002` 目标库缺表报 `SQLGrammarException` 阻塞）。跨环境可移植导入（P5）、画布保存（P6）与加工/DF 调度闭环（P7）待按实际任务授权验证。不扩展至政策审批、模型审批、生产发布、实施回流编排或通用研发框架。
