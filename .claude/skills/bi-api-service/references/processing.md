# BI 加工配置接口（Metric 服务）

BI 内部加工按数仓分层分为 `dwdHandler`、`dwsHandler`、`adsHandler`、`dimHandler` 四组对称接口（均归属 Metric 服务）。以下列出高频查询、SQL 预览与保存入口；完整细节可用 `bi-catalog.mjs lookup dwdHandler`（或 `dwsHandler`/`adsHandler`/`dimHandler`）与 `inspect` 检索。

| Method | Path | 服务 | effect | 请求与关键字段 | 说明与边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| GET | `/prod-api/appIndicator/dwdHandler/queryHdwTableTree` | Metric | read | Query 参数见契约 | 查询 HDW 分组与源表结构树 | 契约已核对 |
| GET | `/prod-api/appIndicator/dwdHandler/queryHdwTableColumn` | Metric | read | Query: 表名相关参数 | 按表名查询 HDW 源表字段 | 契约已核对 |
| POST | `/prod-api/appIndicator/dwdHandler/queryTablelist` | Metric | read | 分页参数 | DWD 加工表分页列表（样本 `count: "226"`） | **已实测 PASS** |
| POST | `/prod-api/appIndicator/dwsHandler/queryTablelist` | Metric | read | 分页参数 | DWS 加工表分页列表（样本 `count: "495"`） | **已实测 PASS** |
| POST | `/prod-api/appIndicator/adsHandler/queryTablelist` | Metric | read | 分页参数 | ADS 加工表分页列表（样本 `count: "658"`） | **已实测 PASS** |
| POST | `/prod-api/appIndicator/dimHandler/queryTablelist` | Metric | read | 分页参数 | DIM 加工表分页列表（样本 `count: "129"`） | **已实测 PASS** |
| GET | `/prod-api/appIndicator/dwdHandler/queryTableInfo` | Metric | read | Query: `tableId` | 查询 DWD 表详情（`dwsHandler`/`adsHandler`/`dimHandler` 同名对称） | 契约已核对 |
| GET | `/prod-api/appIndicator/dwdHandler/previewEtlSql` | Metric | read/exec | Query: `tableId`（必填整数） | 预览 DWD 抽取 SQL（未配置步骤的表可能返回 `11052`） | 已实测（边界已观察） |
| GET | `/prod-api/appIndicator/dwsHandler/previewEtlSql` | Metric | read/exec | Query: `tableId`（必填整数） | 预览 DWS 抽取 SQL（返回字符串 SQL） | **已实测 PASS** |
| GET | `/prod-api/appIndicator/adsHandler/previewEtlSql` | Metric | read/exec | Query: `tableId`（必填整数） | 预览 ADS 抽取 SQL（返回字符串 SQL） | **已实测 PASS** |
| GET | `/prod-api/appIndicator/dimHandler/previewEtlSql` | Metric | read/exec | Query: `tableId`（必填整数） | 预览 DIM 抽取 SQL（返回字符串 SQL） | **已实测 PASS** |
| GET | `/prod-api/appIndicator/adsHandler/previewCreateSql` | Metric | read | Query: `tableId` | 预览建表 SQL（四层 Handler 同名对称） | 契约已核对 |
| POST | `/prod-api/appIndicator/dwdHandler/saveTable` | Metric | write | 表配置 DTO | 保存表定义（`dwsHandler`/`dimHandler` 同名对称，另含 `saveTableColumn`、`saveIncrementSql`） | 契约已核对 |
| GET | `/prod-api/appIndicator/adsHandler/batchSync/ads` | Metric | exec | Query 参数见契约 | **有副作用 GET**：批量同步 ADS | 契约已核对 |
| GET | `/prod-api/appIndicator/adsHandler/delete/{id}` | Metric | delete | Path: `id` | **高危 GET**：删除 ADS 子节点（`deleteTable`/`deleteColumn` 同为高危 GET） | 契约已核对 |
