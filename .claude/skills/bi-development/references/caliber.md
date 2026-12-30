# 口径研发（Metric 服务）

端到端步骤见 [公共口径研发 SOP](workflows/public-caliber.md) 与 [修改已有指标与口径 SOP](workflows/update-indicator.md)；只读展开见 [只读溯源 SOP](workflows/inspect-and-trace.md)。

## 核心契约与接口（网关 `/prod-api/` 前缀）

| 场景 | Method & Path | 契约模型 / 说明 | 状态 |
| --- | --- | --- | --- |
| 查指标引用口径详情 | `GET /prod-api/appIndicator/getCaliberDefineDetail?caliberCode=` | 返回 `caliberCode`、`indicatorId`、`factMeasure`、`dimension`、`caliberDefineDesc` | 已实测 PASS |
| 查依赖口径列表 | `GET /prod-api/appIndicator/getDependCaliberDefineList` | 依赖口径查询 | 契约已核对 |
| 保存指标口径明细 | `POST /prod-api/appIndicator/v2/saveCaliberDetail` | `IndicatorInfoNewReq`（顶层 `detailList: IndicatorInfoDetailReq[]`） | 契约已核对，待 P3 实测 |
| 查公共口径详情 | `GET /prod-api/appIndicator/appCaliberPublic/getDetail/{id}` | 单条公共口径定义 | 契约已核对 |
| 反查公共口径引用方 | `GET /prod-api/appIndicator/appCaliberPublic/getPublicRef/{id}` | 修改公共口径前**必查**影响范围 | 契约已核对 |
| 公共口径 SQL 预览 | `POST /prod-api/appIndicator/appCaliberPublic/previewSql` | `PublicCaliberReq`（19 字段） | 契约已核对 |
| 保存公共口径 | `POST /prod-api/appIndicator/appCaliberPublic/save` | `PublicCaliberReq`（含 `conditionList`、`extendList`） | 契约已核对，待 P3 实测 |

## 研发要点与避坑

- **区分三层概念**：公共口径（可被多指标/加工复用的 `PublicCaliberReq`）、指标口径定义（`caliberCode`，如 `HSI03032475_1`）与口径明细（`detailId`，`IndicatorInfoDetailReq`）。
- **共享变更先查引用**：修改公共口径前先调 `getPublicRef/{id}` 核清全部引用指标，验证时覆盖代表性引用方，不能只验一个指标。
- **高危 GET 警告**：`GET /prod-api/appIndicator/appCaliberPublic/delete/{id}`、`GET /prod-api/appIndicator/appCaliberPublic/generateViewSql`、`GET /prod-api/appIndicator/appCaliberTableScript/execScript` 均声明有副作用，严禁误调。
- **验证要求**：SQL 预览可能实际执行查询，先确认副作用；口径变更须完成 L1 回读 + L2 计算 + L3 独立 SQL 核对（分子分母、粒度、空值与时间边界）。
