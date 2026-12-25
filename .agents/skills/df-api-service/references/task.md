# 集成任务与调试

已实测网关路径前缀：`/dataintegration/api/v1/task/`。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

Job 来自 [job](job.md)。完整 Task 指 getTaskDetail.data，而非整个响应信封。任务步骤为 stepList[]，连接为 hopList[]。测试执行可能读取或写入真实业务数据。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | getTaskDetails | `df-integration get-task-details` | read | Body 为 pageEtlJob.data[] 单条完整 Job | data 为任务数组；仅 id 或 id+orgId、单条任务对象曾失败，树节点字段不是已验证必需项 | get-task-details |
| POST | getTaskDetail | `df-integration get-task-detail` | read | Body 为 getTaskDetails.data[] 单条 Task，或 getScheduleJob.data.scheduleTasks[].task | data 完整集成任务（stepList、hopList）；从零经 saveJob 新建的 DF Task 返回空图（stepList=[]、hopList=[]）；不能误传调度任务 ID 或外层对象；仅 ID 未验证 | get-task-detail |
| POST | saveTaskDf | `df-integration save-task-df <org-id>` | write | Query orgId；Body 为完整 Task | data 保存后 Task；已实测已有完整对象保存，以及经 `job/saveJob(operateType="ADD", taskType="DF")` 初始化后从零拼装 `TableInput → TableOutput` 保存、回读与 `generateSql`；原值保存亦可改变时间和步骤字段 ID | save-task-df |
| POST | saveTaskSql | `df-integration save-task-sql <org-id>` | write | Query orgId；Body 新建 Task，operateType=ADD，jobId、orgId、taskType、taskName、**sourceDatasourceId**、targetDatasourceId、schemaName、tableName 及 taskSql（`sqlType`: `0`=查询SQL/`1`=非查询SQL、`displayRows`、`sqlScript`） | 补齐表名与 `sourceDatasourceId` 后创建成功（缺 `sourceDatasourceId` 实测报 10001 `etl_task.source_datasource_id` 非空约束）；taskSql.sqlScript 是样本脚本字段，顶层 taskDetail 可能是提示文本 | save-task-sql |
| POST | saveTaskShell | `df-integration save-task-shell <org-id>` | write | 同新建 Task 基础字段，类型特有 taskShell（远程 Shell 勾选后经 `sourceDatasourceId` 绑定 SSH 数据源） | 补表名后创建成功；传入 taskShell.shellScript 未体现为可执行脚本，调试显式使用 taskDetail | save-task-shell |
| POST | saveTaskProcedure | `df-integration save-task-procedure <org-id>` | write | 同新建 Task 基础字段及 Procedure 配置 | 补表名后创建成功，运行未验证 | save-task-procedure |
| POST | saveTaskDatax | `df-integration save-task-datax <org-id>` | write | 同新建 Task 基础字段及 `taskDatax`（`customizeJson`、`limitSpeedByte`、`limitSpeedRecord`、`jvmXms`、`jvmXmx`） | 补表名后创建成功，返回 taskDatax；创建不等于运行成功 | save-task-datax |
| POST | copyTask | `df-integration copy-task` | write | 完整目标 Task 列表对象 | 副本任务复制成功；按任务列表核实新 ID | copy-task |
| POST | deleteTask | `df-integration delete-task` | write | 完整目标 Task 列表对象 | 已验证删除测试复制任务，回查任务列表 | delete-task |
| POST | generateSql | `df-integration generate-sql` | read | 完整 Task | data SQL 字符串；生成不代表执行或正确性 | generate-sql |
| POST | generateMapping | `df-integration generate-mapping` | read | 无 Query；Body 为完整 Task（含 `stepList`、`hopList`） | data 为自动填充 `mappings` 后的 Task（新建 12 列同名表实测 12/12 精确映射）；已回读确认**无持久化副作用** | generate-mapping |
| POST | reloadTaskStep | `df-integration reload-task-step <org-id>` | read | Query orgId；Body 为完整 stepList[] 目标步骤（新建模板或已有步骤均已实测） | 返回刷新后含 `table`/`columns`/`mappings` 的完整步骤对象；已回读确认**无持久化副作用** | reload-task-step |
| POST | reloadTaskTable | `df-integration load-task-table <org-id>` | read | Query orgId；Body 为完整输入步骤（含 datasourceId、schemaName、tableName）；注意命令名为 `load-task-table` | 返回 `{table, columns}`（`TaskTableDto`）；已回读确认**无持久化副作用** | reload-task-table |
| POST | createStepTemplate | `df-integration create-step-template` | write | Body 为 getTaskDetails.data[] 单条 Task（已有或经 saveJob 新建的空 DF Task 均已实测） | data 步骤模板数组（本次 15 类模板）；不假定无副作用 | create-step-template |
| POST | previewTaskSql | `df-integration preview-task-sql <org-id>` | write | Query orgId；Body 输入步骤及 sqlScript | 常量 SQL 查询样本成功；实际执行 SQL，核实副作用 | preview-task-sql |
| POST | sqlInputConvert | `df-integration sql-input-convert <org-id>` | write | 完整 Task，需符合 SQL 输入节点要求 | 无 SQL 输入步骤的样本失败，成功转换及副作用未验证 | sql-input-convert |
| POST | nlpRuleTest | `df-integration nlp-test <org-id>` | read | Query orgId；Body 规则含 matches、exclusions；REGEX 样本 | data 匹配结果，其他模式未验证 | nlp-rule-test |
| POST | nlpSqlDebug | `df-integration nlp-sql-debug` | write | 输入步骤和 SQL（本次复用 SQL 预览输入） | data.data 行、data.meta 元数据；常量 SQL 样本成功，真实 NLP 配置未验证 | nlp-sql-debug |
| POST | previewExecute | `df-integration preview-execute <org-id>` | write | 完整持久化 Task，样本设置 workerGroup=default | 成功返回 `PreviewDto` 对象（含 `data.key` 字符串，不是裸字符串）；无输出步骤样本失败，完整任务及从零新建 DF 任务均已实测预览成功；会重新读取持久化 Task，注意真实数据访问 | preview-execute |
| POST | preview | `df-integration preview` | read | Body 传 `{"key": "<previewExecute.data.key>"}`（或完整 `previewExecute.data`，**勿把 `data` 对象再外包一层 `key`**） | 无效 key 返回缓存过期；完整任务及从零新建零写入 DF 任务均已实测返回 `doneState=true, doneWithNoSuccess=false` | preview |
| POST | testTask | `df-integration test-task` | write | 完整 Task | success=true、data 成功提示仅代表提交；样本未返回实例 ID，后续实例 FAILURE | test-task |
| POST | testDfTask | `df-integration test-df-task` | write | 完整 DF Task，样本 workerGroup=default | 已有完整任务与从零新建零写入 DF 任务（异名源/目标表，`whereString="1 = 0"`）均已实测在 `default` 工作组跑出 `SUCCESS` 终态并经 `readLog` 读取日志；源/目标表同名会触发 Flink `Unknown target column` 失败；移除输出和连接的非完整任务失败 | test-df-task |
| POST | testSqlTask | `df-integration test-sql-task` | write | 已保存 SQL Task，样本常量 SELECT、workerGroup=default | 提交成功且实例最终 SUCCESS | test-sql-task |
| POST | testShellTask | `df-integration test-shell-task` | write | 已保存 Shell Task，样本 taskDetail 为命令、workerGroup=default | 提交成功，stopTask 后实例 KILL | test-shell-task |
| POST | testDataXTask | `df-integration test-data-x-task` | write | 已保存 DataX Task，按类型配置 | 无业务库的常量 streamreader/streamwriter 样本内部错误且无实例，成功路径未确认 | test-datax-task |
| POST | stopTask | `df-integration stop-task` | write | Body 为 getTaskLogs.data[] 目标实例记录 | 停止请求成功后即时仍可能运行或已提交，继续回查终态；Shell 样本最终 KILL | stop-task |

## 原生对象传递与运行反馈

- Task 的 id、jobId、orgId、tableId、taskType、type、stepList、hopList 等取自真实对象；步骤中的 columns、joins、mappings、table 等按原生结构处理。lookup、locations 在样本中为字符串（后者可含 JSON 文本），不能擅自改成 boolean/object。
- 四种新建非 DF 任务均在补充真实目标 tableName 后成功；同隔离作业去掉 tableName 并改名对照均失败 10001。提示表名是关键缺口，但服务端异常点未证实，不能视为完整最小字段定义。
- previewExecute → preview：使用有效 key 轮询；已观察 jobSubmitState=SUBMITTED、doneState=true、doneWithNoSuccess=false、data.data 返回数据行。提交状态不是预览终态。预览数据按敏感业务数据处理。
- 实例与日志查询见 [log](log.md)；提交响应不代表运行终态。

## 标签 SQL 控制器（tag-sql）

已观察网关路径前缀：`/dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}`，对应 Restish 命令：
- `GET` 详情：`df-integration get-detail <job-id> <task-id> <step-id> <org-id>`（read）
- `GET` 版本列表 / 单版本：`df-integration list-versions <job-id> <task-id> <step-id> <org-id>`、`df-integration get-version <job-id> <task-id> <step-id> <version-id> <org-id>`（read）
- `POST` 分析 / `PUT` 保存 / `PUT` 选目标：`df-integration analyze ...`、`df-integration save ...`、`df-integration select-target ...`（write）

实测边界（来源 `tag-sql`）：对普通作业（`etlType=0`，即便含持久化 `ExecuteScript` 步骤）与 ODR 作业（`etlType=3`）调用 `get-detail`/`list-versions` 网关均可达（HTTP 200），但业务返回 `success=false`（`标签作业、任务或ExecuteScript步骤不存在`），证实仅适用于特定标签作业（`tagJob` 体系）的 `ExecuteScript` 步骤。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
