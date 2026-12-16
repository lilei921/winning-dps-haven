# 功能域与原生接口发现

- [Metric OpenAPI](openapi/metric.openapi.json)
- [Server OpenAPI](openapi/server.openapi.json)

以下为契约中存在的代表性入口（公共前缀 `/api/v1/` 省略），并非实际网关路径或业务实测清单。相同 Method + Path 可能属于不同服务；服务选择必须明确。通过契约查阅请求体、参数、响应与 operationId，再按实际 Help 选择命令。内置发现快照使用非真实目标占位地址，实际路径、Method、请求形式和权限以可信部署证据为准。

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

注意 GET appIndicator/appCaliberPublic/delete/{id}、GET appIndicator/appCaliberTableScript/execScript、GET appIndicator/appCaliber/common/import/confirm、GET appIndicator/appCaliber/common/deleteTempTableIndex 均声明有副作用。试算、预览、导入、导出也需按实际行为评估影响；通配路径不是具体调用 URL。认证操作见 [认证与会话](authentication.md)。

已观察的页面网关读取包括 `POST /prod-api/appIndicator/v2/queryIndicatorList`、`GET /prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode`、`GET /prod-api/appIndicator/getCaliberDefineDetail`、`GET /prod-api/screen/get/{screenId}`、`POST /prod-api/dvDataModel/cal` 等；仅作已观察样本，不推广至其他环境或写入接口。

实际页面请求还包括 `GET /prod-api/screenFilter/listAllByScreen?linkScreenId=...`，而 Server Swagger 声明 `POST /api/v1/screenFilter/listAllByScreen`。Method 与请求形式也可能不同，不能仅替换公共前缀。页面观察的读取接口不证明对应写入路径或权限。

发现契约中的路径参数异常：Metric `GET /api/v1/appIndicator/appCaliberPublic/getOtherData/` 声明了无占位符且非必填的 id；Server `GET /api/v1/filter/getByElementId/{elementId}` 声明的是 id 而非 elementId。两项仅作接口发现，执行前核实真实对外契约，不猜测参数或路径；不阻塞无关接口。
