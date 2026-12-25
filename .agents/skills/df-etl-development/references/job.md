# Job · 集成作业研发

## 对象与类型

Job 是集成任务组织对象。数据库 `etl_job.etl_type` 对应 `JobDetail.etlType`（int32），与 `taskType`、`executionModes` 不同。结合前端集成源码与 DEV 实测，已确认类型定义如下：

| etlType / 入口 | 类型名称 | 默认/关联 Task | 元数据与约束特征 | 验证状态 |
| --- | --- | --- | --- | --- |
| `0`（`save-job`） | 普通作业 | `DF`（兼容 `SQL`/`SHELL`/`REMOTESHELL`/`DATAX`/`PROCEDURE`） | 集成作业页；表单元数据取自目标数据源 | 已实测从零新建、修改与回读 |
| `1`（`save-job`） | 一键入湖 | `EnteringLake` | 集成作业页；目标数据源限 `paimon`（`getSchemas` 返回带双引号，绑定须去引号），元数据取自来源数据源并过滤视图；支持 `lakeMetadata/*` 元数据状态核查 | 已实测从零新建与回读（含 `checkBigDataJob` 与 `lakeMetadata/*`）；入湖写数运行待实测 |
| `2`（`save-job`） | 整库同步 | `MovingInventory` | 集成作业页；元数据取自来源数据源 | 已实测从零新建与回读（含 `checkBigDataJob`）；整库写数运行待实测 |
| `tagJob/create` / `update` | 标签作业 | 关联 `ExecuteScript`（走 `tag-sql` 控制器） | 集成作业页第 4 选项卡；**不走 `save-job`**，请求为 `TagJobCreateRequest`（仅需目标数据源/Schema/目标表，不需来源库），响应同为 `JobDetail` | 仅核对 OpenAPI 契约（`tag-sql` 非标签作业报错边界已实测），正向新建/更新待真机实测 |
| `3`（`save-job`） | ODR | `DF` | 仅指标加工页面出现，选 ODR 产品，元数据取自目标数据源 | 已实测从零新建与回读；业务跑数运行待实测 |

`etlType` 不在 `basic/selectSysDictDatas` 字典中维护；依据目标版本与任务目标选择类型，不从作业名称猜测编码。

| 属性组 | 原生字段 | 新建普通作业（`etlType=0`）约束 |
| --- | --- | --- |
| 身份 | `id`、`orgId`、`jobName` | `orgId`、`jobName` 必填；新建可省略 `id` 由服务端生成 |
| 分类 | `etlType`、`topicId`、`productId` | 均必填（缺 `topicId` 已实测触发数据库非空约束 `10001`） |
| 来源 | `sourceDatasourceId`、`sourceSchemaName`、`sourceSysId`、`sourceSysVersion`、`firmId` | `sourceDatasourceId`、`sourceSchemaName`（表单必填）；系统/版本/厂商可选 |
| 目标 | `targetDatasourceId`、`targetSchemaName` | 均必填 |
| 组织与执行 | `tasks`、`executionModes`、`workCluster`、`releaseState`、`remark` | 后端 `saveJob` 允许 `tasks: []` 先建空壳，或直接带 `operateType="ADD"` 任务一步创建（前端页面要求至少 1 个任务） |

按 [属性绑定](attribute-binding.md) 解析必要属性；字段继承及非 `etlType=0` 类型的差异以具体类型和原生操作为准。

## 研发方法

多步端到端流程（含完整命令、最小请求 JSON 与写前检查点）直接按对应 SOP 执行：
- **查看画布与下钻溯源**：[workflows/inspect-canvas.md](workflows/inspect-canvas.md)
- **一键入湖元数据状态核查与刷新**：[workflows/inspect-metadata.md](workflows/inspect-metadata.md)
- **新建 Job（普通 / 一键入湖 / 整库同步 / 标签作业 / ODR）**：[workflows/create-job.md](workflows/create-job.md)
- **修改已有 Job（改备注 / 标签作业 / 改属性与追加任务）**：[workflows/update-job.md](workflows/update-job.md)
- **加入离线调度、配置/Cron 修改、上下线、触发与排错**：[workflows/schedule-job.md](workflows/schedule-job.md)
- **复制与跨机构共享 / 撤销**：[workflows/copy-and-share-job.md](workflows/copy-and-share-job.md)
- **XLSX 导出与导入升级往返**：[workflows/import-export-job.md](workflows/import-export-job.md)

### 单步操作索引（详细参数见 `df-api-service/references/job.md`）

- **查询与定位**：经 `page-etl-job` 取单条完整对象传给 `get-job-detail` 或 `get-task-details`；列表的空 `tasks` 不代表没有任务。
- **删除**：`delete-job`（高危不可逆，传完整目标 Job）；删除后须经 `page-etl-job` 回查确认。

依据：集成 OpenAPI 3.2.1 `JobDetail`、集成前端表单源码与 `etl_job` 表约束、Haven `08-knowledge/df/api` 的 `get-job-details`、`get-job-detail`、`save-job`、`check-big-data-job`、`lake-metadata-*`、`save-job-shares`、`copy-job`、`update-remark`、`pre-load-excels`、`save-upgrade-job` 及 2026-12-15/17 实测证据；仅用于维护追溯。
