# 功能域与原生接口发现

- [Metric OpenAPI](openapi/metric.openapi.json)：1207 个操作 / 437 Schema。
- [Server OpenAPI](openapi/server.openapi.json)：602 个操作 / 223 Schema。

以下为契约中存在的代表性入口（公共前缀 `/api/v1/` 省略），并非实际网关路径或业务实测清单。相同 Method + Path 可能属于不同服务；服务选择必须明确。通过契约查阅请求体、参数、响应与 operationId，再按实际 Help 选择命令。内置快照出自 2026-12-16 的仓库基线，不含可直接调用的环境地址。

| 对象 | 服务 | 查询、保存或验证操作 |
| --- | --- | --- |
| 指标 | Metric | POST appIndicator/v2/queryIndicatorList；GET appIndicator/v2/queryIndicatorDetailByBusinessCode；POST appIndicator/v2/saveIndicatorInfo |
| 口径 | Metric | GET appIndicator/getCaliberDefineDetail；GET appIndicator/getDependCaliberDefineList；POST appIndicator/v2/saveCaliberDetail |
| 公共口径 | Metric | POST appIndicator/appCaliberPublic/save；POST appIndicator/appCaliberPublic/previewSql |
| 加工 | Metric | GET appIndicator/adsHandler/previewEtlSql；GET appIndicator/dwsHandler/previewEtlSql；GET appIndicator/dwdHandler/previewEtlSql；GET appIndicator/dimHandler/previewEtlSql |
| 计算 | Metric | POST appIndicator/defaultCalc；POST appIndicator/v3/deliverGuide/trial-runs；GET appIndicator/v3/deliverGuide/trial-runs/{id}/progress |
| 数据模型 | Server | GET dvDataModel/get/{id}；POST dvDataModel/save；POST dvDataModel/cal；POST dvDataModel/paraCal |
| 指标计算 | Server | POST indicator/getData；POST indicator/getDataSql |
| 画布 | Server | GET screen/get/{id}；POST screen/saveAllInfo；GET screen/export/{ids} |
| 组件 | Server | POST graphs/chart/get/{id}；POST graphs/chart/save |
| 页面 | Server | GET dvPageConfig/get/{id}；POST dvPageConfig/save；GET report/get/{id}；GET filter/get/{id} |
| 导入导出 | Metric | POST appIndicator/v2/exportIndicatorBatch；POST appIndicator/v2/importIndicatorList/import |

注意 GET appIndicator/appCaliberPublic/delete/{id}、GET appIndicator/appCaliberTableScript/execScript、GET appIndicator/appCaliber/common/import/confirm、GET appIndicator/appCaliber/common/deleteTempTableIndex 均声明有副作用。试算、预览、导入、导出也需按实际行为评估影响；通配路径不是具体调用 URL。认证操作见 [认证与会话](authentication.md)。

当前已观察的页面网关读取包括 `POST /prod-api/appIndicator/v2/queryIndicatorList`、`GET /prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode`、`GET /prod-api/appIndicator/getCaliberDefineDetail`、`GET /prod-api/screen/get/{screenId}`、`POST /prod-api/dvDataModel/cal` 等；仅作已观察样本，不推广至其他环境或写入接口。
