# 报表、画布、过滤器、组件与页面接口（Server 服务）

| Method | Path | 服务 | effect | 请求模型与关键字段 | 响应与实测边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| GET | `/prod-api/report/get/{id}` | Server | read | Path: `id`（`reportId`） | 返回 `reportId`、`reportName`、`screenIds`、`linkFilterId`（正向定位画布与过滤器） | **已实测 PASS** |
| GET | `/prod-api/screen/get/{id}` | Server | read | Path: `id`（`screenId`） | 返回 `DvScreen`；`data.config` 为大型 **JSON 字符串**（样本近 70 KB）；`linkReportId` 常为 `null`，不能反向假设 | **已实测 PASS** |
| POST | `/prod-api/screen/saveAllInfo` | Server | write | `DvScreenSaveDto`: `{ reportId, dvScreen, filterConfig, filterItemConfig }` | 画布与画布组件实例的统一保存入口；保留 `dvScreen.config` 为 JSON 字符串 | 契约已核对 |
| GET | `/prod-api/screen/export/{ids}` | Server | read | Path: `ids` | 实测返回合法 ZIP（`504b0304`，样本 7.54 MB），包含画布及关联 `model_*.json`、`sqlConfig_*.json`、`filter_*.json`、`screenFilter_*.json` | **已实测 PASS** |
| GET | `/prod-api/filter/get/{id}` | Server | read | Path: `id`（`filterId`） | 返回 `DvFilter`（`filterCode`、`config`、`dimens`） | **已实测 PASS** |
| GET | `/prod-api/filter/item/list/{filterId}/{type}` | Server | read | Path: `filterId`、`type`（实测传 `0`） | 返回 `DvFilterItem[]`（`timekey`/`yykey`/`kskey`、`parentItemCode`、`modelCode`） | **已实测 PASS** |
| GET | `/prod-api/screenFilter/listAllByScreen` | Server | read | Query: `linkScreenId` | **坑点**：前端实测为 **GET**（Swagger 声明为 POST），且历史实测返回列表可能未按 `linkScreenId` 过滤 | 历史页面实测 |
| POST | `/prod-api/graphs/chart/get/{id}` | Server | read | Path: `id`（`chartId`） | 查询共享/个人组件定义 `DvGraphsChart` | 契约已核对 |
| POST | `/prod-api/graphs/chart/save` | Server | write | `DvGraphsChart`（27 字段） | **仅用于修改共享/个人组件定义**；修改画布单个组件实例勿调此接口 | 契约已核对 |
| GET | `/prod-api/dvPageConfig/get/{id}` | Server | read | Path: `id` | 查询页面配置 | 契约已核对 |
| POST | `/prod-api/dvPageConfig/save` | Server | write | `DvPageConfigSaveReq`（10 字段） | 保存页面配置，保存后回读 | 契约已核对 |

> 已知源契约路径参数缺陷：`GET /api/v1/filter/getByElementId/{elementId}` 声明参数名为 `id` 而非 `elementId`，调用前需核实真实对外路由。
