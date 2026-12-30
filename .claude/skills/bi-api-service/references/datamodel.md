# 数据模型与数据源接口（Server 服务）

| Method | Path | 服务 | effect | 请求模型与关键字段 | 响应与实测边界 | 核实状态 |
| --- | --- | --- | --- | --- | --- | --- |
| POST | `/prod-api/dvDataModel/list` | Server | read | `{"pageNum": 1, "pageSize": 20}`（**坑点**：路径为 `/list`，不是 `/pageList`） | 返回 `data` 模型数组，`count` 为字符串，`modelId` 为字符串 | **已实测 PASS** |
| GET | `/prod-api/dvDataModel/get/{id}` | Server | read | Path: `id`（模型 ID） | 返回 `DvDataModel`；**真机边界**：对部分模型或受限权限账号实测返回 HTTP 200 但 `success: false`，需检查 `success`（画布导出包 `screen/export` 内含 `model_*.json` 与 `sqlConfig_*.json`） | 已实测（边界已观察） |
| POST | `/prod-api/dvDataModel/testModel` | Server | exec | `DvDataModel` | 测试模型执行；先确认 SQL/存储过程/API 无写副作用 | 契约已核对 |
| POST | `/prod-api/dvDataModel/save` | Server | write | `DvDataModel`（27 字段：`type` 为 `DB`/`THIRD_DB`/`API`/`THIRD_API`/`STATIC`） | 保存后必须回读并验证下游绑定 | 契约已核对 |
| POST | `/prod-api/dvDataModel/syncSqlFields` | Server | write | 见 `bi-catalog.mjs inspect` | 同步 SQL 字段元数据 | 契约已核对 |
| POST | `/prod-api/dvDataModel/export/{id}` | Server | read | Path: `id` | 导出单个数据模型，落盘保留原始字节 | 契约已核对 |
| POST | `/prod-api/dvDataModel/import` | Server | write | `multipart/form-data` | 导入数据模型（高危写入） | 契约已核对 |
| POST | `/prod-api/dvDataSource/listAll` | Server | read | 空请求体 | **敏感响应警告**：历史实测返回含明文数据库 `username` 与 `password`，严禁直接打印或提交原始响应，仅提取 `dsId`、`name`、`type` | 历史页面实测 |
