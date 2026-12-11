# 调度作业与任务

已实测网关路径前缀：`/dataintegration/api/v1/schedule/`。下表 Path 为此前缀下的相对路径，调用时拼成完整 Path。

调度作业 id 与来源集成 jobId 不同；scheduleTasks[].id 是调度任务 ID，taskId 是集成任务 ID。内嵌 task 可交给 getTaskDetail。列表中的空 scheduleTasks、relations 不能证明无子任务。作业转换入口另见 [job](job.md)。

| Method | Path | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|
| POST | pageEtlScheduleJob | read | 分页 Body，样本按作业名称查询或 {} | data 调度作业数组；count 与分页边界未完整验证 | page-schedule-job |
| POST | getScheduleJob | read | Body 调度作业 id、orgId | data 完整调度作业，含 scheduleTasks、relations；不能使用集成 jobId | get-schedule-job |
| POST | getScheduleChild | read | Body 调度作业 id、orgId 或完整列表对象 | data 含任务与子项关系；同名字段值可能与详情不同 | get-schedule-child |
| POST | getScheduleTree | read | Body {} | data 树数组 | get-schedule-tree |
| POST | getTaskExecuteSettings | write | Body 调度任务 id、orgId | data 为父调度作业，而非单 Task；源码提示可能修复重复 JobRun，现场未确认 | get-task-execute-settings |
| POST | getExecuteSettings | write | Body 调度作业 id、orgId | data 父调度作业及执行设置；同样存在源码提示的可能修复 JobRun 副作用 | get-execute-settings |
| POST | getExecuteParam | read | 完整 scheduleTasks[] 对象 | data 为 JSON 字符串，含 connections、steps、hops、jobRun 等；连接密码可能非空，敏感处理 | get-execute-param |
| POST | getEtlParameters | read | 完整调度作业对象 | data 数组，样本为空；非空结构未验证 | schedule-get-etl-parameters |
| POST | saveScheduleJob | write | getScheduleJob.data 完整对象及 scheduleTasks、relations | 原值保存成功、多个时间字段变化；回读详情 | save-schedule-job |
| POST | saveScheduleTask | write | 完整 scheduleTasks[] 对象 | 原值保存成功，更新时间变化 | save-schedule-task |
| POST | cronTranslate | read | Body second、minute、hour、day、month、week、year（字符串） | data 翻译字符串；不证明触发时间 | cron-translate |
| POST | scheduleCheckOnline | read | 完整调度作业详情 | data 空数组的样本不能证明全部上线条件满足 | schedule-check-online |
| POST | scheduleJobOnlineSet | read | 完整调度作业详情 | data 父作业上线设置，样本父级 checkOnline=1、子项均 0 | schedule-job-online-set |
| POST | scheduleTaskOnlineSet | read | 完整调度任务对象 | data 父作业上线设置，样本子项仍全 0 | schedule-task-online-set |
| POST | scheduleOnline | write | 上线设置完整对象，设置所需任务 checkOnline | 全未勾选失败；单任务 checkOnline=1 实测成功，回查父作业及该任务 ONLINE；核对 Cron | schedule-online |
| POST | executeOnce | write | 执行设置，样本选择一项，commandParam、extendParams 为字符串 {} | 提交成功，未能完整关联实例及终态 | execute-once |
| POST | testExecuteJob | write | 作业执行设置，样本 runType=3 | 提交成功；本地源码可能重载父作业并将所有任务 checkOnline=1，现场未核实 | test-execute-job |
| POST | jobDebug | write | 作业执行设置，样本 runType=3 | 提交成功；本地接口标记 deprecated，现场未核实，优先核实当前有效契约 | job-debug |
| POST | getJobDebugLogs | read | Body 调度作业 id、orgId | data 调试记录；曾观察 STOP、RUNNING_EXECUTION，不能仅凭列表将实例关联到某次提交 | get-job-debug-logs |
| POST | pageTaskGroupQueue | read | Body index、size、key；样本 key.processName 筛选 | data 队列记录、count；id 为队列 ID，与 taskId、流程实例 ID 不同 | page-task-group-queue |
| POST | modifyPriority | write | Query 队列 id、priority、orgId，无 Body | 样本非隶属机构无权限失败，成功路径未验证 | modify-priority |
| POST | forceStartTask | write | Query 队列 id、orgId，无 Body | 样本非隶属机构无权限失败，成功路径未验证 | force-start-task |
| POST | transJobToScheduleJob | write | 集成 Job 含 tasks、executionModes、workCluster | data 调度作业数组；样本已有 BATCH 调度，未确认新建/持久化副作用 | trans-job-to-schedule-job |
| POST | createToScheduleJob | write | 集成 Job 含 tasks、executionModes、workCluster | 已有 BATCH 调度再次提交成功，回查 ID 未变；首次创建未验证 | create-to-schedule-job |
| POST | setScheduleTopics | write | Body 数组，元素 id、orgId、topicId | 实际写入，样本原值回查成功 | set-schedule-topics |
| POST | updateRemark | write | Body jobId（调度作业 ID）、orgId、remark | 样本原值写入成功 | schedule-update-remark |
| POST | tagOnline | write | Body releaseFlag、remark、scheduleJobs 数组 | 备注标记不等于真实上线，独立字段回查未保存 | tag-online |
| POST | scheduleJobOffline | write | 完整调度作业详情 | 实测父作业和任务 OFFLINE；Cron 仍存在，运行中实例影响未验证 | schedule-job-offline |
| POST | scheduleTaskOffline | write | 完整调度任务对象 | 已离线任务调用成功；在线到离线转换未验证 | schedule-task-offline |
| OPTIONS | saveScheduleHttpJob | read | Query orgId，无业务 Body；仅探测路由 | Allow: POST,OPTIONS，未执行 POST | save-schedule-http-job |
| POST | saveScheduleHttpJob | write | 契约 Query orgId、Body ScheduleJobDto | 仅有契约及 OPTIONS 路由证据；用户明确未测试 POST，不视为已验证保存能力 | save-schedule-http-job |

## 调度状态的边界

上线、执行、调试、下线是不同操作，实际执行可能运行多个任务。上线后实测存在未确认来源的 Cron，流程实例停止后父作业仍 ONLINE；下线后 Cron 仍保留。停止运行实例不等于下线，提交成功不等于实例完成。跨接口实测会话：schedule-session；不得用历史状态替代当前回查。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
