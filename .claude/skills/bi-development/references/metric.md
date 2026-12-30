# 指标研发（Metric / Server 服务）

端到端步骤见 [新建指标 SOP](workflows/create-indicator.md)、[修改已有指标与口径 SOP](workflows/update-indicator.md)、[原生计算、试算与独立验数 SOP](workflows/calc-and-verify.md)、[指标明细下钻配置 SOP](workflows/drill-down-config.md)、[维度映射与下钻顺序配置 SOP](workflows/dim-mapping.md) 与 [指标全生命周期、目标值与补录配置 SOP](workflows/indicator-lifecycle-and-target.md)；前置字典与域绑定见 [公共属性绑定](attribute-binding.md)。

## 核心契约与接口（网关 `/prod-api/` 前缀）

| 场景 | 服务 | Method & Path | 核实状态 |
| --- | --- | --- | --- |
| 分页检索指标列表 | Metric | `POST /prod-api/appIndicator/v2/queryIndicatorList` | **已实测 PASS**（`count` 为字符串） |
| 按业务编码查指标详情 | Metric | `GET /prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=` | **已实测 PASS** |
| 查维度映射（传口径编码） | Metric | `GET /prod-api/appIndicator/getIndicatorDimMapping?indicatorId=<caliberCode>` | **已实测 PASS** |
| 保存指标主表 / 口径明细 | Metric | `POST /prod-api/appIndicator/v2/saveIndicatorInfo` → `POST /prod-api/appIndicator/v2/saveCaliberDetail`（两段串行） | **已实测 PASS（原子/派生/复合及口径修改全闭环）** |
| 删除临时指标（高危 GET） | Metric | `GET /prod-api/appIndicator/v2/deleteIndicatorByBusinessCode?indicatorBusinessCode=` | **已实测 PASS（P3 清理）** |
| 默认计算校验 | Metric | `POST /prod-api/appIndicator/defaultCalc`（`IndicatorPreviewSqlReq`） | **已实测 PASS** |
| 专业级异步试算 | Metric | `POST /prod-api/appIndicator/v3/deliverGuide/trial-runs`（`TrialRunReq`） | 已实测（`16002` 目标库表未就绪报 `SQLGrammarException`） |
| 实时取数 / 获取 SQL | Server | `POST /prod-api/indicator/getData` / `POST /prod-api/indicator/getDataSql` | `getDataSql` **已实测 PASS**；`getData` 实测还必填 `chartType` |
| 批量导出 / 导入指标 | Metric | `POST /prod-api/appIndicator/v2/exportIndicatorBatch` / `importIndicatorList/import` | 导出 **已实测 PASS**（ZIP 含 7 类 JSON）；导入待 P5 实测 |

## 定位、配置与避坑

- **三类标识严禁混用**：`indicatorId`（如 `HSI08080000032`）、`indicatorBusinessCode`（如 `RATE_LAB_SPT_TST_ITM_S_CNT_C0001`）、`caliberCode`（如 `HSI08080000032_1`）；注意 `getIndicatorDimMapping` 的 query 参数名为 `indicatorId` 但实际传 **`caliberCode`**。
- **查询 DTO ≠ 保存 DTO**：查询详情返回嵌套 `caliberDefineList[].caliberDetailList[]`；保存请求 `IndicatorInfoNewReq`（52 字段）使用顶层 `detailList: IndicatorInfoDetailReq[]`（39 字段）和 `deletedDetailIds`。严禁把查询响应直接当作保存 Body。
- **JSON 字符串保真**：`dependIndex` 使用口径编码表达式，`dependIndexJson`、`sqlConfigJson` 为 JSON 字符串；按需解析理解依赖，保存时保留原生字符串类型。所有雪花 ID（如 `detailId`）保持字符串。

## 计算与专业级试算要点

- 发起 `trial-runs` 时，`TrialRunReq` 4 个必填项为 `sysCode`（`yyjc` / `jxkh` / `zlzb`）、`reportId`、`periodFrom`、`periodTo`：
  - `reportId` 跨 3 系统共用，必须与 `sysCode` 同传；
  - `caliberCodes` 为空/不传会触发当前专业下**全部指标**试算，单指标校验须传明确非空数组；
  - `runJob` 默认 `false`（基于当前数据校验）；`true` 会触发实际数据抽取调度，须显式授权后使用。
- `trial-runs` 无历史批次列表端点，必须保存提交返回的真实 **`runId`**，用于轮询 `/progress`、`/{runId}`、`/indicators` 与 `/indicators/{indId}`，不可仅凭 HTTP 200 判定成功。
- 导出指标（`exportIndicatorBatch` 必填 `indicatorBusinessCodes[]`）后核实实际包是否补齐依赖原子指标、公共口径及关联。
