# DF Integration Restish 全量命令目录

> 契约：DataIntegration Api Docs（版本 `3.2.1`，共 277 个 `/api/v1/` 操作，Restish 顶层可见 276 个命令；另有 1 个 `deprecated`操作在顶层 `--help` 中隐藏）<br>
> 来源：内置快照 `references/openapi/openapi.json`<br>
> 刷新方式：`node "<skill-dir>/scripts/df-catalog.mjs"`（使用外部契约时传 `--spec <openapi.json>`）<br>
> 一致性校验：`node "<skill-dir>/scripts/df-catalog.mjs" --check`（核对文档标注命令与契约路由是否一致）<br>
> 单命令参数详情：`restish --rsh-config "<session>" --rsh-profile task df-integration <command> --help`

以下为 Restish v2.3.0 对当前 Integration 契约生成的全量顶层可见命令快照。执行调用时须经由 `df-call.mjs` 传入 `-- df-integration <command> ...`（详见 [Restish 调用方法](restish.md)）。标记 `deprecated` 的操作在顶层 `--help` 中隐藏且执行会向 `stdout` 输出弃用警告污染 JSON 响应，应走原生 HTTP；Frame 认证与数据源接口不在此列表内，分别见 [authentication.md](authentication.md) 与 [datasource.md](datasource.md)。

```text
DataIntegration Api Docs

Usage:
  restish df-integration [flags]
  restish df-integration [command]

Examples:
  restish df-integration get-detail <job-id> <task-id> <step-id> <org-id>
  restish df-integration save <job-id> <task-id> <step-id> <org-id> 'operator: string, request{changeDescription: string, saveRequestId: string, sqlHash: string, sqlText: string, versionId: 1, versionNo: 1}'
  restish df-integration select-target <job-id> <task-id> <step-id> <org-id> 'operator: string, request{analysisRequestId: string, selectedTarget: string, sqlHash: string, versionId: 1}'

tag-sql-controller
  analyze                            POST /dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/analysis
  get-detail                         GET /dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}
  get-version                        GET /dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/versions/{versionId}
  list-versions                      GET /dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/versions
  save                               PUT /dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}
  select-target                      PUT /dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/target

UPGRADE
  adapt-metadata-case                POST /dataintegration/api/v1/upgrade/adaptMetadataCase
  pre-load-excels                    POST /dataintegration/api/v1/upgrade/preLoadExcels
  save-upgrade-job                   POST /dataintegration/api/v1/upgrade/saveUpgradeJob

Task
  copy-task                          POST /dataintegration/api/v1/task/copyTask
  create-step-template               POST /dataintegration/api/v1/task/createStepTemplate
  delete-task                        POST /dataintegration/api/v1/task/deleteTask
  generate-mapping                   POST /dataintegration/api/v1/task/generateMapping
  generate-sql                       POST /dataintegration/api/v1/task/generateSql
  get-task-detail                    POST /dataintegration/api/v1/task/getTaskDetail
  get-task-details                   POST /dataintegration/api/v1/task/getTaskDetails
  get-task-logs                      POST /dataintegration/api/v1/task/getTaskLogs
  load-task-table                    POST /dataintegration/api/v1/task/reloadTaskTable
  nlp-sql-debug                      POST /dataintegration/api/v1/task/nlpSqlDebug
  nlp-test                           POST /dataintegration/api/v1/task/nlpRuleTest
  preview                            POST /dataintegration/api/v1/task/preview
  preview-execute                    POST /dataintegration/api/v1/task/previewExecute
  preview-task-sql                   POST /dataintegration/api/v1/task/previewTaskSql
  query-base-data-firm-names         POST /dataintegration/api/v1/task/queryBaseDataFirmNames
  query-base-data-system-names       POST /dataintegration/api/v1/task/queryBaseDataSystemNames
  query-domain-list                  POST /dataintegration/api/v1/task/queryDomainList
  query-org                          POST /dataintegration/api/v1/task/queryOrg
  query-plat                         POST /dataintegration/api/v1/task/queryPlat
  query-plat-domain                  POST /dataintegration/api/v1/task/queryPlatDomain
  query-value-mapping-meta           POST /dataintegration/api/v1/task/queryValueMappingMeta
  reload-task-step                   POST /dataintegration/api/v1/task/reloadTaskStep
  save-task-datax                    POST /dataintegration/api/v1/task/saveTaskDatax
  save-task-df                       POST /dataintegration/api/v1/task/saveTaskDf
  save-task-procedure                POST /dataintegration/api/v1/task/saveTaskProcedure
  save-task-shell                    POST /dataintegration/api/v1/task/saveTaskShell
  save-task-sql                      POST /dataintegration/api/v1/task/saveTaskSql
  sql-input-convert                  POST /dataintegration/api/v1/task/sqlInputConvert
  stop-task                          POST /dataintegration/api/v1/task/stopTask
  test-data-x-task                   POST /dataintegration/api/v1/task/testDataXTask
  test-df-task                       POST /dataintegration/api/v1/task/testDfTask
  test-shell-task                    POST /dataintegration/api/v1/task/testShellTask
  test-sql-task                      POST /dataintegration/api/v1/task/testSqlTask
  test-task                          POST /dataintegration/api/v1/task/testTask

tag-job-controller
  create                             POST /dataintegration/api/v1/tagJob/create
  update                             POST /dataintegration/api/v1/tagJob/update

调度作业
  create-to-schedule-job             POST /dataintegration/api/v1/schedule/createToScheduleJob
  cron-translate                     POST /dataintegration/api/v1/schedule/cronTranslate
  delete-schedule-job                POST /dataintegration/api/v1/schedule/deleteScheduleJob
  delete-schedule-task               POST /dataintegration/api/v1/schedule/deleteScheduleTask
  execute-once                       POST /dataintegration/api/v1/schedule/executeOnce
  force-start-task                   POST /dataintegration/api/v1/schedule/forceStartTask
  get-etl-parameters                 POST /dataintegration/api/v1/schedule/getEtlParameters
  get-execute-param                  POST /dataintegration/api/v1/schedule/getExecuteParam
  get-execute-settings               POST /dataintegration/api/v1/schedule/getExecuteSettings
  get-job-debug-logs                 POST /dataintegration/api/v1/schedule/getJobDebugLogs
  get-schedule-child                 POST /dataintegration/api/v1/schedule/getScheduleChild
  get-schedule-job                   POST /dataintegration/api/v1/schedule/getScheduleJob
  get-schedule-tree                  POST /dataintegration/api/v1/schedule/getScheduleTree
  get-task-execute-settings          POST /dataintegration/api/v1/schedule/getTaskExecuteSettings
  modify-priority                    POST /dataintegration/api/v1/schedule/modifyPriority
  page-etl-schedule-job              POST /dataintegration/api/v1/schedule/pageEtlScheduleJob
  page-task-group-queue              POST /dataintegration/api/v1/schedule/pageTaskGroupQueue
  save-schedule-http-job             POST /dataintegration/api/v1/schedule/saveScheduleHttpJob
  save-schedule-job                  POST /dataintegration/api/v1/schedule/saveScheduleJob
  save-schedule-task                 POST /dataintegration/api/v1/schedule/saveScheduleTask
  schedule-check-online              POST /dataintegration/api/v1/schedule/scheduleCheckOnline
  schedule-job-offline               POST /dataintegration/api/v1/schedule/scheduleJobOffline
  schedule-job-online-set            POST /dataintegration/api/v1/schedule/scheduleJobOnlineSet
  schedule-online                    POST /dataintegration/api/v1/schedule/scheduleOnline
  schedule-task-offline              POST /dataintegration/api/v1/schedule/scheduleTaskOffline
  schedule-task-online-set           POST /dataintegration/api/v1/schedule/scheduleTaskOnlineSet
  set-schedule-topics                POST /dataintegration/api/v1/schedule/setScheduleTopics
  tag-online                         POST /dataintegration/api/v1/schedule/tagOnline
  test-execute-job                   POST /dataintegration/api/v1/schedule/testExecuteJob
  trans-job-to-schedule-job          POST /dataintegration/api/v1/schedule/transJobToScheduleJob
  update-remark                      POST /dataintegration/api/v1/schedule/updateRemark

slice-execution-controller
  execute-once-by-slices             POST /dataintegration/api/v1/schedule/executeOnceBySlices
  get-slice-plan                     GET /dataintegration/api/v1/schedule/slicePlans/{planId}

SCHEDULEMONITOR_TAG
  do-task-execute                    POST /dataintegration/api/v1/monitor/doTaskExecute
  do-task-stop                       POST /dataintegration/api/v1/monitor/doTaskStop
  get-lastest-task-instance          POST /dataintegration/api/v1/monitor/getLastestTaskInstance
  get-schedule-job-count             POST /dataintegration/api/v1/monitor/getScheduleJobCount
  get-schedule-task-count            POST /dataintegration/api/v1/monitor/getScheduleTaskCount
  get-schedule-task-state-map        POST /dataintegration/api/v1/monitor/getScheduleTaskStateMap
  get-schedule-task-status-count-map POST /dataintegration/api/v1/monitor/getScheduleTaskStatusCountMap
  query-schedule-monitor-list        POST /dataintegration/api/v1/monitor/queryScheduleMonitorList
  stream-job-page                    POST /dataintegration/api/v1/monitor/pageTaskInstance

MIGRATION
  get-df-jobs                        POST /dataintegration/api/v1/migrate/dfJobs
  get-odr-jobs                       POST /dataintegration/api/v1/migrate/odrJobs
  migrate                            POST /dataintegration/api/v1/migrate/trigger
  migrate-1                          POST /dataintegration/api/v1/migrate/log

LOGCENTER_TAG
  batch-job-page                     POST /dataintegration/api/v1/log/batchJobPage
  clean-logs                         POST /dataintegration/api/v1/log/cleanLogs
  delete-process-instance            POST /dataintegration/api/v1/log/deleteProcessInstance
  delete-process-instances           POST /dataintegration/api/v1/log/deleteProcessInstances
  delete-task-instances              POST /dataintegration/api/v1/log/deleteTaskInstances
  download-log                       POST /dataintegration/api/v1/log/downloadLog
  execute                            POST /dataintegration/api/v1/log/execute
  force-task-success                 POST /dataintegration/api/v1/log/forceTaskSuccess
  get-job-log-detail                 POST /dataintegration/api/v1/log/getJobLogDetail
  get-job-logs                       POST /dataintegration/api/v1/log/getJobLogs
  get-stream-logs                    POST /dataintegration/api/v1/log/getStreamLogs
  get-sub-process-task-instances     POST /dataintegration/api/v1/log/getSubProcessTaskInstances
  get-task-instances                 POST /dataintegration/api/v1/log/getTaskInstances
  get-task-logs-1                    POST /dataintegration/api/v1/log/getTaskLogs
  read-log                           POST /dataintegration/api/v1/log/readLog
  stop-stream-task                   POST /dataintegration/api/v1/log/stopStreamTask
  stream-job-page-1                  POST /dataintegration/api/v1/log/streamJobPage

knowledge
  get-adapter-options                POST /dataintegration/api/v1/knowledge/getAdapterOptions
  get-dk-cluster-manager             GET /dataintegration/api/v1/knowledge/getDkClusterManager/{id}
  get-dk-datasource                  GET /dataintegration/api/v1/knowledge/getDkDatasource/{id}
  get-firm-configs                   POST /dataintegration/api/v1/knowledge/getFirmConfigs
  get-job-adapter-relations          POST /dataintegration/api/v1/knowledge/getJobAdapterRelations
  get-sys-configs                    POST /dataintegration/api/v1/knowledge/getSysConfigs
  import-knowledge                   POST /dataintegration/api/v1/knowledge/import
  list-dk-cluster-manager            POST /dataintegration/api/v1/knowledge/listDkClusterManager
  list-dk-datasource                 POST /dataintegration/api/v1/knowledge/listDkDatasource
  list-dk-job                        POST /dataintegration/api/v1/knowledge/listDkJob
  save-job-adapter-relations         POST /dataintegration/api/v1/knowledge/saveJobAdapterRelations

jvm-info-controller
  query-all-per-rec-input-settings   POST /dataintegration/api/v1/jvmInfo
  query-jar-infos                    POST /dataintegration/api/v1/jarInfo

job
  batch-create-schedule              POST /dataintegration/api/v1/job/batchCreateSchedule
  check-batch-and-stream             POST /dataintegration/api/v1/job/checkBatchAndStream
  check-big-data-job                 POST /dataintegration/api/v1/job/checkBigDataJob
  copy-job                           POST /dataintegration/api/v1/job/copyJob
  create-schedule                    POST /dataintegration/api/v1/job/createSchedule
  delete-job                         POST /dataintegration/api/v1/job/deleteJob
  export-job                         POST /dataintegration/api/v1/job/exportJobs
  get-job-detail                     POST /dataintegration/api/v1/job/getJobDetail
  get-job-details                    POST /dataintegration/api/v1/job/getJobDetails
  page-etl-job                       POST /dataintegration/api/v1/job/pageEtlJob
  save-job                           POST /dataintegration/api/v1/job/saveJob
  single-create-schedule             POST /dataintegration/api/v1/job/singleCreateSchedule
  test-job                           POST /dataintegration/api/v1/job/testJob
  update-jobs                        POST /dataintegration/api/v1/job/updateJobs
  update-remark-1                    POST /dataintegration/api/v1/job/updateRemark

作业共享管理
  get-job-shares                     GET /dataintegration/api/v1/job/getJobShares
  save-job-shares                    POST /dataintegration/api/v1/job/saveJobShares

lake-metadata-controller
  refresh                            POST /dataintegration/api/v1/job/lakeMetadata/refresh
  summary                            POST /dataintegration/api/v1/job/lakeMetadata/summary
  tables                             POST /dataintegration/api/v1/job/lakeMetadata/tables

INIT_WIZARD
  cancel-self-check                  Step4 取消作业自检
  download-env-system-template       POST /dataintegration/api/v1/init-wizard/env-system/template/download
  get-env-condition                  Step1 查询环境登记
  import-excel                       POST /dataintegration/api/v1/init-wizard/importExcel
  parse-env-system                   POST /dataintegration/api/v1/init-wizard/env-system/parse
  preview-base-data                  Step3 基础数据预览
  preview-schedule                   Step5 调度配置预览
  quality-rules                      Step6 质控规则查询
  query-rule-infos                   Step6 查询规则初始化信息
  query-self-check-log               POST /dataintegration/api/v1/init-wizard/self-check/queryLog
  resolve-systems-by-menus-and-sys   POST /dataintegration/api/v1/init-wizard/env-condition/systems
  save-base-data                     Step3 保存基础数据
  save-base-data-cluster             Step3 逐条保存集群
  save-base-data-datasource          Step3 逐条保存数据源
  save-base-data-parameter           Step3 逐条保存变量
  save-env-condition                 Step1 保存环境登记
  self-check-progress                Step4 查询自检进度
  start-self-check                   Step4 启动作业自检
  test-base-data-datasource          Step3 测试数据源连接

INIT_WIZARD_FLOW
  abandon-draft                      放弃当前草稿
  compute-preview                    Step2 完整预览计算
  confirm-preview                    Step2 确认预览
  confirm-self-check-risk            Step4 确认作业级自检风险
  query-preview-jobs                 Step2 分页查询预览作业
  restore-schedule-overrides         Step5 查询 Cron 覆盖值
  retry-save                         Step7 重试失败作业或质控子项
  save-progress                      Step7 查询最终保存进度
  save-schedule-overrides            Step5 保存 Cron 覆盖值
  start-save                         Step7 幂等启动最终保存
  task-details                       Step2 懒加载作业 task 详情

INIT_WIZARD_REVISION
  close-incomplete                   显式关闭未完整修订
  draft                              创建或恢复活动草稿
  knowledge-version                  GET /dataintegration/api/v1/init-wizard/revision/target-platform/version
  status                             查询当前修订状态

ENV_TAG
  delete-df-cluster-manager-by-id    POST /dataintegration/api/v1/env/deleteDfClusterManagerById
  delete-worker-group-by-id          POST /dataintegration/api/v1/env/deleteWorkerGroupById
  get-df-cluster-manager-by-id       POST /dataintegration/api/v1/env/getDfClusterManagerById
  get-df-cluster-managers            POST /dataintegration/api/v1/env/getDfClusterManagers
  get-normal-alert-groups            POST /dataintegration/api/v1/env/getNormalAlertGroups
  get-task-groups                    POST /dataintegration/api/v1/env/getTaskGroups
  get-worker-address-list            POST /dataintegration/api/v1/env/getWorkerAddressList
  get-worker-group-list              POST /dataintegration/api/v1/env/getWorkerGroupList
  get-worker-groups                  POST /dataintegration/api/v1/env/getWorkerGroups
  page-df-cluster-manager            POST /dataintegration/api/v1/env/pageDfClusterManager
  page-task-group                    POST /dataintegration/api/v1/env/pageTaskGroup
  page-worker-group                  POST /dataintegration/api/v1/env/pageWorkerGroup
  query-all-group                    POST /dataintegration/api/v1/env/queryAllGroup
  save-df-cluster-manager            POST /dataintegration/api/v1/env/saveDfClusterManager
  save-task-group                    POST /dataintegration/api/v1/env/saveTaskGroup
  save-worker-group                  POST /dataintegration/api/v1/env/saveWorkerGroup
  set-default-cluster-by-id          POST /dataintegration/api/v1/env/setDefaultClusterById
  update-task-group-status           POST /dataintegration/api/v1/env/updateTaskGroupStatus

调度dag
  execute-task                       POST /dataintegration/api/v1/dag/executeTask
  get-process-instance-dag           POST /dataintegration/api/v1/dag/getProcessInstanceDag

COMMON_TAG
  get-engine-job-json                GET /dataintegration/api/v1/common/getEngineJobJson/{appLink}
  get-stream-task-execution-status   POST /dataintegration/api/v1/common/getStreamTaskExecutionStatus
  get-task-execution-status          POST /dataintegration/api/v1/common/getTaskExecutionStatus
  get-workflow-execution-status      POST /dataintegration/api/v1/common/getWorkflowExecutionStatus

caliber
  get-caliber-lineage                POST /dataintegration/api/v1/caliber/getCaliberLineage
  get-node-jobs                      POST /dataintegration/api/v1/caliber/getNodeJobs
  save-caliber-lineage               POST /dataintegration/api/v1/caliber/saveCaliberLineage
  save-node-jobs                     POST /dataintegration/api/v1/caliber/saveNodeJobs
  search-node-jobs                   POST /dataintegration/api/v1/caliber/searchNodeJobs

BASIC_TAG
  analysis-kafka-node                POST /dataintegration/api/v1/basic/analysisKafkaNode
  del-topic                          POST /dataintegration/api/v1/basic/delTopic
  delete-etl-parameter-by-id         POST /dataintegration/api/v1/basic/deleteEtlParameterById
  delete-etl-product-by-id           POST /dataintegration/api/v1/basic/deleteEtlProductById
  delete-msg-source                  POST /dataintegration/api/v1/basic/deleteMsgSource
  delete-nlp-source                  POST /dataintegration/api/v1/basic/deleteNlpSource
  delete-template                    POST /dataintegration/api/v1/basic/deleteTemplate
  get-columns                        POST /dataintegration/api/v1/basic/getColumns
  get-etl-parameters-1               POST /dataintegration/api/v1/basic/getEtlParameters
  get-etl-product-by-id              POST /dataintegration/api/v1/basic/getEtlProductById
  get-etl-products                   POST /dataintegration/api/v1/basic/getEtlProducts
  get-id                             POST /dataintegration/api/v1/basic/getId
  get-offset-types                   POST /dataintegration/api/v1/basic/getOffsetTypes
  get-parameter-scope                POST /dataintegration/api/v1/basic/getParameterScope
  get-schemas                        POST /dataintegration/api/v1/basic/getSchemas
  get-sys-orgs                       POST /dataintegration/api/v1/basic/getSysOrgs
  get-tables                         POST /dataintegration/api/v1/basic/getTables
  get-tenant-list                    POST /dataintegration/api/v1/basic/getTenantList
  get-topic-tree                     POST /dataintegration/api/v1/basic/getTopicTree
  list                               POST /dataintegration/api/v1/basic/functionList
  list-group                         POST /dataintegration/api/v1/basic/functionListGroup
  page-etl-parameter                 POST /dataintegration/api/v1/basic/pageEtlParameter
  page-etl-product                   POST /dataintegration/api/v1/basic/pageEtlProduct
  page-msg-source                    POST /dataintegration/api/v1/basic/pageMsgSource
  page-msg-template                  POST /dataintegration/api/v1/basic/pageMsgTemplate
  page-nlp-source                    POST /dataintegration/api/v1/basic/pageNlpSource
  save-etl-parameter                 POST /dataintegration/api/v1/basic/saveEtlParameter
  save-etl-product                   POST /dataintegration/api/v1/basic/saveEtlProduct
  save-msg-source                    POST /dataintegration/api/v1/basic/saveMsgSource
  save-nlp-source                    POST /dataintegration/api/v1/basic/saveNlpSource
  save-template                      POST /dataintegration/api/v1/basic/saveTemplate
  save-topic                         POST /dataintegration/api/v1/basic/saveTopic
  select-sys-dict-datas              POST /dataintegration/api/v1/basic/selectSysDictDatas
  update-etl-parameter               POST /dataintegration/api/v1/basic/updateEtlParameter
  update-topic                       POST /dataintegration/api/v1/basic/updateTopic

APP_MONITOR_TAG
  get-database-state                 GET /dataintegration/api/v1/appmonitor/databases
  list-server                        GET /dataintegration/api/v1/appmonitor/{nodeType}

inspection-controller
  get-inspection-info                PUT /dataintegration/api/v1/inspection/getInspectionInfo
  get-inspection-info-1              GET /dataintegration/api/v1/inspection/getInspectionInfo
  get-inspection-info-2              PATCH /dataintegration/api/v1/inspection/getInspectionInfo
  get-inspection-info-3              HEAD /dataintegration/api/v1/inspection/getInspectionInfo
  get-inspection-info-4              DELETE /dataintegration/api/v1/inspection/getInspectionInfo
  get-inspection-info-5              POST /dataintegration/api/v1/inspection/getInspectionInfo
  get-inspection-info-6              OPTIONS /dataintegration/api/v1/inspection/getInspectionInfo
  get-schedule-job-tree              PUT /dataintegration/api/v1/inspection/getScheduleJobTree
  get-schedule-job-tree-1            GET /dataintegration/api/v1/inspection/getScheduleJobTree
  get-schedule-job-tree-2            PATCH /dataintegration/api/v1/inspection/getScheduleJobTree
  get-schedule-job-tree-3            HEAD /dataintegration/api/v1/inspection/getScheduleJobTree
  get-schedule-job-tree-4            DELETE /dataintegration/api/v1/inspection/getScheduleJobTree
  get-schedule-job-tree-5            POST /dataintegration/api/v1/inspection/getScheduleJobTree
  get-schedule-job-tree-6            OPTIONS /dataintegration/api/v1/inspection/getScheduleJobTree
  join-inspection                    PUT /dataintegration/api/v1/inspection/joinInspection
  join-inspection-1                  GET /dataintegration/api/v1/inspection/joinInspection
  join-inspection-2                  PATCH /dataintegration/api/v1/inspection/joinInspection
  join-inspection-3                  HEAD /dataintegration/api/v1/inspection/joinInspection
  join-inspection-4                  DELETE /dataintegration/api/v1/inspection/joinInspection
  join-inspection-5                  POST /dataintegration/api/v1/inspection/joinInspection
  join-inspection-6                  OPTIONS /dataintegration/api/v1/inspection/joinInspection
  remove-inspection                  PUT /dataintegration/api/v1/inspection/removeInspection
  remove-inspection-1                GET /dataintegration/api/v1/inspection/removeInspection
  remove-inspection-2                PATCH /dataintegration/api/v1/inspection/removeInspection
  remove-inspection-3                HEAD /dataintegration/api/v1/inspection/removeInspection
  remove-inspection-4                DELETE /dataintegration/api/v1/inspection/removeInspection
  remove-inspection-5                POST /dataintegration/api/v1/inspection/removeInspection
  remove-inspection-6                OPTIONS /dataintegration/api/v1/inspection/removeInspection
  save-inspection                    PUT /dataintegration/api/v1/inspection/saveInspection
  save-inspection-1                  GET /dataintegration/api/v1/inspection/saveInspection
  save-inspection-2                  PATCH /dataintegration/api/v1/inspection/saveInspection
  save-inspection-3                  HEAD /dataintegration/api/v1/inspection/saveInspection
  save-inspection-4                  DELETE /dataintegration/api/v1/inspection/saveInspection
  save-inspection-5                  POST /dataintegration/api/v1/inspection/saveInspection
  save-inspection-6                  OPTIONS /dataintegration/api/v1/inspection/saveInspection

Flags:
General Options
  -h, --help   help for df-integration

Global Flags:
General Options
      --help-all            Show all inherited Restish flags in help
      --rsh-config string   Path to the restish config file (overrides RSH_CONFIG and the platform default)
  -v, --rsh-verbose count   Verbose output: -v shows request/response headers, -vv adds TLS details

Use "restish df-integration --help-all" to show every Restish global flag.

Use "restish df-integration [command] --help" for more information about a command.
```
