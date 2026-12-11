# DataFactory MCP 使用指南

> 更新日期：2026-12-09。本文根据一次环境中注册的工具名称、描述和参数 schema 整理；服务端版本和现场配置可能不同，以下内容不代表逐项执行验证。
> 接入地址应根据现场实际 IP、端口及部署路径配置，例如 `http://<现场IP>:<端口>/dataintegration/mcp`。项目级 Codex 配置见 `.codex/config.toml`；具体服务名称和工具前缀取决于现场配置。

## 使用约定

- 本次整理包含 **144 个工具**，不代表所有现场均有相同工具；下表省略工具公共前缀，调用前以现场实际注册的工具及 schema 为准。
- 机构通常由请求头 `Accept-system-org` 决定；某些接口的 `orgId` 只能在本机 `mcp-local` profile 切换，不能据此假定远程服务支持切换。产品、主题和调度任务执行队列等平台级数据以具体工具说明为准。
- 描述中标注写入或执行的工具会影响数据或运行状态；多个接口要求 `confirmed=true`，是否需要以工具 schema 为准。预览和测试的实际行为也应以各工具说明为准。
- 接口要求字符串 ID 时应原样使用字符串，避免大整数精度丢失；不要把所有 ID 一律转换为数字。
- 更新集成作业或任务前，先读取完整详情，只修改目标字段并回传完整对象，避免覆盖嵌套配置。

## 功能清单

### 基础（5）

| 工具 | 功能与边界 |
|---|---|
| `basic_functionGroup` | 按函数分类获取系统内置 SQL 函数列表。 |
| `basic_functionList` | 获取系统内置 SQL 函数列表。 |
| `basic_genId` | 从后端生成一个新的分布式 ID，以字符串返回以避免大整数精度丢失。 |
| `basic_offsetTypes` | 获取启用的时间偏移类型列表。 |
| `basic_tenantList` | 获取平台可用租户列表。 |

### 系统配置（2）

| 工具 | 功能与边界 |
|---|---|
| `config_getByKey` | 根据参数键查询全局系统参数，敏感参数值会脱敏。 |
| `config_save` | 新增或更新全局系统参数，必须显式传 confirmed=true。缺失 configId 表示新增，传入 configId 表示更新。 |

### DAG（2）

| 工具 | 功能与边界 |
|---|---|
| `dag_executeTask` | 执行 DAG 图中的节点，必须显式确认。 |
| `dag_getProcessInstance` | 获取作业单次执行流程图。 |

### 数据源（5）

| 工具 | 功能与边界 |
|---|---|
| `datasource_collectSchema` | 采集当前机构数据源的 schema 信息，复用数据源类型对应的元数据处理逻辑。 |
| `datasource_getDetail` | 查询当前机构的数据源详情，密码、Token、密钥等敏感信息会脱敏。 |
| `datasource_page` | 分页查询当前机构的数据源，支持按名称精确查询。返回结果不包含可用的密码等敏感信息。 |
| `datasource_save` | 保存当前机构的数据源配置；新增或更新均需显式确认，更新时留空或传 *** 会保留原密码，返回结果密码脱敏。 |
| `datasource_testConnection` | 测试已注册数据源的连通性，不要求重复提交密码，也不会返回敏感信息。 |

### 巡检（5）

| 工具 | 功能与边界 |
|---|---|
| `inspection_getInfo` | 获取当前机构的作业自检信息；机构无巡检配置时返回默认巡检（默认标题与 CRON）。机构范围由请求头决定。 |
| `inspection_jobTree` | 加载当前机构的调度作业树（不含编排作业），任务节点带 checkInspection 标记：1=已加入巡检，0=未加入。机构范围由请求头决定。 |
| `inspection_join` | 把勾选的任务加入作业巡检：scheduleJobList 中各任务的 checkInspection=1 表示加入，0 或未设置表示跳过；已存在巡检明细的任务自动跳过。写操作，需 confirmed=true。 |
| `inspection_remove` | 把指定调度任务移出作业巡检：jobDto.scheduleTasks 中列出要移除的任务（含所属作业 ID 与任务 ID）。任务集合为空时不做任何变更。写操作，需 confirmed=true。 |
| `inspection_save` | 保存/更新机构巡检配置：id 缺失为新建，提供为更新（更新前校验巡检存在且属于当前机构）；仅提供的字段参与更新，启用状态或 CRON 变化会真实启停 CRON 调度。写操作，需 confirmed=true。 |

### 运行实例（6）

| 工具 | 功能与边界 |
|---|---|
| `instance_deleteProcess` | 删除工作流实例，必须显式确认。 |
| `instance_deleteProcesses` | 批量删除工作流实例，必须显式确认。 |
| `instance_deleteTaskInstances` | 删除实时任务实例，必须显式确认。 |
| `instance_forceSuccess` | 强制任务实例成功，必须显式确认。 |
| `instance_getSubProcessInstances` | 查询 SUB_PROCESS 类型的任务实例列表。 |
| `instance_stopStreamTask` | 停止实时任务，必须显式确认。 |

### 集成作业（13）

| 工具 | 功能与边界 |
|---|---|
| `job_batchCreateSchedule` | 为指定作业批量创建调度。服务端会按机构加载完整作业和任务；该操作会写入数据，必须将 confirmed 设为 true。 |
| `job_checkBatchAndStream` | 判断当前作业是否支持同时生成批处理和实时作业。建议先调用 job_getDetail 获取完整 JobDetail JSON 后传入。 |
| `job_checkBigData` | 检查大数据作业中已存在的目标任务。建议先调用 job_getDetail 获取完整 JobDetail JSON 后传入。 |
| `job_classify` | 将指定作业归类到主题。服务端仅更新 topicId，且会按机构加载原始作业；该操作会写入数据，必须将 confirmed 设为 true。 |
| `job_copyJob` | 复制当前机构的作业。该操作会写入数据，必须将 confirmed 设为 true。工具只接受作业 ID，并由服务端加载当前机构的完整原始作业后复制。 |
| `job_createSchedule` | 为当前机构的集成作业创建调度任务。请先调用 job_getDetail 获取完整 JobDetail JSON 后传入；该操作会写入调度数据，必须将 confirmed 设为 true。 |
| `job_delete` | 删除当前机构的集成作业及其关联任务数据。该操作会写入数据，必须将 confirmed 设为 true。 |
| `job_export` | 导出当前机构的一个或多个集成作业。返回 XLSX 文件名和 Base64 内容。 |
| `job_getDetail` | 查询当前机构的作业详情，完整返回数据平台原始 JobDetail 数据（包括 tasks、scheduleJobs 等嵌套字段）。 |
| `job_page` | 分页查询当前机构的作业。返回数据平台原始 PageResult 数据。 |
| `job_save` | 保存或更新当前机构的集成作业。更新时必须先调用 job_getDetail 获取完整原始 JobDetail JSON 仅修改目标字段后整份回传，避免丢失嵌套任务；新增可按最小模板构造。该操作会写入数据，必须将 confirmed 设为 true。 |
| `job_singleCreateSchedule` | 为当前机构的单个表创建调度任务。请先调用 job_getDetail 获取完整 JobDetail JSON 后传入；该操作会写入调度数据，必须将 confirmed 设为 true。 |
| `job_test` | 调试当前机构的集成作业。请先调用 job_getDetail 获取完整 JobDetail JSON 后传入；该操作会启动实际调试执行，必须将 confirmed 设为 true。 |

### 日志（5）

| 工具 | 功能与边界 |
|---|---|
| `log_clean` | 清理任务日志，必须显式确认。 |
| `log_download` | 下载任务实例完整日志，返回文件名、大小和 Base64 内容。 |
| `log_getJobLogs` | 查询作业或编排执行记录。 |
| `log_getStreamLogs` | 查询实时作业执行日志。 |
| `log_getTaskLogs` | 查询调度任务执行记录。 |

### 元数据（3）

| 工具 | 功能与边界 |
|---|---|
| `meta_getColumns` | 根据当前机构的数据源 ID、schema 和表名获取字段列表。 |
| `meta_getSchemas` | 根据当前机构的数据源 ID 获取 schema 列表。 |
| `meta_getTables` | 根据当前机构的数据源 ID 和 schema 获取数据表列表。 |

### 监控（9）

| 工具 | 功能与边界 |
|---|---|
| `monitor_lastestTaskInstance` | 查看最近的调度任务执行日志（主题维度），需提供主题 ID 与执行模式。 |
| `monitor_pageTaskInstance` | 分页查询作业实例列表（维度为实例），可按名称等查询；pageSet 字段同 schedule_page。查询条件键值对（如 state、taskExecuteType）可放在 pageSet.key 中。 |
| `monitor_scheduleJobCount` | 获取调度作业总数，可按主题、产品、调度类型等过滤，机构范围由请求头决定。 |
| `monitor_scheduleList` | 查询调度监控列表（主题维度，含批/流运行统计），可按主题名称、运行状态、共享标识过滤。机构范围由请求头决定。 |
| `monitor_scheduleTaskCount` | 获取调度任务总数，可按任务类型、任务组等过滤，机构范围由请求头决定。 |
| `monitor_scheduleTaskStateMap` | 获取调度任务状态统计（等待/成功/初始化/失败），机构范围由请求头决定。 |
| `monitor_taskExecute` | 任务重跑、向前、向后执行：按流程实例与起始节点列表在指定依赖方向执行任务。执行操作，需 confirmed=true。 |
| `monitor_taskStatusCount` | 按照运行中、失败、超长等维度统计调度任务信息。topicId 等过滤条件可选，机构范围由请求头决定。 |
| `monitor_taskStop` | 停止正在运行的任务实例。执行操作，需 confirmed=true。 |

### 消息源（3）

| 工具 | 功能与边界 |
|---|---|
| `msgSource_delete` | 按 ID 删除消息源：返回 true 表示删除成功，false 表示记录不存在或删除失败；消息源被 Kafka 输入步骤引用时 Service 会拒绝删除。写操作，需 confirmed=true。 |
| `msgSource_page` | 分页查询消息源列表，机构范围由请求头决定；查询条件键值对（如 type、name）可放在 pageSet.key 中。pageSet 字段语义同 schedule_page。 |
| `msgSource_save` | 保存/更新消息源：id 缺失为新建（Service 自动启用并生成 ID），提供为更新；机构范围由请求头决定，复用原有保存逻辑和名称检查；返回密码脱敏。更新时应省略密码字段或提供真实密码，不可回传脱敏占位值。写操作，需 confirmed=true。 |

### 消息模板（4）

| 工具 | 功能与边界 |
|---|---|
| `msgTemplate_analysisKafka` | 按 Kafka 消息模板编码解析节点信息：模板编码跨机构唯一，返回按模板类型（JSON/XML）解析出的节点列表。模板不存在或编码重复时 Service 报错。 |
| `msgTemplate_delete` | 按 ID 删除消息模板：返回 true 表示删除成功，false 表示记录不存在或删除失败；建议提供 code（模板编码）用于精确执行引用检查——缺省时引用检查会退化为任意 Kafka 输入步骤均视为被引用（Service 既有行为，可能过度拦截删除）。模板被 Kafka 输入步骤引用时 Service 会拒绝删除。写操作，需 confirmed=true。 |
| `msgTemplate_page` | 分页查询消息模板列表，机构范围由请求头决定；查询条件键值对（如 code、name、type）可放在 pageSet.key 中。pageSet 字段语义同 schedule_page。 |
| `msgTemplate_save` | 保存/更新消息模板：id 缺失为新建（Service 强制启用并生成 ID，模板内容需为规范的 JSON 或 XML），提供为更新；机构范围由请求头决定，Service 会做机构内编码唯一性检查。写操作，需 confirmed=true。 |

### NLP 源（1）

| 工具 | 功能与边界 |
|---|---|
| `nlpSource_page` | 分页查询 NLP 源列表，机构范围由请求头决定；查询条件键值对（如 type、name）可放在 pageSet.key 中。pageSet 字段语义同 schedule_page。 |

### 变量（3）

| 工具 | 功能与边界 |
|---|---|
| `parameter_delete` | 删除当前机构变量，必须显式确认。 |
| `parameter_listByEntity` | 按实体条件查询当前机构的变量列表。 |
| `parameter_scope` | 获取变量参数类型信息。 |

### 产品（4）

| 工具 | 功能与边界 |
|---|---|
| `product_delete` | 按 ID 删除产品：返回 true 表示删除成功，false 表示记录不存在或删除失败。写操作，需 confirmed=true。 |
| `product_getById` | 按 ID 查询产品详情，不存在时返回 null。产品为平台级全局数据，无机构归属。 |
| `product_list` | 查询产品列表（产品为平台级全局数据，不带机构过滤）。可按产品代码/名称模糊匹配，按公版、启用状态精确过滤；不传条件返回全量列表。 |
| `product_save` | 保存/更新产品：不携带 id 为新建，携带 id 为更新。写操作，需 confirmed=true。 |

### 调度（24）

| 工具 | 功能与边界 |
|---|---|
| `schedule_checkOnline` | 调度上线检查，返回不满足上线条件的子节点列表。 |
| `schedule_createFromJob` | 将集成作业生成调度作业。服务端按机构加载集成作业并创建调度；写操作，需 confirmed=true。 |
| `schedule_cronTranslate` | 将 CRON 配置翻译为可读描述。秒/分/时/日/月/周/年 7 个字段必须全部传入（缺失字段原服务会报错）。 |
| `schedule_debugLogs` | 查询调度作业的调试日志实例列表。 |
| `schedule_deleteJob` | 删除调度作业及其流程/任务定义，并联动自检清理（与原 REST 一致，自检失败不中断删除）。写操作，需 confirmed=true。 |
| `schedule_deleteTask` | 删除调度任务。写操作，需 confirmed=true。 |
| `schedule_getChild` | 获取调度作业的子集（下级作业/任务）。必须传 id。 |
| `schedule_getExecuteParam` | 查询调度任务的执行参数字符串，必须传 id。 |
| `schedule_getJob` | 获取单个调度作业/编排详情（含两级子节点）。必须传 id。 |
| `schedule_getParameters` | 查询调度作业的参数列表，必须传 id 和 scheduleType。 |
| `schedule_getTree` | 加载调度设计左侧树形图。可不传 id 从根查询；传 id 则以该作业为根。 |
| `schedule_jobDebug` | 发起调度调试（原 REST 接口已标记 @Deprecated，保留同口径）。执行操作，需 confirmed=true。 |
| `schedule_page` | 分页查询调度作业。pageSet 可包含 index、size、sort、field、searchKey、key 等原 REST 分页字段。 |
| `schedule_saveJob` | 更新调度作业或调度编排。必须携带已存在的作业 id（原 Service 不支持新建，新建请用 schedule_createFromJob / schedule_transFromJob）；机构 ID 以请求头为准。写操作，需 confirmed=true。 |
| `schedule_saveTask` | 保存/更新单个调度任务。新建可不携带 id；更新必须携带 id 且属于当前机构。写操作，需 confirmed=true。 |
| `schedule_setTopics` | 调度任务归类：批量更新调度作业的主题 ID。每项必须携带 id 与 topicId；写操作，需 confirmed=true。 |
| `schedule_tagOnline` | 批量备注上线/下线：releaseFlag 0=下线 1=上线，可附 remark；scheduleJobs 每项必须携带 id。写操作，需 confirmed=true。 |
| `schedule_taskExecuteSettings` | 获取单个调度任务的执行参数设置，返回其父级作业的完整 ScheduleJobDto。 |
| `schedule_taskGroupQueue` | 分页查询任务执行队列-执行记录，pageSet 字段同 schedule_page。该视图为平台级队列记录，与原 REST 接口口径一致，不按机构过滤；调用仍需携带机构请求头。 |
| `schedule_taskOffline` | 下线调度任务（状态变更，停止其调度流程）。写操作，需 confirmed=true。 |
| `schedule_taskOnlineSet` | 获取调度任务上线设置，返回其父级作业的完整 ScheduleJobDto，供后续上线流程使用。 |
| `schedule_testExecute` | 测试执行调度作业：先获取执行设置，再将全部子作业/子任务标记为 checkOnline=1 后执行，复刻原 REST 行为。执行操作，需 confirmed=true。 |
| `schedule_transFromJob` | 新增调度作业（集成作业转换后的 scheduleJob）。写操作，需 confirmed=true。 |
| `schedule_updateRemark` | 更新调度作业或任务的备注（jobId 与 taskId 至少其一）。写操作，需 confirmed=true。 |

### 集成任务（34）

| 工具 | 功能与边界 |
|---|---|
| `task_copy` | 复制当前机构的集成任务。该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_debugLogs` | 查询集成任务调试记录。 |
| `task_delete` | 删除当前机构的集成任务。该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_generateMapping` | 根据 DF 任务配置生成字段 mapping 信息，只读转换操作。 |
| `task_generateSql` | 根据任务配置生成库表输入脚本，只读操作。 |
| `task_getDetails` | 查询当前机构某个作业下的任务列表。etlType 为必填，返回数据平台原始任务数据。 |
| `task_getTaskDetail` | 查询当前机构单个任务详情，完整返回数据平台原始 TaskDetail 数据（包括 scheduleTasks、步骤、字段映射、数据源配置等嵌套字段）。 |
| `task_nlpRuleTest` | 调试 NLP 规则。 |
| `task_nlpSqlDebug` | 调试 NLP 组件执行脚本。 |
| `task_preview` | 预览任务数据。 |
| `task_previewExecute` | 预览 DF 任务执行。 |
| `task_previewSql` | 预览 DF 任务 SQL 输入节点的数据，只读操作。 |
| `task_queryDomainList` | 查询值域映射结果列表。 |
| `task_queryFirmNames` | 查询厂商信息。 |
| `task_queryOrg` | 查询医疗机构代码。 |
| `task_queryPlat` | 查询平台对接的第三方系统信息。 |
| `task_queryPlatDomain` | 查询第三方系统的值域信息。 |
| `task_querySystemNames` | 查询业务系统信息。 |
| `task_queryValueMappingMeta` | 查询值域映射元数据。 |
| `task_reloadStep` | 刷新 DF 任务输出节点的元数据和映射信息。 |
| `task_reloadTable` | 刷新 DF 任务单个节点的表和字段元数据。 |
| `task_saveDatax` | 保存 DataX 集成任务。更新时必须先调用 task_getTaskDetail 获取完整原始 TaskDataxDto JSON 仅改目标字段后回传；新增可按最小模板构造。该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_saveDf` | 保存 DF 类型集成任务。更新时必须先调用 task_getTaskDetail 获取完整原始 TaskDfDto JSON（新增节点结构可先调 task_stepTemplate），仅修改目标字段后整份回传，勿丢失 stepList/hopList 与映射；该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_saveProcedure` | 保存存储过程集成任务。更新时必须先调用 task_getTaskDetail 获取完整原始 TaskProcedureDto JSON 仅改目标字段后回传；新增可按最小模板构造。该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_saveShell` | 保存 Shell / RemoteShell 类型集成任务。更新时必须先调用 task_getTaskDetail 获取完整原始 TaskShellDto JSON 仅改目标字段后回传；新增可按最小模板构造。该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_saveSql` | 保存 SQL 集成任务。更新时必须先调用 task_getTaskDetail 获取完整原始 TaskSqlDto JSON 仅改目标字段后回传；新增可按最小模板构造。该操作会写入数据，必须将 confirmed 设为 true。 |
| `task_sqlInputConvert` | 转换 DF 任务 SQL 输入节点。 |
| `task_stepTemplate` | 获取指定任务的各类型节点模板信息，只读操作，不会修改任务数据。 |
| `task_stopDebug` | 停止调试集成任务。执行操作，必须将 confirmed 设为 true。 |
| `task_test` | 调试 SQL、Procedure 等普通集成任务。执行操作，必须将 confirmed 设为 true。 |
| `task_testDatax` | 调试 DataX 集成任务。执行操作，必须将 confirmed 设为 true。 |
| `task_testDf` | 调试 DF 集成任务。执行操作，必须将 confirmed 设为 true。 |
| `task_testShell` | 调试 Shell 集成任务。执行操作，必须将 confirmed 设为 true。 |
| `task_testSql` | 调试 SQL 集成任务。执行操作，必须将 confirmed 设为 true。 |

### 主题（4）

| 工具 | 功能与边界 |
|---|---|
| `topic_delete` | 删除主题或主题组。主题为全局数据，删除前必须将 confirmed 设为 true。 |
| `topic_save` | 新增主题或主题组。主题为全局数据，写入前必须将 confirmed 设为 true。 |
| `topic_tree` | 按关键词和主题类型查询主题树。主题为全局数据。 |
| `topic_update` | 更新主题或主题组。主题为全局数据，写入前必须将 confirmed 设为 true。 |

### 升级（2）

| 工具 | 功能与边界 |
|---|---|
| `upgrade_preLoadExcels` | 解析升级 Excel 文件并预览 ADD、UPDATE、SKIP 三类入库结果。 |
| `upgrade_saveUpgradeJob` | 保存经升级预览确认的作业数据。该操作会写入多类数据，必须将 confirmed 设为 true。 |

### 通用执行、日志与 ETL 参数（10）

| 工具 | 功能与边界 |
|---|---|
| `execute_job_once` | 执行调度作业一次。必须传递 get_execute_settings 返回并按需调整后的完整 ScheduleJobDto，不要只传任务 ID。 |
| `get_execute_settings` | 获取执行一次所需的完整 ScheduleJobDto。调用 execute_job_once 前，应先调用本工具，再传递返回的完整对象。 |
| `get_job_log_detail` | 根据工作流实例获取任务实例明细。仅允许访问当前机构实例；testFlag 从数据库实例自动读取。 |
| `offline_schedule_job` | 下线调度作业。应传递目标调度作业的完整 ScheduleJobDto。 |
| `online_schedule_job` | 上线调度作业。应先调用 set_job_online_settings，并传递返回的完整 ScheduleJobDto。该工具保留 REST 的上线及实时作业启动流程。 |
| `page_etl_parameters` | 分页查询 ETL 参数。pageSet 可包含 index、size、sort、field、searchKey、key 等原 REST 分页字段。 |
| `read_job_log` | 按任务实例 ID 分段读取执行日志。skipLineNum 从 0 开始，limit 最大为 10000。 |
| `save_etl_parameter` | 新增 ETL 参数。paramScope 为 GLOBAL、JOB 或 TASK 时，应提供对应且属于当前机构的 jobId/taskId 或 job/task 对象。 |
| `set_job_online_settings` | 获取调度作业上线设置。返回完整 ScheduleJobDto，供后续 online_schedule_job 使用。 |
| `update_etl_parameter` | 更新 ETL 参数。请求中的 orgId 会被当前 Accept-system-org 请求头覆盖。 |

## 常用操作链路

| 场景 | 推荐顺序与说明 |
|---|---|
| 数据源和表结构 | `datasource_page` → `datasource_getDetail` → `meta_getSchemas` → `meta_getTables` → `meta_getColumns`；连接测试可使用 `datasource_testConnection`。 |
| 查看集成作业 | `job_page` → `job_getDetail` → `task_getDetails` / `task_getTaskDetail`。 |
| 轻量只读数据探查 | `task_stepTemplate` 获取标准 `SqlInput` 模板（尚未建任务时可借用同机构任一已有 DF 任务的 `jobId`/`taskId`，不修改原任务） → 填入目标 `datasourceId` 与轻量只读 `SELECT` → `task_previewSql`；无需单独配置数据库凭据即可查编码分布、行数采样与轻量聚合核对。 |
| 修改 DF 任务 | `task_getTaskDetail` → 按需 `task_stepTemplate` → 修改完整任务对象 → `task_saveDf`；保留 `stepList`、`hopList` 和字段映射。 |
| 查询调度 | `schedule_page` 或 `schedule_getTree` → `schedule_getJob` / `schedule_getChild`。 |
| 调度上线 | 先 `schedule_checkOnline`，再通过 `set_job_online_settings` 获取完整配置，按需调整后调用 `online_schedule_job`；实时作业可能启动。 |
| 执行一次 | `get_execute_settings` → 调整返回的完整对象 → `execute_job_once`；该操作会实际执行。 |
| 运行排障 | `monitor_pageTaskInstance` → `log_getTaskLogs` / `get_job_log_detail` → `read_job_log`；强制成功、重跑或停止属于状态变更或执行操作。 |

## 参数和调用示例

以下示例仅展示工具参数；由当前 Codex 会话调用对应工具，并非 PowerShell 命令。

```json
{"pageIndex": 1, "pageSize": 100}
```

用于 `datasource_page` 或 `job_page`：页码从 1 开始，每页最多 100 条。`datasource_page` 的 `name` 是完整名称精确查询；`job_page` 可用 `searchKey` 搜索名称。

```json
{"pageSet": {"index": 1, "size": 100}}
```

用于 `schedule_page`：`index` 从 1 开始，`size` 最大 100，可选 `searchKey`、`field`、`sort` 和 `key`。大于一页时需继续翻页。

```json
{"datasourceId": "数据源ID", "schemaName": "Schema名称", "tableName": "表名"}
```

用于 `meta_getColumns`：`datasourceId` 按 schema 要求传字符串。`meta_getSchemas` 仅需数据源 ID；`meta_getTables` 需要数据源 ID 和 `schemaName`。

```json
{"taskId": "任务ID", "taskType": "DF"}
```

用于 `task_getTaskDetail`；可按需要提供字符串格式的 `jobId`、`productId` 和 `topicId`。

```json
{"taskInstanceId": 123, "skipLineNum": 0, "limit": 1000}
```

用于 `read_job_log`：从第 0 行开始分段读取，单次最多 10000 行；该工具 schema 将 `taskInstanceId` 定义为数字，实际调用按接口要求处理。

## 注意事项

- `job_export` 和 `log_download` 返回 Base64 文件内容，需要解码后保存；大结果注意工具输出大小限制。
- `schedule_saveJob` 只更新已有调度作业或编排；创建使用 `schedule_createFromJob` 或 `schedule_transFromJob`。`schedule_tagOnline` 是备注上线/下线标记，实际流程上线应使用 `online_schedule_job`。
- `inspection_save` 的启用状态或 CRON 变化会实际启停巡检调度。`schedule_taskGroupQueue` 是平台级队列视图，不按机构过滤。
- `msgSource_save` 更新时应省略密码或提供真实密码，不能回传脱敏占位值；`datasource_save` 的密码保留规则不同，以各自工具说明为准。
- `task_preview`、`task_previewExecute`、NLP 调试及其他未在描述中明确声明只读的工具，应先查看实时 schema 和服务行为，不推断无副作用。
- 当前工具集缺少直接查询当前绑定机构身份（类似 `whoami`）的工具（`task_queryOrg` 查询的是业务医疗机构代码而非 DF 会话机构）；核实当前机构身份时可从 `datasource_page` 或 `job_page` 返回体中的 `orgId` / `orgName` 反推。
- `job_getDetail` 返回的 `tasks[]` JSON 对象中可能存在重复键 `"type":"EnteringLake"` 与 `"type":"DF"`，自动化解析时应认准 `taskType` 字段。
- 调用 `task_previewSql` 前建议先通过 `task_stepTemplate` 获取标准 `SqlInput` 节点模板，再填入目标 `datasourceId` 与只读 `SELECT` 语句，避免盲拼 `stepJson` DTO 字段报错。若当前尚无新建任务或仅做源表探查，可借用同机构任一已有 DF 任务的 `jobId`/`taskId` 调 `task_stepTemplate` 获取模板（仅在内存中构造 `stepJson` 供只读预览，不写入原任务）。若 SQL 存在语法或列名错误，MCP 反射层可能将底层数据库异常包装为 `java.lang.reflect.InvocationTargetException`，需结合 `meta_getColumns` 核对物理列名定位。
- 使用 `job_save` 新建集成作业时，需携带 `productId`（如 `"2"`），否则可能触发后端 `product_id` 非空约束。更新已有作业内的子任务时，子任务 `operateType` 须按动作准确填写：新增填 `"ADD"`、修改填 `"EDIT"`（填 `"NONE"` 会被服务端静默忽略，填 `"MODIFY"` 不生效），未改动的兄弟任务原样保留。若 `job_save` 报无关表的 `Duplicate key CheckTableVo`（报错表不在本次目标表清单内），多为 DF 后端缓存脏状态，应立即停止盲目重试并联系管理员清缓存后再核对修复。
- 使用 `task_saveDf` 新增节点（`stepList`）时，需先调用 `basic_genId` 生成节点 ID 再写入，否则服务端可能报 `InvocationTargetException`。注意节点级 `stepList[*].operateType` 不可填 `"ADD"`：实测 `SqlInput.operateType` 须为 `null`，`TableOutput.operateType` 须为 `"merge"`；目标输出表应复用任务原有 `tableId` 并保留原 `createTime`（为空会导致保存失败）。保存后回读 `task_getTaskDetail` 时，不要依赖 `stepList` 数组返回顺序，应按 `stepType` 与 `hop.fromStepId -> toStepId` 核对连线方向。
- `ExecuteScript` 与 `SqlInput -> TableOutput` 节点适用边界不同：`ExecuteScript` 用于目标库内直接执行多段 SQL/DML/DDL 脚本（如专科质控标签前置加工），`SqlInput -> TableOutput` 用于跨数据源/库表通过 `SELECT` 抽取并按列映射写入目标表（如 HDW 集成）。配置 `SqlInput -> TableOutput` 时，脚本源表名与别名须保持 `sqlTable`；手工构造 `SqlInput` 输出列须补齐非空默认值（`autoIncrement1: 0`、`isPrimarykey: 0`、`notNull: 0`、`checked: 1`、`columnScale: 0`），遗漏 `autoIncrement1` 会触发数据库非空报错。
- 调试普通 DF 集成任务时应调用 `task_testDf`，不要调用 `job_test`（`job_test` 仅支持湖仓作业）。
- `task_testDf` 返回的 `data` 并非 `processInstanceId`，不可直接传给 `get_job_log_detail`；应调用 `task_debugLogs` 获取真实的 `processInstanceId` 与 `taskInstanceId` 后，再配合 `get_job_log_detail` / `read_job_log` 排查日志。
- 停止 DF 任务调试实例时，若 `monitor_taskStop` 报错（如排队中实例），可改用 `task_stopDebug(confirmed=true)` 传入完整的 TaskInstance JSON 停止调试。
- 配置非 SQL 型 `TableInput -> TableOutput` 任务时，`task_saveDf` 对 `TableOutput.mappings[]` 字段完整度有隐性要求（需含 `id`、`orgId`、`taskId`、`stepId`、`targetTableId`、`sourceStepId`、`sourceType`、`isCheck`、`isDel` 等），手拼模板遗漏字段会被服务端静默丢弃而不报错；建议优先克隆已有正常任务的 `stepList`/`mappings` 骨架再修改，克隆后须完整替换源表元信息并清理 `TableInput.whereString` 中残留的旧模板表名，并在保存后通过 `task_getTaskDetail` 或 `job_export` 回读核对映射条数。
- `task_generateSql` 与 `task_generateMapping` 在多字段表场景下耗时较长（实测 25 列表单次可达 25~111 秒），调用时需预留足够超时时间。
- 新增 DF 集成任务时，直接调 `task_saveDf(operateType="ADD")` 可能触发 `InvocationTargetException`；更稳妥的做法是先通过 `job_save` 传入完整任务壳（含 `tableName`/`schemaName`/`sourceDatasourceId`/`targetDatasourceId` 等）建出 `taskId`，再以 `task_saveDf(operateType="EDIT")` 写入 `stepList`/`hopList`。
- `job_batchCreateSchedule` 生成调度后，调度中心侧（`schedule_page` / `schedule_getJob`）立即可查（默认调度 `topicId` 可能为 `"99"`），但集成侧 `job_getDetail` 可能仍回显 `scheduleState=0`；校验调度是否生成应以 `schedule_page` / `schedule_getJob` 为准。
- 配置文件含明文认证信息，分享或提交前检查凭据及版本控制状态。
