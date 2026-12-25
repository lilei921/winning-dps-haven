# 集成作业

已实测网关路径前缀：`/dataintegration/api/v1/job/`。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

从 pageEtlJob.data[] 选择单条完整 Job 对象。查询任务列表见 [task](task.md)。已有 Job 的 saveJob 使用该对象并以 getTaskDetails.data 替换 tasks；不要传外层响应信封或空任务占位数组覆盖已有任务。从零新建作业可省略 id 调 saveJob：`etlType=0`（普通作业，支持 `tasks: []` 或 `operateType="ADD"` 的 `DF` 任务）、`etlType=1`（一键入湖，`EnteringLake`）、`etlType=2`（整库同步，`MovingInventory`）、`etlType=3`（ODR，`DF`）均已实测从零新建与回读；部分已有任务更新及入湖/整库写数运行未验证。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | pageEtlJob | `df-integration page-etl-job <org-id>` | read | Body：index、size、searchKey、key；样本 key.shareFlag=-1 | data 作业数组、count；搜索、分页规则未全面验证 | page-etl-job |
| POST | getJobDetails | `df-integration get-job-details <org-id>` | read | Body：{}、orgId 或 id+orgId | data 数组；无正文失败，空对象可成功 | get-job-details |
| POST | getJobDetail | `df-integration get-job-detail` | read | Body：pageEtlJob.data[] 单条完整 Job | data 单个 Job，含 tasks；仅 id 曾返回空对象，仅 id+orgId 曾重复键失败；若记录已被删除，传旧对象会报“非隶属机构，无操作权限”，确认存在性须以 `page-etl-job` 为准 | get-job-detail |
| POST | saveJob | `df-integration save-job <org-id>` | write | Query orgId；已有 Job 传完整 Job + getTaskDetails.data 赋给 tasks；从零新建省略 id，填 jobName、orgId、topicId、productId、etlType（0/1/2/3）、源/目标数据源及 Schema、`tasks`（`[]` 或含 `operateType="ADD"` 任务：`DF`/`EnteringLake`/`MovingInventory`），可选 firmId/sourceSysId/sourceSysVersion/remark | data 保存后的 Job（新建自动生成字符串 Job/Task ID，`etlType=1/2/3` 初始 `getTaskDetail` 均返回 `stepList=[]`）；已有对象原值保存亦改变 updateTime；已有空作业亦可经 `tasks=[{operateType:"ADD",...}]` 追加任务；缺必填列（如 topicId）报 10001 数据库非空约束 | save-job |
| POST | checkBigDataJob | `df-integration check-big-data-job <org-id>` | read | 完整 Job（已实测用于一键入湖 `etlType=1` / 整库同步 `etlType=2` 新建前冲突检查） | data 冲突信息数组，无冲突时返回空数组 `[]` | check-big-data-job |
| GET | getJobShares | `df-integration get-job-shares <job-id> <org-id>` | read | Query jobId、orgId，无正文（传 `-`） | data 共享记录数组（已实测空与非空记录；注意记录内 `id`/`jobId`/`orgId`/`shareOrgId` 返回为 JSON 整数） | get-job-shares |
| POST | saveJobShares | `post "/dataintegration/api/v1/job/saveJobShares?orgId=<orgId>"` | write | Query orgId；Body 传**平铺 JSON** `{"jobId","orgId","shareOrgIds":[...]}`（撤销全部共享传 `[]`） | OpenAPI 误声明外层 `{request, userName}` 包装，真机实测收平铺 `JobShareRequest`；已实测共享→回查非空→传 `[]` 撤销→回查 `[]` | save-job-shares |
| POST | lakeMetadata/summary | `df-integration summary <org-id>` | read | Query orgId；Body 含 `jobId`（一键入湖作业） | data 返回 `total`/`metadataReady`/`canPrepare`/`canExecute`/`dispatcherEnabled` 及 7 种表状态计数（`WAITING`/`PENDING`/`RUNNING`/`SUCCESS`/`FAILED`/`MISSING`/`STALE`） | lake-metadata-summary |
| POST | lakeMetadata/tables | `df-integration tables <org-id>` | read | Query orgId；Body 分页参数及 `jobId` | data 返回 `{rows:[{taskId,tableId,tableName,status,errorCode,errorMessage,errorDetail,refreshedAt,error}], total}` | lake-metadata-tables |
| POST | lakeMetadata/refresh | `df-integration refresh <org-id>` | write | Query orgId；Body 含 `jobId`（按需含表范围） | data 返回 `{accepted, alreadyProcessing, requiresSave}`；异步触发入湖元数据刷新 | lake-metadata-refresh |
| POST | copyJob | `df-integration copy-job <org-id>` | write | Query orgId；Body 完整 Job；需要任务时使用实际 tasks | 成功提示不含新 ID；回查列表和任务列表，空 tasks 样本产生空任务副本，含 tasks 样本复制成功，因其他字段也不同，根因未确认 | copy-job |
| POST | deleteJob | `df-integration delete-job` | write | Body 完整目标 Job；本次无 query | 已验证离线测试副本删除及列表回查；不证明物理删除所有关联数据 | delete-job |
| POST | updateJobs | `df-integration update-jobs <org-id>` | write | Query orgId；Body Job 数组 | 单项备注变更已验证，不用列表空 tasks 更新有任务作业 | update-jobs |
| POST | updateRemark | `df-integration update-remark-1 <org-id>` | write | Query orgId；Body jobId、orgId、remark（注意重名后缀 `-1`） | 备注更新后回查成功 | update-remark |
| POST | exportJobs | `df-integration export-job [--multi-file]` | read | Query multiFile=false（默认单文件）；Body Job 数组 | HTTP 200 返回原生 XLSX（ZIP 头 `504b`），不是 JSON；已实测导出后经 [upgrade](upgrade.md) `preLoadExcels` → `saveUpgradeJob` 往返导入恢复；多作业导出未测 | export-jobs |
| POST | testJob | `df-integration test-job` | write | Job 对象 | 空 tasks 样本业务失败，未验证整库/入湖调试成功 | test-job |
| POST | checkBatchAndStream | `df-integration check-batch-and-stream` | read | 完整 Job，tasks 来自任务列表 | 含 tasks 样本 data=true；空 tasks 失败；与页面模式选择关联，模式语义以目标版本为准 | create-schedule |
| POST | createSchedule | `df-integration create-schedule` | write | Job 含 tasks、executionModes、workCluster | 同时使用 STREAMING、BATCH 的样本重复键失败；未验证直接创建成功 | create-schedule |
| POST | batchCreateSchedule | `df-integration batch-create-schedule <org-id>` | write | Body 含 executionModes、workCluster、jobList（列表页 Job 数组，**`tasks` 必须保持 `[]`**） | 单作业 BATCH 实测创建离线调度成功，成功提示不含新 ID，按调度列表回查；**严禁向 `jobList[].tasks` 预填 `getTaskDetails.data`**，否则后端重复生成 2 条同 `taskId` 的 `scheduleTasks` 导致 `getScheduleJob`/`deleteScheduleJob` 报 `10001: Duplicate key EtlTask` | batch-create-schedule |
| POST | singleCreateSchedule | `df-integration single-create-schedule` | write | 目标 Job 对象 | 无任务且无调度的样本失败；有效输入未验证 | single-create-schedule |
| POST | /dataintegration/api/v1/tagJob/create | `df-integration create <org-id>` | write | 契约：Query orgId；Body `TagJobCreateRequest`（`jobName`/`topicId`/`productId`/`targetDatasourceId`/`targetSchemaName`/`targetTables`/`tasks`/`executionModes`/`remark`，不含来源库） | 契约返回 `JobDetail`；标签作业专属新建接口（不走 `saveJob`），仅契约核对、待真机实测 | — |
| POST | /dataintegration/api/v1/tagJob/update | `df-integration update <org-id>` | write | 契约：Query orgId；Body `TagJobCreateRequest`（含 `jobId` 及已有 `tasks[].taskId`） | 契约返回 `JobDetail`；标签作业专属更新接口，仅契约核对、待真机实测 | — |

集成作业加入调度的结果应通过 [schedule](schedule.md) 回查；集成作业 ID 与调度作业 ID 不可混用。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
