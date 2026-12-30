# 指标与基础元数据接口

以下路径为 `8090` 统一网关实测前缀 `/prod-api/`（对应后端 `/api/v1/`），经 `bi-call.mjs "$BI_SESSION" <body|-> <out> -- <method> <path>` 调用。

## 指标查询、保存与导入导出

| Method | Path | 服务 | effect | 请求与关键字段 | 响应与实测边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| POST | `/prod-api/appIndicator/v2/queryIndicatorList` | Metric | read | `pageNum`、`pageSize`、`indicatorBusinessCode`、`indicatorName`、`indicatorType`、`businessDomainId`、`updateTimeSort`、`queryFlag` | `data` 数组，`count` 为**字符串**；`indicatorId` 与雪花 ID 为字符串；直连 `16002` 命令 `bi-metric query-indicator-list-v2using-post` 亦已实测 PASS | **已实测 PASS** |
| GET | `/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode` | Metric | read | Query: `indicatorBusinessCode` | 返回嵌套 `caliberDefineList[].caliberDetailList[]`、`dependIndex`（口径编码表达式）、`dependIndexJson`（JSON 字符串）、`detailId`（字符串） | **已实测 PASS** |
| GET | `/prod-api/appIndicator/getIndicatorDimMapping` | Metric | read | Query: `indicatorId=<caliberCode>`（**坑点**：参数名为 `indicatorId`，实传口径编码如 `HSI03032475_1`） | 返回维度映射数组（`dimMemo`、`dimTable`、`dimKey`、`dimName`） | 历史页面实测 |
| GET | `/prod-api/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownConfig` | Metric | read | Query: `indicatorId`、`caliberCode` | 未配置时 `data` 为 `null` | 历史页面实测 |
| GET | `/prod-api/appIndicator/appIndicatorDrillDownConfig/getRealTimeDrillDownConfig` | Metric | read | Query: `indicatorId`、`caliberCode` | 未配置时 `data` 为 `null` | 历史页面实测 |
| GET | `/prod-api/appIndicator/v2/queryAtomIndicatorList` | Metric | read | 无参数 | 原子指标下拉列表 | 历史页面实测 |
| POST | `/prod-api/appIndicator/v2/saveIndicatorInfo` | Metric | write | `IndicatorInfoNewReq` 主表字段（不含 `detailList`；含 `indicatorUnitDictId`、`createSource: "系统"`、`compositeType`；编辑时传数据库主键 `id`） | **已真机实测两段保存 PASS**：新增返回新 `indicatorId`（如 `HSI08080000034`）；更新仅改主表字段且完整保留原有口径明细；**不可将查询响应直接重放** | **已实测 PASS** |
| GET | `/prod-api/appIndicator/v2/deleteIndicatorByBusinessCode` | Metric | delete | Query: `indicatorBusinessCode`（必填） | **高危 GET**：按业务编码删除指标，实测返回 `data: "成功！"`，回读消失 | **已实测 PASS** |
| POST | `/prod-api/appIndicator/v2/exportIndicatorBatch` | Metric | read | `IndicatorExportReq`（必填 `indicatorBusinessCodes: string[]`） | 实测返回合法 ZIP（`504b0304`），自动补齐依赖原子/派生指标，每个指标含 `indicator_info`/`caliber`/`define`/`dept`/`drill_down`/`theme`/`standard` 7 类可读 JSON | **已实测 PASS** |
| POST | `/prod-api/appIndicator/v2/importIndicatorList/import` | Metric | write | Query: `isOverWrite`（必填）；Body: `multipart/form-data` 文件上传 | 高危写入，须显式授权并核实覆盖策略 | 契约已核对 |

## 域树、字典、事实表与系统配置

| Method | Path | 服务 | effect | 请求与关键字段 | 响应与实测边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| GET | `/prod-api/appIndicator/domain/queryList` | Metric | read | Query: `domainType`（样本 `6`=业务域树，`2`=部门/信息科树） | 递归 `children` 树，筛选取节点 `id` | 历史页面实测 |
| GET | `/prod-api/appIndicator/queryFactTableList` | Metric | read | 无参数 | 返回 `tableName` 与 `sm` | 历史页面实测 |
| GET | `/prod-api/appIndicator/dimHospital/list` | Metric | read | 无参数 | 返回 `hospitalKey`、`hospitalName`、`hospScopeKey`、`hospitalNo` | 历史页面实测 |
| POST | `/prod-api/appIndicator/appDimMapping/pageList` | Metric | read | `pageNum`、`pageSize`、`queryParams` | 维度映射分页，`count` 为字符串 | 历史页面实测 |
| GET | `/prod-api/dict/data/type/{dictType}` | Server | read | 路径参数如 `measure_obj`、`measure_way`、`indicator_unit`、`evaluation_type` | **坑点**：不同字典的编码/名称在 `dictName` 与 `dictValue` 方向不统一，按具体字典核实 | 历史页面实测 |
| POST | `/prod-api/sys/config/configKeys` | Server | read | `{"configKeys": ["..."]}` | 批量读取配置项，`configValue` 可能为 JSON 字符串或 `null` | 历史页面实测 |
| GET | `/prod-api/sys/config/configKey/{configKey}` | Server | read | 路径参数如 `indicator.sql.config`、`system.multiOrg.enabled` | `data` 可能为字符串或 JSON 字符串 | 历史页面实测 |
