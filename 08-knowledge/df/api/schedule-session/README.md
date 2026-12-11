# 调度接口补测会话记录（2026-12-11）

本目录是 2026-12-11 调度接口补测的**会话证据**，不是接口文档。25 个接口已按「一接口一目录」放在上一层的 kebab-case 目录中；这里只保留跨接口的状态快照和测试过程。

测试使用组织 `490029692674048`、调度作业 `542387322699776`。删除接口按用户要求不测试。`getExecuteParam` 响应中密码已脱敏。执行一次、测试执行和调试接口均返回提交成功；实例最终结果尚未全部确认。

## 证据文件

- 上线回查：[after-online.json](after-online.json)
- 写入后回查：[after-writes.json](after-writes.json)
- 用户停止后实例查询：[user-stopped-processes.json](user-stopped-processes.json)
- 用户停止后作业回查：[user-stopped-job.json](user-stopped-job.json)
- 调试记录回查：[latest-processes.json](latest-processes.json)
- 队列/流程/作业快照：[queue-before-response.json](queue-before-response.json)、[queue-after-response.json](queue-after-response.json)、[process-before-request.json](process-before-request.json)、[process-before-response.json](process-before-response.json)、[process-after-response.json](process-after-response.json)、[job-after-response.json](job-after-response.json)
- 继续测试前后：[continue-before/response.json](continue-before/response.json)、[continue-after/response.json](continue-after/response.json)

[调试记录回查](latest-processes.json)显示 3 条 `STOP`、2 条 `RUNNING_EXECUTION`；不能仅凭时间将每条实例准确归因到某次提交。[按作业名称筛选的队列记录](../page-task-group-queue/target-response.json)返回 11 条，混有其他时刻的实例。

## 用户停止后的状态（2026-12-11）

用户确认自行停止了此前运行的作业，且没有设置 Cron。[停止后实例查询](user-stopped-processes.json)显示 5 条实例均为 `STOP`；停止后的[作业回查](user-stopped-job.json)显示父作业与 1 条任务仍为 `ONLINE`，`crontab=0 0/10 * * * ?`。为避免继续触发，随后调用 [scheduleJobOffline](../schedule-job-offline/README.md)，回查父作业和 9 条任务均为 `OFFLINE`，Cron 值仍保留。Cron 值何时、如何产生未核实。

用户随后授权继续测试，依然不测试删除。后续实测见 [scheduleTaskOffline](../schedule-task-offline/README.md)、[createToScheduleJob](../create-to-schedule-job/README.md)、[saveScheduleHttpJob](../save-schedule-http-job/README.md)。

`deleteScheduleJob`、`deleteScheduleTask` 按用户要求不测试。随后以测试作业中已释放的队列记录测试 [modifyPriority](../modify-priority/README.md) 和 [forceStartTask](../force-start-task/README.md)：均业务失败，提示非隶属机构。两次仅验证失败路径；回查目标队列仍为 `RELEASE`、流程为 `STOP`，作业仍为 `OFFLINE`。接口成功路径和权限失败原因待核。
