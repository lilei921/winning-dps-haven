# 调度作业与任务

已实测网关路径前缀：`/dataintegration/api/v1/schedule/`。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

调度作业 id 与来源集成 jobId 不同；scheduleTasks[].id 是调度任务 ID，taskId 是集成任务 ID。内嵌 task 可交给 getTaskDetail。列表中的空 scheduleTasks、relations 不能证明无子任务。作业转换入口另见 [job](job.md)。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | pageEtlScheduleJob | `df-integration page-etl-schedule-job <org-id>` | read | 分页 Body，样本按作业名称查询或 {} | data 调度作业数组；count 与分页边界未完整验证 | page-schedule-job |
| POST | getScheduleJob | `df-integration get-schedule-job` | read | Body 调度作业 id、orgId | data 完整调度作业，含 scheduleTasks、relations；不能使用集成 jobId | get-schedule-job |
| POST | getScheduleChild | `df-integration get-schedule-child` | read | Body 调度作业 id、orgId 或完整列表对象 | data 含任务与子项关系；同名字段值可能与详情不同 | get-schedule-child |
| POST | getScheduleTree | `df-integration get-schedule-tree <org-id>` | read | Body {} | data 树数组 | get-schedule-tree |
| POST | getTaskExecuteSettings | `df-integration get-task-execute-settings <current-org-id>` | write | Body 调度任务 id、orgId | data 为父调度作业，而非单 Task；源码提示可能修复重复 JobRun，现场未确认 | get-task-execute-settings |
| POST | getExecuteSettings | `df-integration get-execute-settings <current-org-id>` | write | Body 调度作业 id、orgId | data 父调度作业及执行设置；同样存在源码提示的可能修复 JobRun 副作用 | get-execute-settings |
| POST | getExecuteParam | `df-integration get-execute-param` | read | 完整 scheduleTasks[] 对象 | data 为 JSON 字符串，含 connections、steps、hops、jobRun 等；连接密码可能非空，敏感处理 | get-execute-param |
| POST | getEtlParameters | `df-integration get-etl-parameters` | read | 完整调度作业对象 | data 数组，样本为空；非空结构未验证 | schedule-get-etl-parameters |
| POST | saveScheduleJob | `df-integration save-schedule-job <org-id>` | write | getScheduleJob.data 完整对象及 scheduleTasks、relations | 原值保存成功、多个时间字段变化；回读详情 | save-schedule-job |
| POST | saveScheduleTask | `df-integration save-schedule-task <org-id>` | write | 完整 scheduleTasks[] 对象 | 原值保存成功，更新时间变化 | save-schedule-task |
| POST | cronTranslate | `df-integration cron-translate` | read | Body second、minute、hour、day、month、week、year（字符串） | data 翻译字符串；不证明触发时间 | cron-translate |
| POST | scheduleCheckOnline | `df-integration schedule-check-online` | read | 完整调度作业详情 | data 空数组的样本不能证明全部上线条件满足 | schedule-check-online |
| POST | scheduleJobOnlineSet | `df-integration schedule-job-online-set` | read | 完整调度作业详情 | data 父作业上线设置，样本父级 checkOnline=1、子项均 0 | schedule-job-online-set |
| POST | scheduleTaskOnlineSet | `df-integration schedule-task-online-set` | read | 完整调度任务对象 | data 父作业上线设置，样本子项仍全 0 | schedule-task-online-set |
| POST | scheduleOnline | `df-integration schedule-online` | write | 上线设置完整对象，设置所需任务 checkOnline | 全未勾选失败；单任务 checkOnline=1 实测成功，回查父作业及该任务 ONLINE；核对 Cron | schedule-online |
| POST | executeOnce | `df-integration execute-once` | write | 执行设置，样本选择一项，commandParam、extendParams 为字符串 {} | 提交成功，未能完整关联实例及终态 | execute-once |
| POST | testExecuteJob | `df-integration test-execute-job` | write | 作业执行设置，样本 runType=3 | 提交成功；本地源码可能重载父作业并将所有任务 checkOnline=1，现场未核实 | test-execute-job |
| POST | jobDebug | `post /dataintegration/api/v1/schedule/jobDebug` | write | 作业执行设置，样本 runType=3（内置 OpenAPI 标记 `deprecated`，Restish 顶层 `--help` 隐藏该命令且执行会向 `stdout` 输出弃用警告污染 JSON 响应，须走原生 HTTP） | 提交成功；本地接口标记 deprecated，现场未核实，优先核实当前有效契约 | job-debug |
| POST | getJobDebugLogs | `df-integration get-job-debug-logs` | read | Body 调度作业 id、orgId | data 调试记录；曾观察 STOP、RUNNING_EXECUTION，不能仅凭列表将实例关联到某次提交 | get-job-debug-logs |
| POST | pageTaskGroupQueue | `df-integration page-task-group-queue` | read | Body index、size、key；样本 key.processName 筛选 | data 队列记录、count；id 为队列 ID，与 taskId、流程实例 ID 不同 | page-task-group-queue |
| POST | modifyPriority | `df-integration modify-priority <id> <priority> <org-id>` | write | Query 队列 id、priority、orgId，无 Body（传 `-`） | 样本非隶属机构无权限失败，成功路径未验证 | modify-priority |
| POST | forceStartTask | `df-integration force-start-task <id> <org-id>` | write | Query 队列 id、orgId，无 Body（传 `-`） | 样本非隶属机构无权限失败，成功路径未验证 | force-start-task |
| POST | transJobToScheduleJob | `df-integration trans-job-to-schedule-job <org-id>` | write | 集成 Job 含 tasks、executionModes、workCluster | data 调度作业数组；样本已有 BATCH 调度，未确认新建/持久化副作用 | trans-job-to-schedule-job |
| POST | createToScheduleJob | `df-integration create-to-schedule-job <org-id>` | write | 集成 Job 含 tasks、executionModes、workCluster | 已有 BATCH 调度再次提交成功，回查 ID 未变；首次创建未验证 | create-to-schedule-job |
| POST | setScheduleTopics | `df-integration set-schedule-topics <org-id>` | write | Body 数组，元素 id、orgId、topicId | 实际写入，样本原值回查成功 | set-schedule-topics |
| POST | updateRemark | `df-integration update-remark <org-id>` | write | Body jobId（调度作业 ID）、orgId、remark | 样本原值写入成功 | schedule-update-remark |
| POST | tagOnline | `df-integration tag-online` | write | Body releaseFlag、remark、scheduleJobs 数组 | 备注标记不等于真实上线，独立字段回查未保存 | tag-online |
| POST | scheduleJobOffline | `df-integration schedule-job-offline` | write | 完整调度作业详情 | 实测父作业和任务 OFFLINE；Cron 仍存在，运行中实例影响未验证 | schedule-job-offline |
| POST | scheduleTaskOffline | `df-integration schedule-task-offline` | write | 完整调度任务对象 | 已离线任务调用成功；在线到离线转换未验证 | schedule-task-offline |
| OPTIONS | saveScheduleHttpJob | `options /dataintegration/api/v1/schedule/saveScheduleHttpJob?orgId=<org-id>` | read | Query orgId，无业务 Body（传 `-`）；仅探测路由 | Allow: POST,OPTIONS，未执行 POST | save-schedule-http-job |
| POST | saveScheduleHttpJob | `df-integration save-schedule-http-job <org-id>` | write | 契约 Query orgId、Body ScheduleJobDto | 仅有契约及 OPTIONS 路由证据；用户明确未测试 POST，不视为已验证保存能力 | save-schedule-http-job |
| POST | deleteScheduleTask | `df-integration delete-schedule-task` | write | 无 Query；Body 为 `getScheduleChild`/`getScheduleJob` 返回的单条 `scheduleTasks[]` 对象 | 实测删除调度子任务成功（`data="成功！"`）；用于清理重复子任务或删除单条调度任务 | delete-schedule-task |
| POST | deleteScheduleJob | `df-integration delete-schedule-job` | write | 无 Query；Body 为目标调度作业对象 | 实测删除离线调度作业成功并经列表回查剩余 0 条；若调度下存在重复 `taskId` 子任务会报 `10001: Duplicate key EtlTask`，需先经 `getScheduleChild` + `deleteScheduleTask` 清理子任务后再删 | delete-schedule-job |

## 调度配置枚举（前端与 OpenAPI 核实）

| 字段 | 枚举值与含义 | 说明 |
|---|---|---|
| `executionMode` | `BATCH`（周期作业）、`STREAMING`（实时作业）、`MANUAL` | 调度执行模式 |
| `scheduleType` | `NORMAL`（周期/普通）、`REALTIME`（实时）、`WORKFLOW`（编排） | 调度作业类型 |
| `executionType` | `PARALLEL`（并行）、`SERIAL_WAIT`（串行等待）、`SERIAL_DISCARD`（串行抛弃）、`SERIAL_PRIORITY`（串行优先） | 并发执行策略 |
| `failureStrategy` | `CONTINUE`（继续）、`END`（结束） | 任务失败策略 |
| `warningType` | `NONE`（都不发）、`ALL`（成功或失败都发）、`SUCCESS`、`FAILURE`、`GLOBAL` | 通知策略（前端表单常用 `NONE`/`ALL`） |
| `processInstancePriority` / `taskPriority` | `HIGHEST`、`HIGH`、`MEDIUM`、`LOW`、`LOWEST` | 调度/任务优先级 |
| `startMode` | `LATEST`（增量）、`INITIAL`（全量）、`RECOVER`（快照恢复） | 实时同步启动模式（一键入湖/整库同步适用） |
| `timeoutFlag` / `timeoutNotifyStrategy` | `CLOSE`/`OPEN`；`WARN`（告警）、`FAILED`（失败）、`WARNFAILED`（失败并告警） | 超时开关与通知策略 |

动态选项接口：租户 `basic/getTenantList`、时间偏移 `basic/getOffsetTypes`（见 [metadata](metadata.md)），工作组 `env/getWorkerGroups`、告警组 `env/getNormalAlertGroups`、任务组 `env/getTaskGroups`、集群 `env/getDfClusterManagers`（见 [environment](environment.md)）。

## 调度状态的边界

上线、执行、调试、下线是不同操作，实际执行可能运行多个任务。上线后实测存在未确认来源的 Cron，流程实例停止后父作业仍 ONLINE；下线后 Cron 仍保留。停止运行实例不等于下线，提交成功不等于实例完成。跨接口实测会话：schedule-session；不得用历史状态替代当前回查。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
