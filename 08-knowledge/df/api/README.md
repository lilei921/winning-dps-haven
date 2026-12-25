# DataFactory API 调用说明

本文记录已梳理接口的调用顺序和数据传递关系，具体参数、调用示例及实测报文见各接口文档。

## 作业及任务查询

```text
pageEtlJob：查询作业列表
    ↓ 选择响应 data 数组中的一条作业对象
getTaskDetails：查询该作业下的任务列表
    ↓ 将任务响应 data 数组放入作业对象的 tasks
saveJob：保存作业及任务
```

1. 调用 [job/pageEtlJob](page-etl-job/README.md)，从响应的 `data` 数组中选择目标作业对象。`data` 是数组，传递给下一个接口的是其中的单条对象，例如 `data[0]`，而非整个数组或完整响应信封。
2. 调用 [task/getTaskDetails](get-task-details/README.md)，请求体以这条作业对象的数据结构为基础。请求中的 `id` 是作业 ID，`orgId` 是作业所属组织 ID；响应的 `data` 是该作业下的任务数组。
3. 调用 [job/saveJob](save-job/README.md) 时，将第 1 步的单条作业对象作为请求主体，并将第 2 步响应的 `data` 任务数组赋给 `tasks`。该接口实际写入，应先读取并确认当前数据；本次原值保存成功，保存后更新时间发生变化。

本次样本中，作业 ID 为 `542323719725056`，组织 ID 为 `490029647110144`，任务查询成功返回 6 条记录。可对照 [作业列表响应](page-etl-job/response.json) 和 [任务列表实际请求](get-task-details/request.json)。

页面采集的任务查询请求在作业对象基础上还包含 `keyId`、`hasChild`、`parentIndex`、`children`、`_X_ROW_CHILD` 等树节点字段。2026-12-11 约 14:21 对该作业另一次实测，将 `pageEtlJob` 的单条响应对象原样作为请求体、未附加这些树节点字段，也成功返回 6 条任务，见[请求和响应](get-task-details/README.md#直接使用作业查询结果)。仅传 `id` 或仅传 `id`、`orgId` 的两次实测均返回业务失败；具体原因及最小必需字段仍待验证，上述结论仅适用于本次样本。

将 `getTaskDetails` 返回的单条任务对象直接作为同一接口的请求体，实测返回 `success=false`，详情见[任务对象入参测试](get-task-details/README.md#以单条任务对象作为请求体)。

查询单个任务详情时，将 `getTaskDetails` 响应 `data` 数组中的单条任务对象传给 [task/getTaskDetail](get-task-detail/README.md)（接口名末尾没有 `s`）。该组合已实测成功，返回任务步骤和连接信息。

保存 DF 任务时，将 `getTaskDetail` 返回的 `data` 对象作为 [task/saveTaskDf](save-task-df/README.md) 的请求体。该接口实际写入任务；本次原样保存成功，但回查发现更新时间及步骤字段 ID 等发生变化。

测试任务时，也可将 `getTaskDetail` 返回的 `data` 对象传给 [task/testTask](test-task/README.md)。该接口实际提交测试运行；本次提交成功，任务实例最终为 `FAILURE`，需另查运行状态和日志。

查询运行实例时，将 `getTaskDetail` 返回的 `data` 对象传给 [task/getTaskLogs](get-task-logs/README.md)，从响应的实例数组查看 `state` 和实例 ID；日志正文需另行读取。

读取日志正文时，将 `getTaskLogs` 返回的实例 `id` 作为 [log/readLog](read-log/README.md) 的 `taskInstanceId`，并使用 `skipLineNum` 和 `limit` 分页；本次实测下一偏移为当前偏移加返回的 `lineNum`。

查询任务作用域的 ETL 参数时，可调用 [basic/getEtlParameters](get-etl-parameters/README.md)，传入组织、作业、任务 ID 及 `paramScope=TASK`。本次样本返回空数组，非空参数结构尚未验证。

生成任务 SQL 时，将 `getTaskDetail` 返回的 `data` 对象传给 [task/generateSql](generate-sql/README.md)；响应的 `data` 是 SQL 字符串，生成成功不代表已执行。

查询表字段时，可调用 [basic/getColumns](get-columns/README.md)，传入数据源 ID、Schema 和表名，返回字段元数据数组。

查询 Schema 下的表和视图时，可调用 [basic/getTables](get-tables/README.md)。本次环境中即使传入 `tableName` 也返回全部 11,443 项，不能依靠该参数筛选。

刷新任务步骤时，可将 `getTaskDetail` 响应 `data.stepList` 中的目标步骤对象传给 [task/reloadTaskStep](reload-task-step/README.md)。本次测试输出步骤，返回刷新后的字段和映射；未将响应再保存。

获取步骤模板时，可将 `getTaskDetails` 响应 `data` 数组中的单条任务对象传给 [task/createStepTemplate](create-step-template/README.md)；本次返回 15 个模板。

查询任务可选工作组时，可调用 [env/getWorkerGroups](get-worker-groups/README.md)。本次无请求体和空对象均返回 5 条工作组；返回地址不单独证明节点可用。

查询作业列表时，也可调用 [job/getJobDetails](get-job-details/README.md)。本次空对象返回 57 条，指定作业和组织 ID 返回 1 条；无请求体则业务失败。

查询单个作业及任务时，可将 `pageEtlJob` 返回的单条完整作业对象传给 [job/getJobDetail](get-job-detail/README.md)。本次返回作业对象及 6 条任务，任务详情仍需通过 `task/getTaskDetail` 查询；仅传 ID 返回空对象，仅传 ID 和组织 ID 遇到重复键错误。接口名末尾的 `s` 决定是 `getJobDetails` 还是 `getJobDetail`，不能混用。

加入调度时，页面批量入口 [job/batchCreateSchedule](batch-create-schedule/README.md) 接收执行模式、集群和作业对象数组；本次以 `BATCH` 模式成功创建调度，回查到 1 条离线调度作业。此前直接调用 [job/createSchedule](create-schedule/README.md) 返回重复键错误，原因尚未确认。

查询调度作业时，可先调用 [schedule/pageEtlScheduleJob](page-schedule-job/README.md) 获取列表，再将单条记录的调度作业 `id` 和 `orgId` 传给 [schedule/getScheduleJob](get-schedule-job/README.md) 或 [schedule/getScheduleChild](get-schedule-child/README.md)。本次详情和子项均返回 9 条调度任务；列表中的空任务数组不能代表没有任务。

需要查询调度任务关联的集成任务步骤时，可将 `getScheduleJob` 返回的单条 `scheduleTasks[].task` 对象传给 `task/getTaskDetail`；[本次样本](get-task-detail/README.md#从调度任务查询样本)成功返回 2 条步骤。调度任务 `id` 与集成任务 `taskId` 不同。

查询调度任务的执行设置时，可将 `getScheduleJob` 响应中单条调度任务的 `id` 和 `orgId` 传给 [schedule/getTaskExecuteSettings](get-task-execute-settings/README.md)。本次返回父调度作业及其 9 条任务；该接口本地源码可能修复重复 JobRun，调用前应确认环境。

保存调度作业时，本次将 `getScheduleJob` 返回的完整 `data` 对象提交给 [schedule/saveScheduleJob](save-schedule-job/README.md) 并成功回查。该接口实际写入，原值保存也改变了作业、任务及关系的时间字段。

其他调度接口的逐项实测见下方[接口资料](#接口资料)；跨接口的状态快照与测试过程见[调度补测会话记录](schedule-session/README.md)。用户停止实例后，测试调度已下线；现场 Cron 来源及各实例与请求的对应关系未确认。队列强制启动和优先级接口的实测请求均因权限提示失败。

2026-12-17～2026-12-18 基于 `df-api-service`（Restish + `df-call.mjs`）与 `df-etl-development` 的全链路端到端验收（新建作业、新建 `DF`/`DATAX`/`SQL`/`SHELL`/`PROCEDURE` 五类任务、从零拼 DF 画布与 `generateSql`、数据预览、`SQL`/`DF` 调试 `SUCCESS`、`getTaskLogs` + `readLog` 分页读日志、离线调度闭环及导出→删除→导入恢复往返）及脱敏样本见[端到端与多任务实测会话记录](e2e-verify-session/README.md)。

## 数据源维护

[dfDiDatasource 数据源接口](df-di-datasource/README.md)已按 Frame OpenAPI 的 8 个操作逐项实测：列表、集群、三种详情、连通性测试、保存和删除的成功路径均已完成。本次以 `HDW_greenplum` 为参考创建临时 Greenplum 数据源，保存后回查取得新 ID，随后仅删除该测试记录并确认列表不再返回。

`testConnection` 和 `save` 的密码需使用前端 AES-256-CBC Base64 格式；明文及详情返回的 `<WNSM4>` 密文直接提交均在本次测试中失败。`list` 请求中的 `model.name` 未产生筛选效果，保存和删除后的结果需在客户端按名称或 ID 回查。

## 认证与登录

```text
getHospitalInfo：查询当前用户可见的机构列表
    ↓ 选择目标机构的 dataId 作为 orgId
userLogin：使用前端加密后的密码登录
    ↓ 获得 portal_accessToken（HS512 JWT，约 24 小时）
业务接口：Authorization: datafactory@<token>，Accept-system-org: <orgId>
```

1. 登录前调用 [portal/login/getHospitalInfo](get-hospital-info/README.md)，从响应 `data` 数组选择机构 `dataId`。本次返回 23 项；未知 `userId` 返回空数组，不需要认证头。
2. 调用 [portal/login/userLogin](user-login/README.md)，密码按前端 AES-256-CBC 加密后提交。本次登录成功；`orgId` 为空或缺省仍成功，但业务接口的 `Accept-system-org` 仍需机构 ID。
3. 将返回的 `portal_accessToken` 放入 `Authorization: datafactory@<token>`，可重复调用业务接口；本次用其调用 `task/queryOrg` 返回 14 个组织。真实凭据不存入仓库，样本中的 token 已脱敏。

## 接口资料

| 接口 | 文档 | 用途 |
|---|---|---|
| `portal/login/getHospitalInfo` | [获取院区信息](get-hospital-info/README.md) | 登录前查询机构列表，本次返回 23 项 |
| `portal/login/userLogin` | [用户登录](user-login/README.md) | 加密密码登录，返回约 24 小时有效的 JWT |
| `dfDiDatasource/*` | [数据源维护](df-di-datasource/README.md) | 8 个操作成功实测；临时数据源已创建、回查并删除 |
| `job/checkBigDataJob` | [校验大数据作业](check-big-data-job/README.md) | 校验作业，本次返回空列表 |
| `job/getJobShares` | [查询作业共享](get-job-shares/README.md) | 查询指定作业共享记录 |
| `task/queryOrg` | [查询组织](query-org/README.md) | 查询组织列表 |
| `task/queryValueMappingMeta` | [查询值映射元数据](query-value-mapping-meta/README.md) | 查询值映射元数据 |
| `task/queryPlat` | [查询平台系统](query-plat/README.md) | 查询平台系统列表 |
| `task/queryPlatDomain` | [查询平台系统域](query-plat-domain/README.md) | 按平台系统查询域 |
| `task/queryDomainList` | [查询值域映射结果](query-domain-list/README.md) | 按系统和编码体系查询映射 |
| `task/queryBaseDataSystemNames` | [查询基础数据系统名称](query-base-data-system-names/README.md) | 本次业务失败，详见响应 |
| `task/queryBaseDataFirmNames` | [查询基础数据厂商名称](query-base-data-firm-names/README.md) | 本次业务失败，详见响应 |
| `task/generateMapping` | [生成字段映射](generate-mapping/README.md) | 基于任务详情生成映射 |
| `task/reloadTaskTable` | [刷新任务表元数据](reload-task-table/README.md) | 按任务步骤刷新表及字段 |
| `job/checkBatchAndStream` | [检查批流模式](create-schedule/README.md) | 已有不同作业请求的实测记录 |
| `job/copyJob` | [复制作业](copy-job/README.md) | 复制并回查作业及任务 |
| `job/deleteJob` | [删除作业](delete-job/README.md) | 删除本次测试副本并回查 |
| `job/exportJobs` | [导出作业](export-jobs/README.md) | 导出作业 Excel |
| `job/updateRemark` | [更新作业备注](update-remark/README.md) | 修改测试副本的备注 |
| `job/updateJobs` | [批量更新作业](update-jobs/README.md) | 修改测试副本并回查 |
| `job/singleCreateSchedule` | [单任务加入调度](single-create-schedule/README.md) | 未发现调度的失败样本 |
| `job/testJob` | [调试作业](test-job/README.md) | 无任务的失败样本 |
| `task/copyTask` | [复制任务](copy-task/README.md) | 复制测试副本任务 |
| `task/deleteTask` | [删除任务](delete-task/README.md) | 删除新复制的任务 |
| `task/previewTaskSql` | [预览任务 SQL](preview-task-sql/README.md) | 只读常量查询样本 |
| `task/preview` | [读取预览结果](preview/README.md) | 无效缓存 key 的失败样本 |
| `task/sqlInputConvert` | [SQL 输入转换](sql-input-convert/README.md) | 无 SQL 输入节点的失败样本 |
| `task/saveTaskSql` | [保存 SQL 任务](save-task-sql/README.md) | 补全表名后创建成功；保留原失败样本 |
| `task/saveTaskShell` | [保存 Shell 任务](save-task-shell/README.md) | 补全表名后创建成功；保留原失败样本 |
| `task/saveTaskProcedure` | [保存 Procedure 任务](save-task-procedure/README.md) | 补全表名后创建成功；保留原失败样本 |
| `task/saveTaskDatax` | [保存 DataX 任务](save-task-datax/README.md) | 补全表名后创建成功；保留原失败样本 |
| `task/nlpRuleTest` | [NLP 正则规则测试](nlp-rule-test/README.md) | 正则样本成功 |
| `task/nlpSqlDebug` | [NLP SQL 调试](nlp-sql-debug/README.md) | 表输入和常量 SQL 样本成功 |
| `task/previewExecute` | [预览执行](preview-execute/README.md) | 完整 5X 任务预览完成并返回 100 行 |
| `task/stopTask` | [停止任务](stop-task/README.md) | Shell 测试实例停止后为 KILL |
| `task/testDataXTask` | [DataX 任务调试](test-datax-task/README.md) | 无业务库的测试配置返回内部错误 |
| `task/testDfTask` | [DF 任务调试](test-df-task/README.md) | 完整 5X 任务调试实例 SUCCESS |
| `task/testShellTask` | [Shell 任务调试](test-shell-task/README.md) | 提交后用于停止测试 |
| `task/testSqlTask` | [SQL 任务调试](test-sql-task/README.md) | 只读常量查询实例 SUCCESS |
| `job/pageEtlJob` | [分页查询作业](page-etl-job/README.md) | 按条件查询作业列表 |
| `task/getTaskDetails` | [查询作业下的任务](get-task-details/README.md) | 根据作业对象查询任务列表 |
| `task/getTaskDetail` | [查询任务详情](get-task-detail/README.md) | 根据单条任务对象查询任务及步骤配置 |
| `task/saveTaskDf` | [保存 DF 任务](save-task-df/README.md) | 保存任务详情及步骤配置 |
| `task/testTask` | [提交任务测试](test-task/README.md) | 提交测试并结合任务实例状态确认结果 |
| `task/getTaskLogs` | [查询任务运行记录](get-task-logs/README.md) | 查询实例、运行状态及运行参数 |
| `log/readLog` | [读取任务运行日志](read-log/README.md) | 根据任务实例 ID 分段读取日志正文 |
| `basic/getEtlParameters` | [查询 ETL 参数](get-etl-parameters/README.md) | 按作用域和关联对象查询参数 |
| `task/generateSql` | [生成任务 SQL](generate-sql/README.md) | 根据任务详情生成 SQL 文本 |
| `basic/getColumns` | [查询表字段](get-columns/README.md) | 根据数据源、Schema 和表名查询字段元数据 |
| `basic/getTables` | [查询数据表](get-tables/README.md) | 根据数据源和 Schema 查询表与视图 |
| `basic/getSchemas` | [查询 Schema 列表](get-schemas/README.md) | 根据数据源 ID 查询可用 Schema 字符串数组（GP、MSSQL 均已实测） |
| `basic/getTopicTree` | [查询主题树](get-topic-tree/README.md) | 查询集成（`transfer`）或调度（`schedule`）主题分类树，子节点键为 `childes` |
| `basic/getEtlProducts` | [查询产品列表](get-etl-products/README.md) | 查询可用产品分类列表（绑定 `productId`） |
| `basic/getEtlProductById` | [按 ID 查询产品](get-etl-product-by-id/README.md) | 根据产品 ID 查询单条产品详情 |
| `basic/getId` | [申请唯一 ID](get-id/README.md) | 向服务端申请字符串格式雪花 ID |
| `basic/selectSysDictDatas` | [查询系统字典](select-sys-dict-datas/README.md) | 查询全量或按 `dictType` 过滤系统字典（不含 `Job.etlType`） |
| `basic/getSysOrgs` | [查询系统机构列表](get-sys-orgs/README.md) | 查询平台全量系统机构字典（区别于登录鉴权机构查询） |
| `basic/getParameterScope` | [查询参数类型枚举](get-parameter-scope/README.md) | 实测返回 11 种 ETL 参数数据类型枚举，非参数作用域 |
| `env/getDfClusterManagers` | [查询集群管理器](get-df-cluster-managers/README.md) | 查询当前机构数据集成集群列表（须取字符串 `clusterId`，勿取裸整数 `id`） |
| `knowledge/getFirmConfigs` | [查询来源厂商配置](get-firm-configs/README.md) | 查询可用来源厂商列表（绑定 `firmId`，新版表单实际接口） |
| `knowledge/getSysConfigs` | [查询来源系统配置](get-sys-configs/README.md) | 查询可用来源业务系统列表（绑定 `sourceSysId`，新版表单实际接口） |
| `basic/getTenantList` | [查询租户列表](get-tenant-list/README.md) | 查询可用执行租户（绑定调度 `tenantCode`） |
| `basic/getOffsetTypes` | [查询时间偏移类型](get-offset-types/README.md) | 查询调度偏移时间键值字典（绑定 `offsetTime`） |
| `env/getNormalAlertGroups` | [查询告警组列表](get-normal-alert-groups/README.md) | 查询调度可选通知告警组（绑定 `warningGroupId`） |
| `env/getTaskGroups` | [查询任务组列表](get-task-groups/README.md) | 查询调度并发配额任务组（绑定 `taskGroupId`） |
| `basic/pageMsgSource` | [分页查询消息源](page-msg-source/README.md) | 查询 Kafka/消息步骤可选消息源 |
| `basic/pageMsgTemplate` | [分页查询消息模板](page-msg-template/README.md) | 查询 Kafka/消息步骤可选模板 |
| `basic/pageNlpSource` | [分页查询 NLP 数据源](page-nlp-source/README.md) | 查询 `NlpInput` 可选 NLP 数据源 |
| `basic/functionListGroup` | [查询映射函数分组](function-list-group/README.md) | 查询字段映射表达式内置函数分组（Restish 命令 `list-group`） |
| `basic/pageEtlParameter` | [分页查询 ETL 参数](page-etl-parameter/README.md) | 分页查询全量可见 ETL 参数（本次 121 条） |
| `common/getTaskExecutionStatus` | [查询任务状态枚举](get-task-execution-status/README.md) | 查询任务实例运行状态分组树 |
| `common/getWorkflowExecutionStatus` | [查询流程状态枚举](get-workflow-execution-status/README.md) | 查询调度流程运行状态分组树 |
| `log/batchJobPage` | [周期作业监控分页](batch-job-page/README.md) | 分页查询离线周期调度监控 |
| `log/streamJobPage` | [实时作业监控分页](stream-job-page/README.md) | 分页查询实时流调度监控 |
| `log/getJobLogs` | [调度作业流程实例](get-job-logs/README.md) | 按 `key.id`（调度作业 ID）分页查询流程实例（无 Query 参数） |
| `schedule/deleteScheduleTask` | [删除调度任务](delete-schedule-task/README.md) | 删除调度作业下单条调度任务记录 |
| `schedule/deleteScheduleJob` | [删除调度作业](delete-schedule-job/README.md) | 删除离线调度作业（若存在重复子任务需先清子任务） |
| `job/lakeMetadata/summary` | [入湖元数据汇总](lake-metadata-summary/README.md) | 查询一键入湖作业元数据状态计数（7 种状态）与就绪标志 |
| `job/lakeMetadata/tables` | [入湖元数据表状态](lake-metadata-tables/README.md) | 分页查询一键入湖作业下各表元数据状态 |
| `job/lakeMetadata/refresh` | [入湖元数据刷新](lake-metadata-refresh/README.md) | 触发一键入湖作业元数据刷新 |
| `tag-sql/jobs/...` | [标签 SQL 控制器](tag-sql/README.md) | 实测路由可达；专用于特定标签作业的 `ExecuteScript` 步骤，普通 `etlType=0/3` 作业返回不存在 |
| `job/saveJobShares` | [保存作业跨机构共享](save-job-shares/README.md) | 实测接收平铺 `JobShareRequest`（区别于 OpenAPI 包装声明），支持共享与空数组撤销 |
| `upgrade/preLoadExcels` | [预加载升级 Excel](pre-load-excels/README.md) | 实测经 Restish `-c multipart/form-data "files:@<xlsx>"` 上传解析返回 `UpgradeJobDto` |
| `upgrade/saveUpgradeJob` | [保存导入升级作业](save-upgrade-job/README.md) | 实测用 `preLoadExcels` 产物导入落库并回查验证 |
| `upgrade/adaptMetadataCase` | [适配元数据大小写](adapt-metadata-case/README.md) | 实测返回结构化适配结果（`CASE_ONLY`/`ACTUAL_METADATA`）与不支持作业类型错误码 |
| `task/reloadTaskStep` | [刷新任务步骤](reload-task-step/README.md) | 刷新步骤的表字段和相关映射 |
| `task/createStepTemplate` | [生成步骤模板](create-step-template/README.md) | 根据任务对象获取步骤模板 |
| `env/getWorkerGroups` | [查询工作组](get-worker-groups/README.md) | 查询 Worker Group 列表 |
| `job/getJobDetails` | [查询作业列表详情](get-job-details/README.md) | 按作业对象条件查询作业列表 |
| `job/getJobDetail` | [查询单个作业详情](get-job-detail/README.md) | 根据完整作业对象查询作业及任务，本次返回 6 条任务 |
| `job/saveJob` | [保存作业](save-job/README.md) | 保存作业对象及其 `tasks` 任务数组 |
| `job/createSchedule` | [作业加入调度](create-schedule/README.md) | 直接调用本次失败；与批量入口区分 |
| `job/batchCreateSchedule` | [批量加入调度](batch-create-schedule/README.md) | 按作业列表创建调度；本次单作业 BATCH 模式成功 |
| `schedule/pageEtlScheduleJob` | [分页查询调度作业](page-schedule-job/README.md) | 查询调度作业列表 |
| `schedule/getScheduleJob` | [查询调度作业详情](get-schedule-job/README.md) | 根据调度作业 ID 和组织 ID 查询作业及任务 |
| `schedule/getScheduleChild` | [查询调度作业子项](get-schedule-child/README.md) | 查询调度作业任务、子项与关系 |
| `schedule/getTaskExecuteSettings` | [查询调度任务执行设置](get-task-execute-settings/README.md) | 根据调度任务查询父作业执行设置；可能修复重复 JobRun |
| `schedule/saveScheduleJob` | [保存调度作业](save-schedule-job/README.md) | 保存调度作业及任务、关系；本次原值保存成功 |
| `schedule/cronTranslate` | [Cron 表达式翻译](cron-translate/README.md) | 翻译表达式，未验证调度触发 |
| `schedule/getEtlParameters` | [调度作业 ETL 参数查询](schedule-get-etl-parameters/README.md) | 本次返回空数组 |
| `schedule/getExecuteParam` | [调度任务执行参数查询](get-execute-param/README.md) | 本次成功，响应中密码已脱敏 |
| `schedule/getExecuteSettings` | [获取调度作业执行设置](get-execute-settings/README.md) | 获取执行设置样本 |
| `schedule/getJobDebugLogs` | [查询调度作业调试记录](get-job-debug-logs/README.md) | 首次返回空，执行后回查到 5 条实例 |
| `schedule/getScheduleTree` | [查询调度作业树](get-schedule-tree/README.md) | 查询调度作业树结构 |
| `schedule/pageTaskGroupQueue` | [分页查询任务组队列](page-task-group-queue/README.md) | 查询队列记录，含跨时刻样本 |
| `schedule/scheduleCheckOnline` | [检查调度上线条件](schedule-check-online/README.md) | 上线前条件检查 |
| `schedule/scheduleJobOnlineSet` | [获取调度作业上线设置](schedule-job-online-set/README.md) | 取得上线设置对象 |
| `schedule/scheduleTaskOnlineSet` | [获取调度任务上线设置](schedule-task-online-set/README.md) | 取得任务上线设置对象 |
| `schedule/scheduleOnline` | [调度上线](schedule-online/README.md) | 未勾选任务失败；勾选任务成功上线 |
| `schedule/executeOnce` | [立即执行一次](execute-once/README.md) | 提交成功，实例结果未全部确认 |
| `schedule/testExecuteJob` | [调度测试执行](test-execute-job/README.md) | 提交成功，实例结果未全部确认 |
| `schedule/jobDebug` | [调度作业调试](job-debug/README.md) | 提交成功，实例结果未全部确认 |
| `schedule/transJobToScheduleJob` | [集成作业转换调度作业](trans-job-to-schedule-job/README.md) | 转换样本 |
| `schedule/saveScheduleTask` | [保存调度任务](save-schedule-task/README.md) | 保存调度任务样本 |
| `schedule/setScheduleTopics` | [设置调度主题](set-schedule-topics/README.md) | 实际写入，仅验证原值 |
| `schedule/updateRemark` | [更新调度备注](schedule-update-remark/README.md) | 实际写入，仅验证原值 |
| `schedule/tagOnline` | [设置备注上线标记](tag-online/README.md) | 更新备注的上线标记 |
| `schedule/scheduleJobOffline` | [下线调度作业](schedule-job-offline/README.md) | 用户停止后下线并回查为 OFFLINE |
| `schedule/scheduleTaskOffline` | [下线调度任务](schedule-task-offline/README.md) | 仅验证已离线任务的调用 |
| `schedule/createToScheduleJob` | [集成作业生成调度](create-to-schedule-job/README.md) | 已有 BATCH 调度时再次提交成功 |
| `schedule/saveScheduleHttpJob` | [保存 HTTP 调度作业](save-schedule-http-job/README.md) | 仅 OPTIONS 验证支持 POST，未执行 |
| `schedule/modifyPriority` | [修改队列优先级](modify-priority/README.md) | 权限失败样本，非隶属机构 |
| `schedule/forceStartTask` | [强制启动队列任务](force-start-task/README.md) | 权限失败样本，非隶属机构 |

## job 和 Task 覆盖情况

按 [OpenAPI 接口索引](../integration-openapi/api-index.md) 的 `job` 15 项和 `Task` 34 项核对，现均有调用记录。部分接口仅有失败、前置条件不满足或受限输入的样本，不能视为功能成功。

新建 SQL、Shell、Procedure、DataX 的原请求均缺少目标 `tableName`；在新建隔离作业中补上已有表名后四种类型均成功创建。随后在同一隔离作业中移除表名并变更任务名，四种类型均再次返回 `10001`；服务端堆栈不可见，原错误的具体抛出点尚不能确定。SQL 调试实例最终 `SUCCESS`；Shell 测试实例经停止后 `KILL`；DataX、无输出 DF 调试及无输出 DF 预览返回内部错误；完整 5X 任务的后续 DF 调试实例为 SUCCESS，预览完成并返回 100 行。
