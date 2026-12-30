---
name: bi-development
description: 面向数据研发 Agent，使用 bi-api-service 开展 BI 公共口径、加工配置、指标、数据模型、画布、组件和页面的查询、研发、计算验证、诊断及原生资产构建。
---

# BI 研发

依据已确认业务规则、数仓模型及真实平台反馈开展 BI 研发。Agent 决定专业语义、实现方案与验收结论；本 Skill 提供可复用的端到端 SOP 与对象参考；所有 BI API 发现、会话隔离与原生字节调用统一由 `bi-api-service`（`bi-catalog.mjs` / `bi-auth.mjs` / `bi-call.mjs`）承担。确定性检查、原生计算、独立验数及 Git 交付优先使用已有工具。

## 1. Context

按任务类型分两层按需加载本地参考（链接相对于本 Skill 安装目录）：

- **BI 研发全闭环多步操作（优先直接按 SOP 执行）**：每篇均含 `$BI_SESSION` / `$WORK` 可直接执行的命令、最小 JSON 骨架、真机坑点与检查点：

| 阶段 | 操作场景 | 端到端 SOP |
| --- | --- | --- |
| **查看与溯源** | 指标/口径依赖展开、菜单 → 报表 → 过滤器 → 画布 → 数据模型全链路只读溯源 | [只读溯源与依赖展开](references/workflows/inspect-and-trace.md) |
| **指标研发** | 从零新建原子 / 派生 / 复合指标（两段串行保存 `saveIndicatorInfo` → `saveCaliberDetail`、回读与清理） | [新建指标](references/workflows/create-indicator.md) |
| **指标研发** | 修改已有指标主表或口径明细（ZIP 备份、主表更新保留口径、`deletedDetailIds` 与日志恢复） | [修改已有指标与口径](references/workflows/update-indicator.md) |
| **指标研发** | 指标复制（`copyIndicatorInfo`）、发布上下线（`updateIndicatorStatus`）、年度目标值与补录配置 | [指标复制、状态、目标值与补录](references/workflows/indicator-lifecycle-and-target.md) |
| **口径研发** | 公共口径查询、`getPublicRef/{id}` 影响反查、SQL 预览、保存与多指标回归验证 | [公共口径研发](references/workflows/public-caliber.md) |
| **下钻与维度** | 指标明细下钻配置（普通多节点 V2 / 实时下钻 V3 SQL 预览与保存） | [指标明细下钻配置](references/workflows/drill-down-config.md) |
| **下钻与维度** | 维度映射（`AppDimMapping`）、维度下钻顺序（`saveDimDrillDownSeq`）与配置导入导出 | [维度映射与下钻顺序](references/workflows/dim-mapping.md) |
| **计算与验数** | `defaultCalc` / `getDataSql` / `dvDataModel/cal` / `paraCal` / `deliverGuide/trial-runs` 与 L2/L3 独立验数 | [原生计算、试算与独立验数](references/workflows/calc-and-verify.md) |
| **模型研发** | BI 数据模型列表、详情与导出包兜底、多方言 SQL（`DvDataModelSqlConfig`）、边界测试与保存 | [BI 数据模型研发](references/workflows/data-model.md) |
| **画布与组件** | 从零新建报表、过滤器与画布（分阶段初始化 `filter` → `screen` → `report` 并回读） | [新建报表、过滤器与画布](references/workflows/create-report-and-screen.md) |
| **画布与组件** | 画布组件实例（`screen/saveAllInfo` + 70 KB `config` JSON 无损编辑）、共享组件（`DvGraphsChart`）与 L4 验收 | [画布与组件研发](references/workflows/canvas-and-component.md) |
| **页面与联动** | 菜单路由、报表过滤器、父子级联筛选项、页面配置（`DvPageConfigSaveReq`）与 L4 交互验收 | [页面与过滤器研发](references/workflows/page-and-filter.md) |
| **加工与构建** | DWD/DWS/ADS/DIM 四层 Handler 与 SQL 预览、DF 调度衔接边界、指标/画布原生 ZIP 资产构建 | [BI 加工、DF 衔接与资产构建](references/workflows/processing-and-export.md) |

- **对象与公共属性参考**：实时查询环境域/字典/事实表/数据源，或查阅单对象 DTO 契约、字段约束与边界时加载（边缘接口先用 `bi-api-service` 的 `bi-catalog.mjs lookup` 与 `inspect` 检索）：

| 对象 | 所属服务 | 专业参考 |
| --- | --- | --- |
| 公共属性与字典绑定 | Metric / Server | [attribute-binding](references/attribute-binding.md) |
| 公共口径 | Metric | [caliber](references/caliber.md) |
| 加工配置 | Metric | [processing](references/processing.md) |
| 指标 | Metric | [metric](references/metric.md) |
| 数据模型 | Server | [model](references/model.md) |
| 画布 | Server | [canvas](references/canvas.md) |
| 组件 | Server | [component](references/component.md) |
| 页面与过滤器 | Server | [page](references/page.md) |

### 统一会话与 Haven 资产边界
- 动手前经 `bi-api-service` 建立 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"` 确认目标环境、用户与机构；工作目录 `$WORK` 为独立私有临时目录，每次响应使用新文件名；任务结束执行 `bi-auth.mjs logout "$BI_SESSION"`（复用用户浏览器会话时**不加 `--remote`**）。
- 独立 BI 操作不依赖 Haven Workspace。绑定 Haven Workspace 时按需定位：`02-indicators`（业务规则与口径）、`04-models`（数仓模型）、`05-etl`（BI 加工与 DF 调度资产）、`06-bi`（指标技术口径、模型、画布、页面资产）、`08-knowledge/bi`（契约快照与接口实测记录）、`10-config`（环境上下文）。

## 2. Inspect / Prepare

- 定位实际对象、类型、标识与依赖（区分 `id`、`indicatorId`、`indicatorBusinessCode`、`caliberCode`、`detailId`、`reportId`、`screenId`、`modelId`、`componentId`），按 [attribute-binding](references/attribute-binding.md) 实时查询环境域树、字典与表资源，严禁猜 ID 或复用历史样本 ID。
- 确认当前原生配置、固定工程基线（如适用）、影响范围、测试数据与独立 Expected。涉及任何写入、删除、执行或 `runJob: true` 试算前，必须确认目标环境与**显式授权**，写入已有对象前先导出原生 ZIP 备份。

## 3. Edit / Validate（检查、保存、回读）

- 按对象参考和真实保存契约组织候选对象，**严禁将查询响应或导出包直接重放为保存 Body**：
  - 新指标体系保存为**两段串行协议**（已真机实测）：先 `v2/saveIndicatorInfo` 保存主表（不传 `detailList`），再串行 `v2/saveCaliberDetail` 保存口径明细；
  - 保留原生 JSON 字符串类型（`screen.config`、`dependIndexJson`、`sqlConfigJson`）与雪花 ID 字符串类型。
- 统一经 `bi-api-service` 的 `bi-call.mjs` 执行获准保存（stdin 文件传体以保真 64 位长整数）；每次保存后**立即回读**真实身份、目标字段与应保留内容，分阶段初始化逐次核实。
- SQL、计算、维度映射及参数按确认的业务规则和模型粒度实施，不为出数擅自改变口径、公式或统计范围。

## 4. Test / Diagnose

按变更影响选择必要验证层次，不将无关验证设为门禁：

| 层次 | 必要证据 |
| --- | --- |
| L1 配置 | 保存后真实配置回读（身份、目标字段、JSON 字符串与保留项） |
| L2 计算 / 运行 | BI 原生计算及参数（`defaultCalc` / `getData` / `cal` / `paraCal` / `trial-runs`）、异步 `runId`、终态与结果 |
| L3 数据 | `getDataSql` / `defaultCalc.sql` 与独立 DB SQL、可信基线或样本，对照 Expected vs Actual（分子分母、粒度、维度、时间边界） |
| L4 展示 | 实际浏览器渲染、组件绑定、过滤器级联联动、下钻弹窗、单位与小数位格式 |

纯名称等不影响数据或交互的修改验证 L1（涉及可见展示补 L4）；口径/加工/公式变更验证 L1–L3；布局变更验证 L1+L4；计算绑定与完整应用按影响覆盖四层。API 返回正确不能替代实际浏览器展示。

测试前依据确认规则与独立证据建立 **Expected**，不用待测输出反推预期。预期不符为 `FAIL`，必要证据不足或环境阻塞为 `BLOCKED`，满足适用验证才为 `PASS`。

## 5. Build / Completion

仅在采集、导出、构建或工程交付需要时执行。优先使用已验证的原生 ZIP 导出包（`exportIndicatorBatch` 含 7 类可读 JSON 及依赖指标；`screen/export` 含模型/SQL/过滤器）或已验证 Native DTO，核对完整性与环境引用；导出成功不代表研发通过。按资产归属交付（BI 加工与 DF 调度归 `05-etl`，指标技术口径/模型/画布/页面归 `06-bi`），同一完整原生对象保留唯一维护入口。未在目标环境完成导入与回读验证前，不得宣称可跨环境部署。

## 6. Boundaries

不承担政策与业务定义审批、模型审批、生产发布或实施/回流编排；涉及 DF 调度与 ETL 作业维护时衔接 `df-etl-development`，不把 BI 加工逻辑复制到 DF。产品 API 认证、安全调用壳与敏感材料保护由 `bi-api-service` 负责。
