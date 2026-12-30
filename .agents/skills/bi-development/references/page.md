# 页面与过滤器研发（Server 服务）

端到端步骤见 [只读溯源 SOP](workflows/inspect-and-trace.md)、[页面与过滤器研发 SOP](workflows/page-and-filter.md) 与 [从零新建报表、过滤器与画布 SOP](workflows/create-report-and-screen.md)。

## 核心契约与接口（网关 `/prod-api/` 前缀）

| 场景 | Method & Path | 契约模型 / 说明 | 核实状态 |
| --- | --- | --- | --- |
| 查菜单路由 | `GET /prod-api/auth/getRouters` | 定位菜单节点及 `path` 中的 `reportId` | **已实测 PASS** |
| 查报表元数据 | `GET /prod-api/report/get/{reportId}` | 获取 `screenIds`、`linkFilterId` | **已实测 PASS** |
| 查过滤器定义 | `GET /prod-api/filter/get/{filterId}` | 返回 `DvFilter`（`filterCode`、`config`、`dimens`） | **已实测 PASS** |
| 查筛选项列表 | `GET /prod-api/filter/item/list/{filterId}/0` | 返回 `DvFilterItem[]`（如 `timekey`/`yykey`/`kskey`、`parentItemCode`、`modelCode`） | **已实测 PASS** |
| 查 / 保存页面配置 | `POST /prod-api/dvPageConfig/list?renderType=` / `GET /prod-api/dvPageConfig/get/{id}` / `POST /prod-api/dvPageConfig/save` | `list` 须用 **POST** 传 `renderType`（1/2/3）；`save` 按 `DvPageConfigSaveReq`（10 字段） | `list`/`get` **已实测 PASS**；`save` 待授权实测 |

## 研发要点与避坑

- **理清完整关联链**：菜单（`getRouters`）→ 报表（`reportId`）→ 过滤器（`linkFilterId`）与筛选项（`filterItemCode`、`parentItemCode` 级联、`modelCode` 下拉模型）→ 画布（`screenIds`）→ 组件实例。
- **默认配置 ≠ 最终查询参数**：筛选项的 `defaultValue`、`timeTypes`、`timeOffset`、`dateTypeModel` 可能经前端配置（如 `config.js` 的 `filterConfig`）转换；验证时必须以实际发往 `dvDataModel/cal` 和 `paraCal` 的请求参数为准。
- **已知源路径参数缺陷**：Server Swagger 中 `GET /api/v1/filter/getByElementId/{elementId}` 路径占位符与参数名（`id`）声明不一致，调用前需核实真实对外路由。
- **L4 验收**：在实际页面观察筛选切换、父子级联（如院区 → 科室）、组件联动、下钻与权限范围，涉及数据影响时补充 L2/L3 核对。
