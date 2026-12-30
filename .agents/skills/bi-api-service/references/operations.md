# 功能域与原生接口发现

- [Metric OpenAPI](openapi/metric.openapi.json)（1229 操作、447 Schema，采自 2026-12-28）
- [Server OpenAPI](openapi/server.openapi.json)（607 操作、223 Schema，采自 2026-12-28）

## 离线检索方式

BI 两份契约合计 1836 个操作，且原 Swagger 存在大量重复 `operationId`（如 `dv`、`saveUsingPOST` 等），导致 Restish 自动生成大量 `dv-1`..`dv-392` 无语义后缀命令，且 `--help` 不显示 HTTP Path。因此：

1. **优先按关键字离线检索精确路由**：
   ```shell
   node "<skill-dir>/scripts/bi-catalog.mjs" lookup <keyword> [--service metric|server|all]
   ```
2. **仅对已确认的单个命令用 Restish 查参数与 Schema**：不要在 `--help` 中盲猜带数字后缀的命令。
3. **契约与文档一致性校验**：
   ```shell
   node "<skill-dir>/scripts/bi-catalog.mjs" --check
   ```

## 代表性功能域入口

以下为契约中存在的代表性入口（公共前缀 `/api/v1/` 省略），并非全量实测清单。两份契约中存在 11 个相同 `Method + Path`，服务选择必须明确。

| 对象 | 服务 | 查询、保存或验证操作 |
| --- | --- | --- |
| 指标 | Metric | POST appIndicator/v2/queryIndicatorList；GET appIndicator/v2/queryIndicatorDetailByBusinessCode；POST appIndicator/v2/saveIndicatorInfo |
| 口径 | Metric | GET appIndicator/getCaliberDefineDetail；GET appIndicator/getDependCaliberDefineList；POST appIndicator/v2/saveCaliberDetail |
| 公共口径 | Metric | POST appIndicator/appCaliberPublic/save；POST appIndicator/appCaliberPublic/previewSql |
| 加工 | Metric | GET appIndicator/adsHandler/previewEtlSql；GET appIndicator/dwsHandler/previewEtlSql；GET appIndicator/dwdHandler/previewEtlSql；GET appIndicator/dimHandler/previewEtlSql |
| 计算 | Metric | POST appIndicator/defaultCalc；POST appIndicator/v3/deliverGuide/trial-runs；GET appIndicator/v3/deliverGuide/trial-runs/{id}/progress；GET appIndicator/v3/deliverGuide/trial-runs/{id}；GET appIndicator/v3/deliverGuide/trial-runs/{id}/indicators；GET appIndicator/v3/deliverGuide/trial-runs/{id}/indicators/{indId} |
| 数据模型 | Server | GET dvDataModel/get/{id}；POST dvDataModel/save；POST dvDataModel/cal；POST dvDataModel/paraCal |
| 指标计算 | Server | POST indicator/getData；POST indicator/getDataSql |
| 画布 | Server | GET screen/get/{id}；POST screen/saveAllInfo；GET screen/export/{ids} |
| 组件定义 | Server | POST graphs/chart/get/{id}；POST graphs/chart/save（DvGraphsChart；不作为画布组件实例的默认保存入口） |
| 页面 | Server | GET dvPageConfig/get/{id}；POST dvPageConfig/save；GET report/get/{id}；GET filter/get/{id} |
| 导入导出 | Metric | POST appIndicator/v2/exportIndicatorBatch；POST appIndicator/v2/importIndicatorList/import |

## 路由差异、副作用与已知源契约缺陷

- **网关重写实证（`8090` 环境）**：前端请求 `/prod-api/<subpath>` 被网关重写为后端 `/api/v1/<subpath>`；向网关发送 `/prod-api/api/v1/...` 会双重拼接触发 `401`，发送 `/api/v1/...` 会落入前端 SPA HTML。经网关调用时须使用 `/prod-api/<subpath>`，且不盲目推广至未核实的写入接口。
- **已观察的页面网关读取样本**：`POST /prod-api/appIndicator/v2/queryIndicatorList`、`GET /prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode`、`GET /prod-api/appIndicator/getCaliberDefineDetail`、`GET /prod-api/screen/get/{screenId}`、`POST /prod-api/dvDataModel/cal`、`POST /prod-api/dvDataModel/paraCal`。
- **Method 差异警告**：实际页面请求包含 `GET /prod-api/screenFilter/listAllByScreen?linkScreenId=...`，而 Server Swagger 声明为 `POST /api/v1/screenFilter/listAllByScreen`。不能仅机械替换前缀，调用前需核实真实 Method 与参数形式。
- **GET 副作用警告**：`GET appIndicator/appCaliberPublic/delete/{id}`、`GET appIndicator/appCaliberTableScript/execScript`、`GET appIndicator/appCaliber/common/import/confirm`、`GET appIndicator/appCaliber/common/deleteTempTableIndex` 均声明有副作用；试算、预览、导入、导出也须按实际行为评估影响。
- **敏感响应警告**：`POST /prod-api/dvDataSource/listAll` 历史实测响应包含明文数据库用户名与密码，严禁直接打印或落库原始响应。
- **已知源路径参数缺陷（不影响 Restish 加载整份契约）**：Metric `GET /api/v1/appIndicator/appCaliberPublic/getOtherData/` 声明了无占位符且非必填的 `id`；Server `GET /api/v1/filter/getByElementId/{elementId}` 声明的是 `id` 而非 `elementId`。两项仅作发现参考，执行前核实真实对外契约，不猜测参数或路径。

认证操作见 [认证与会话](authentication.md)。
