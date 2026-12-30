# 指标计算、模型计算与专业级试算接口

## 同步计算与 SQL 获取

| Method | Path | 服务 | effect | 请求模型与关键字段 | 响应与边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| POST | `/prod-api/appIndicator/defaultCalc` | Metric | exec | `IndicatorPreviewSqlReq`: `{ indicatorId, caliberCode, pubCaliberPhaseFlag }` | 返回 `{ success, message, sql }` 对象 | **已实测 PASS** |
| POST | `/prod-api/indicator/getData` | Server | read/exec | `IndicatorGatherCalDto`（必填 `indicatorCaliberCode`、`indicatorId`、`standardId`；常用 `startDateKey`、`endDateKey`、`statisticPeriod`、`statisticDims`、`useCache`） | 指标实时取数 | 契约已核对 |
| POST | `/prod-api/indicator/getDataSql` | Server | read | 同类指标计算参数对象 | 返回指标实际计算 SQL（`hostport: 15004`），用于 L3 独立验数比对 | **已实测 PASS** |
| POST | `/prod-api/indicator/caliber/getIndicatorCaliberDefinition` | Server | read | `indicatorCaliberCode`、`elementId`、时间与维度筛选参数 | 返回业务公式、分子与分母数值；无底表/计算异常时 HTTP 200 但返回 `success: false`（如 `11051`） | 历史页面+真机实测 |
| POST | `/prod-api/dvDataModel/cal` | Server | read/exec | `DataModelCalDto`: `{ modelId, params, editMode, isOpenCache }` | 单数据模型计算（先确认模型 SQL/API 无写副作用；样本院区模型返回 2 行） | **已实测 PASS** |
| POST | `/prod-api/dvDataModel/paraCal` | Server | read/exec | 数组 `[{ componentId, dataModelCalDto }]` | 批量画布组件计算；响应 `data` 以 `componentId` 为键，注意 `value` 可能为字符串或数值 | **已实测 PASS** |

## 交付指引专业级异步试算（Metric 服务）

| Method | Path | 服务 | effect | 请求与关键字段 | 响应与风险边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| POST | `/prod-api/appIndicator/v3/deliverGuide/trial-runs` | Metric | exec/write | `TrialRunReq`（必填 `sysCode`: `yyjc`/`jxkh`/`zlzb`、`reportId`、`periodFrom`、`periodTo`；单指标务必传非空 `caliberCodes`；默认 `runJob: false`） | **必须保存返回的 `runId`**（无历史批次列表端点）；`runJob: true` 会触发真实数据抽取，须显式授权；当前 `16002` 测试库实测返回 `10000: SQLGrammarException`（目标库表未就绪） | 已实测（目标库阻塞） |
| GET | `/prod-api/appIndicator/v3/deliverGuide/trial-runs/{id}/progress` | Metric | read | Path: `id`（即 `runId`） | 轮询 DF 调度步骤与进度（只读探针，零写入） | 契约已核对 |
| GET | `/prod-api/appIndicator/v3/deliverGuide/trial-runs/{id}` | Metric | read | Path: `id`（即 `runId`） | 查询批次状态与终态 | 契约已核对 |
| GET | `/prod-api/appIndicator/v3/deliverGuide/trial-runs/{id}/indicators` | Metric | read | Path: `id`；Query 支持 `status=ok\|fail\|problem` | 批次内指标结果分页 | 契约已核对 |
| GET | `/prod-api/appIndicator/v3/deliverGuide/trial-runs/{id}/indicators/{indId}` | Metric | read | Path: `id`、`indId` | 单指标试算详情（值、分子分母、三层排查与链路问题） | 契约已核对 |
| POST | `/prod-api/appIndicator/v3/deliverGuide/trial-runs/{id}/abort` | Metric | write | Path: `id` | 暂停本专业试算（批次置 `aborted`） | 契约已核对 |
