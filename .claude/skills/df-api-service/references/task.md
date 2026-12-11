# 集成任务与调试

已实测网关路径前缀：`/dataintegration/api/v1/task/`。下表 Path 为此前缀下的相对路径，调用时拼成完整 Path。

Job 来自 [job](job.md)。完整 Task 指 getTaskDetail.data，而非整个响应信封。任务步骤为 stepList[]，连接为 hopList[]；保留原生字段、类型、映射、关系及未知字段。测试执行可能读取或写入真实业务数据。

| Method | Path | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|
| POST | getTaskDetails | read | Body 为 pageEtlJob.data[] 单条完整 Job | data 为任务数组；仅 id 或 id+orgId、单条任务对象曾失败，树节点字段不是已验证必需项 | get-task-details |
| POST | getTaskDetail | read | Body 为 getTaskDetails.data[] 单条 Task，或 getScheduleJob.data.scheduleTasks[].task | data 完整集成任务（stepList、hopList）；不能误传调度任务 ID 或外层对象；仅 ID 未验证 | get-task-detail |
| POST | saveTaskDf | write | Body 为完整 Task | data 保存后 Task；原值保存亦可改变时间和步骤字段 ID，重新查询确认 | save-task-df |
| POST | saveTaskSql | write | Query orgId；Body 新建 Task，operateType=ADD，jobId、orgId、taskType、taskName、目标数据源、schemaName、tableName 及 taskSql | 补表名后创建成功；taskSql.sqlScript 是样本脚本字段，顶层 taskDetail 可能是提示文本 | save-task-sql |
| POST | saveTaskShell | write | 同新建 Task 基础字段，类型特有 taskShell | 补表名后创建成功；传入 taskShell.shellScript 未体现为可执行脚本，调试显式使用 taskDetail | save-task-shell |
| POST | saveTaskProcedure | write | 同新建 Task 基础字段及 Procedure 配置 | 补表名后创建成功，运行未验证 | save-task-procedure |
| POST | saveTaskDatax | write | 同新建 Task 基础字段及 DataX 配置 | 补表名后创建成功，返回 taskDatax；创建不等于运行成功 | save-task-datax |
| POST | copyTask | write | 完整目标 Task 列表对象 | 副本任务复制成功；按任务列表核实新 ID | copy-task |
| POST | deleteTask | write | 完整目标 Task 列表对象 | 已验证删除测试复制任务，回查任务列表 | delete-task |
| POST | generateSql | read | 完整 Task | data SQL 字符串；生成不代表执行或正确性 | generate-sql |
| POST | generateMapping | write | 完整 Task | data 为 Task，样本映射未变化；持久化副作用未验证 | generate-mapping |
| POST | reloadTaskStep | write | Body 为完整 stepList[] 目标步骤 | 返回刷新后字段及映射，输出步骤样本未再保存；持久化副作用未确认 | reload-task-step |
| POST | reloadTaskTable | write | Query orgId；Body 完整输入步骤，含 datasourceId、schemaName、tableName | 返回表及字段；持久化副作用未确认 | reload-task-table |
| POST | createStepTemplate | write | Body 为 getTaskDetails.data[] 单条 Task | data 步骤模板数组，样本成功；不假定无副作用 | create-step-template |
| POST | previewTaskSql | write | Query orgId；Body 输入步骤及 sqlScript | 常量 SQL 查询样本成功；实际执行 SQL，核实副作用 | preview-task-sql |
| POST | sqlInputConvert | write | 完整 Task，需符合 SQL 输入节点要求 | 无 SQL 输入步骤的样本失败，成功转换及副作用未验证 | sql-input-convert |
| POST | nlpRuleTest | read | Query orgId；Body 规则含 matches、exclusions；REGEX 样本 | data 匹配结果，其他模式未验证 | nlp-rule-test |
| POST | nlpSqlDebug | write | 输入步骤和 SQL（本次复用 SQL 预览输入） | data.data 行、data.meta 元数据；常量 SQL 样本成功，真实 NLP 配置未验证 | nlp-sql-debug |
| POST | previewExecute | write | 完整持久化 Task，样本设置 workerGroup=default | 成功返回预览 key；无输出步骤样本失败，完整任务预览成功；会重新读取持久化 Task，注意真实数据访问 | preview-execute |
| POST | preview | read | 将 previewExecute 返回的 key 放入 Body | 无效 key 返回缓存过期；完整任务轮询样本见 previewExecute | preview |
| POST | testTask | write | 完整 Task | success=true、data 成功提示仅代表提交；样本未返回实例 ID，后续实例 FAILURE | test-task |
| POST | testDfTask | write | 完整 DF Task，样本 workerGroup=default | 完整任务实例 SUCCESS；移除输出和连接的非完整任务失败 | test-df-task |
| POST | testSqlTask | write | 已保存 SQL Task，样本常量 SELECT、workerGroup=default | 提交成功且实例最终 SUCCESS | test-sql-task |
| POST | testShellTask | write | 已保存 Shell Task，样本 taskDetail 为命令、workerGroup=default | 提交成功，stopTask 后实例 KILL | test-shell-task |
| POST | testDataXTask | write | 已保存 DataX Task，按类型配置 | 无业务库的常量 streamreader/streamwriter 样本内部错误且无实例，成功路径未确认 | test-datax-task |
| POST | stopTask | write | Body 为 getTaskLogs.data[] 目标实例记录 | 停止请求成功后即时仍可能运行或已提交，继续回查终态；Shell 样本最终 KILL | stop-task |

## 原生对象传递与运行反馈

- Task 的 id、jobId、orgId、tableId、taskType、type、stepList、hopList 等取自真实对象；步骤中的 columns、joins、mappings、table 等按原生结构处理。lookup、locations 在样本中为字符串（后者可含 JSON 文本），不能擅自改成 boolean/object。
- 四种新建非 DF 任务均在补充真实目标 tableName 后成功；同隔离作业去掉 tableName 并改名对照均失败 10001。提示表名是关键缺口，但服务端异常点未证实，不能视为完整最小字段定义。
- previewExecute → preview：使用有效 key 轮询；已观察 jobSubmitState=SUBMITTED、doneState=true、doneWithNoSuccess=false、data.data 返回数据行。提交状态不是预览终态。预览数据按敏感业务数据处理。
- 测试前后用 [log](log.md) 查询实例及日志；不把提交成功当作运行成功。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
