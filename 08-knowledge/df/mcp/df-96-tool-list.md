# df-96（DataFactory MCP）工具清单

> - 生成日期：2026-12-01
> - 来源：MCP `tools/list`（本会话实际注册的工具）
> - 接入方式：项目根目录 `.mcp.json`，HTTP 传输，`http://172.17.1.96:8888/dataintegration/mcp`
> - 工具名均省略公共前缀 `mcp__df-96__`；用途按命名推断，具体入参/出参以调用时的 schema 为准。
> - ⚠️ `.mcp.json` 中含明文 Authorization，不要提交到版本库。

## 1. 总览

共 **144 个工具**，按前缀分为 24 个功能域：

| 功能域 | 数量 | 主要用途 |
|---|---:|---|
| 基础 `basic_*` | 5 | SQL 函数列表/分组、ID 生成、时区、租户 |
| 配置 `config_*` | 2 | 配置读取与保存 |
| DAG `dag_*` | 2 | DAG 执行、流程实例查询 |
| 数据源 `datasource_*` | 5 | 数据源列表/详情/保存/连通性测试/Schema 采集 |
| 通用作业与日志 | 3 | 单次执行、执行设置、作业日志详情 |
| 巡检 `inspection_*` | 5 | 巡检信息、作业树、加入/移除/保存 |
| 实例 `instance_*` | 6 | 流程/任务实例删除、强制成功、子流程、停止流任务 |
| 作业 `job_*` | 13 | 作业分页/详情/保存/复制/删除/导出/分类/测试/建调度 |
| 日志 `log_*` | 5 | 作业/任务/流日志查询、下载、清理 |
| 元数据 `meta_*` | 3 | schema / 表 / 字段查询 |
| 监控 `monitor_*` | 9 | 实例分页、状态统计、调度统计、任务执行/停止 |
| 消息源 `msgSource_*` | 3 | 消息源分页/保存/删除 |
| 消息模板 `msgTemplate_*` | 4 | 模板分页/保存/删除、Kafka 分析 |
| NLP 源 | 1 | `nlpSource_page` |
| 上下线 | 2 | `offline_schedule_job`、`online_schedule_job` |
| ETL 参数 | 3 | `page_etl_parameters`、`save_etl_parameter`、`update_etl_parameter` |
| 参数 `parameter_*` | 3 | 参数作用域、按实体查询、删除 |
| 产品 `product_*` | 4 | 产品列表/详情/保存/删除 |
| 调度 `schedule_*` | 24 | 调度作业/任务树、创建转换、上线、调试、执行设置、参数 |
| 上线配置 | 1 | `set_job_online_settings` |
| 任务 `task_*` | 34 | 任务明细、SQL/DataX/DF/Shell/存储过程生成与测试、预览、字典与平台查询 |
| 主题 `topic_*` | 4 | 主题树、保存、更新、删除 |
| 升级 `upgrade_*` | 2 | Excel 预加载、升级作业保存 |
| 其他 | 1 | `read_job_log` |

## 2. 分组清单

### 基础（5）
`basic_functionGroup`、`basic_functionList`、`basic_genId`、`basic_offsetTypes`、`basic_tenantList`

### 配置（2）
`config_getByKey`、`config_save`

### DAG（2）
`dag_executeTask`、`dag_getProcessInstance`

### 数据源（5）
`datasource_page`、`datasource_getDetail`、`datasource_save`、`datasource_testConnection`、`datasource_collectSchema`

### 通用作业与日志（3）
`execute_job_once`、`get_execute_settings`、`get_job_log_detail`

### 巡检（5）
`inspection_getInfo`、`inspection_jobTree`、`inspection_join`、`inspection_remove`、`inspection_save`

### 实例（6）
`instance_deleteProcess`、`instance_deleteProcesses`、`instance_deleteTaskInstances`、`instance_forceSuccess`、`instance_getSubProcessInstances`、`instance_stopStreamTask`

### 作业（13）
`job_page`、`job_getDetail`、`job_save`、`job_delete`、`job_copyJob`、`job_export`、`job_classify`、`job_test`、`job_checkBatchAndStream`、`job_checkBigData`、`job_createSchedule`、`job_batchCreateSchedule`、`job_singleCreateSchedule`

### 日志（5）
`log_getJobLogs`、`log_getTaskLogs`、`log_getStreamLogs`、`log_download`、`log_clean`

### 元数据（3）
`meta_getSchemas`、`meta_getTables`、`meta_getColumns`

### 监控（9）
`monitor_lastestTaskInstance`（注意原工具名拼写为 lastest）、`monitor_pageTaskInstance`、`monitor_scheduleJobCount`、`monitor_scheduleList`、`monitor_scheduleTaskCount`、`monitor_scheduleTaskStateMap`、`monitor_taskExecute`、`monitor_taskStatusCount`、`monitor_taskStop`

### 消息源（3）
`msgSource_page`、`msgSource_save`、`msgSource_delete`

### 消息模板（4）
`msgTemplate_page`、`msgTemplate_save`、`msgTemplate_delete`、`msgTemplate_analysisKafka`

### NLP 源（1）
`nlpSource_page`

### 上下线（2）
`offline_schedule_job`、`online_schedule_job`

### ETL 参数（3）
`page_etl_parameters`、`save_etl_parameter`、`update_etl_parameter`

### 参数（3）
`parameter_scope`、`parameter_listByEntity`、`parameter_delete`

### 产品（4）
`product_list`、`product_getById`、`product_save`、`product_delete`

### 调度（24）
`schedule_page`、`schedule_getTree`、`schedule_getChild`、`schedule_getJob`、`schedule_saveJob`、`schedule_saveTask`、`schedule_deleteJob`、`schedule_createFromJob`、`schedule_transFromJob`、`schedule_getExecuteParam`、`schedule_getParameters`、`schedule_cronTranslate`、`schedule_checkOnline`、`schedule_tagOnline`、`schedule_debugLogs`、`schedule_jobDebug`、`schedule_testExecute`、`schedule_taskExecuteSettings`、`schedule_taskGroupQueue`、`schedule_taskOffline`、`schedule_taskOnlineSet`、`schedule_setTopics`、`schedule_updateRemark`、`schedule_deleteTask`

### 上线配置（1）
`set_job_online_settings`

### 任务（34）
`task_getDetails`、`task_getTaskDetail`、`task_preview`、`task_previewSql`、`task_previewExecute`、`task_generateSql`、`task_generateMapping`、`task_saveSql`、`task_saveDatax`、`task_saveDf`、`task_saveProcedure`、`task_saveShell`、`task_test`、`task_testSql`、`task_testDatax`、`task_testDf`、`task_testShell`、`task_debugLogs`、`task_stopDebug`、`task_delete`、`task_copy`、`task_reloadStep`、`task_reloadTable`、`task_sqlInputConvert`、`task_stepTemplate`、`task_nlpRuleTest`、`task_nlpSqlDebug`、`task_queryDomainList`、`task_queryFirmNames`、`task_queryOrg`、`task_queryPlat`、`task_queryPlatDomain`、`task_querySystemNames`、`task_queryValueMappingMeta`

### 主题（4）
`topic_tree`、`topic_save`、`topic_update`、`topic_delete`

### 升级（2）
`upgrade_preLoadExcels`、`upgrade_saveUpgradeJob`

### 其他（1）
`read_job_log`

## 3. 常用链路速查

| 场景 | 工具顺序 |
|---|---|
| 数据源排查 | `datasource_page` → `datasource_getDetail` → `datasource_testConnection` → `datasource_collectSchema` |
| 库表结构探查 | `meta_getSchemas` → `meta_getTables` → `meta_getColumns` |
| SQL 函数确认 | `basic_functionGroup` → `basic_functionList` |
| 作业开发 | `job_page` → `job_getDetail` → `task_getDetails` → `task_generateSql` → `task_testSql` |
| 调度配置 | `schedule_getTree` → `schedule_saveJob` → `schedule_saveTask` → `schedule_checkOnline` / `schedule_tagOnline` |
| 运行排障 | `monitor_pageTaskInstance` → `log_getTaskLogs` → `get_job_log_detail` → `instance_forceSuccess` |

## 4. 调用方式

这些工具在会话中按需懒加载，先加载 schema 再调用：

```
ToolSearch(query="select:mcp__df-96__datasource_page")
→ mcp__df-96__datasource_page({ pageIndex: 1, pageSize: 100, name: "", orgId: "" })
```

工具清单会随 df-96 服务端版本变化；如发现新增或缺失，请重新执行 `tools/list` 并更新本文档。
