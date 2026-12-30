# 口径与公共口径接口（Metric 服务）

| Method | Path | 服务 | effect | 请求与关键字段 | 响应与实测边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| GET | `/prod-api/appIndicator/getCaliberDefineDetail` | Metric | read | Query: `caliberCode`（如 `HSI08080000032_1`） | 返回 `caliberCode`、`indicatorId`、`indicatorCaliberType`、`factMeasure`、`dimension`、`caliberDefineDesc` | **已实测 PASS** |
| GET | `/prod-api/appIndicator/getDependCaliberDefineList` | Metric | read | Query 参数见 `bi-catalog.mjs inspect` | 查询依赖口径列表 | 契约已核对 |
| POST | `/prod-api/appIndicator/v2/saveCaliberDetail` | Metric | write | `{ indicatorId, detailList: IndicatorInfoDetailReq[], deletedDetailIds: [] }` | **已真机实测 PASS**：在 `saveIndicatorInfo` 之后串行调用保存口径明细；实测保存口径后指标 `indicatorStatus` 会自动置为 `1` | **已实测 PASS** |
| GET | `/prod-api/appIndicator/appCaliberPublic/getDetail/{id}` | Metric | read | Path: `id` | 返回 `pubCaliberCode`、`caliberDesc`、`timeField`、`resultCol`、`tableFromList`、`conditionList`、`pubCaliberSql` 等 | **已实测 PASS** |
| GET | `/prod-api/appIndicator/appCaliberPublic/getPublicRef/{id}` | Metric | read | Path: `id` | 反查公共口径的全部引用关系（样本返回 27 处引用）；**修改公共口径前必查** | **已实测 PASS** |
| GET | `/prod-api/appIndicator/appCaliberPublic/getAllRefPublicCaliber` | Metric | read | 无参数 | 获取所有被引用的公共口径（样本返回 665 条） | **已实测 PASS** |
| POST | `/prod-api/appIndicator/appCaliberPublic/previewSql` | Metric | exec | `PublicCaliberReq`（19 字段） | 预览公共口径 SQL；先核实是否实际执行查询 | 契约已核对 |
| POST | `/prod-api/appIndicator/appCaliberPublic/save` | Metric | write | `PublicCaliberReq`（含 `conditionList`、`extendList`） | 保存公共口径，保存后回读并验证代表性引用指标 | 契约已核对 |
| GET | `/prod-api/appIndicator/appCaliberPublic/delete/{id}` | Metric | delete | Path: `id` | **高危 GET**：删除公共口径，未经显式授权严禁调用 | 契约已核对 |
| GET | `/prod-api/appIndicator/appCaliberPublic/generateViewSql` | Metric | write | Query 参数见契约 | **有副作用 GET**：生成公共口径视图 | 契约已核对 |
| GET | `/prod-api/appIndicator/appCaliberTableScript/execScript` | Metric | exec | Query 参数见契约 | **高危 GET**：执行脚本，未经显式授权严禁调用 | 契约已核对 |
| GET | `/prod-api/appIndicator/appCaliber/common/import/confirm` | Metric | write | Query 参数见契约 | **有副作用 GET**：确认导入 | 契约已核对 |
| GET | `/prod-api/appIndicator/appCaliber/common/deleteTempTableIndex` | Metric | delete | Query 参数见契约 | **高危 GET**：删除临时表索引 | 契约已核对 |

> 已知源契约路径参数缺陷：`GET /api/v1/appIndicator/appCaliberPublic/getOtherData/` 声明了无占位符且非必填的 `id`，不可盲目调用；有效路径见带占位符的 `GET /prod-api/appIndicator/appCaliberPublic/getOtherData/{id}`。
