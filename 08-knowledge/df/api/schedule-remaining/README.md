# 调度接口补充实测

本目录记录使用组织 `490029692674048`、测试调度作业 `542387322699776` 的实测。删除接口按用户要求不测试。`getExecuteParam` 响应中密码已脱敏。

- [`cronTranslate`：Cron 表达式翻译](cronTranslate/README.md)
- [`getEtlParameters`：调度作业 ETL 参数查询](getEtlParameters/README.md)
- [`getExecuteParam`：调度任务执行参数查询](getExecuteParam/README.md)
- [`getJobDebugLogs`：查询调度作业调试记录](getJobDebugLogs/README.md)
- [`getScheduleTree`：查询调度作业树](getScheduleTree/README.md)
- [`pageTaskGroupQueue`：分页查询任务组队列](pageTaskGroupQueue/README.md)
- [`scheduleCheckOnline`：检查调度上线条件](scheduleCheckOnline/README.md)
- [`scheduleJobOnlineSet`：获取调度作业上线设置](scheduleJobOnlineSet/README.md)
- [`scheduleTaskOnlineSet`：获取调度任务上线设置](scheduleTaskOnlineSet/README.md)
- [`getExecuteSettings`：获取调度作业执行设置](getExecuteSettings/README.md)
- [`scheduleOnline`：调度上线：未勾选任务](scheduleOnline/README.md)
- [`scheduleOnline-selected`：调度上线：勾选任务](scheduleOnline-selected/README.md)
- [`executeOnce`：立即执行一次](executeOnce/README.md)

执行一次、测试执行和调试接口均返回提交成功；实例最终结果尚未全部确认。上线后回查结果见 [after-online.json](after-online.json)。

- [`testExecuteJob`：调度测试执行](testExecuteJob/README.md)
- [`jobDebug`：调度作业调试](jobDebug/README.md)
- [`transJobToScheduleJob`：集成作业转换调度作业](transJobToScheduleJob/README.md)
- [`saveScheduleTask`：保存调度任务](saveScheduleTask/README.md)
- [`setScheduleTopics`：设置调度主题](setScheduleTopics/README.md)
- [`updateRemark`：更新调度备注](updateRemark/README.md)

[调试记录回查](latest-processes.json)：本次查询显示 3 条 `STOP`、2 条 `RUNNING_EXECUTION`；不能仅凭时间将每条实例准确归因到某次提交。[按作业名称筛选的队列记录](pageTaskGroupQueue/target-response.json)返回 11 条，混有其他时刻的实例。

- [`tagOnline`：设置调度备注上线标记](tagOnline/README.md)
- [`scheduleJobOffline`：下线测试调度](scheduleJobOffline/README.md)

## 用户停止后的状态（2026-12-11）

用户确认自行停止了此前运行的作业，且没有设置 Cron。[停止后实例查询](user-stopped-processes.json)显示 5 条实例均为 `STOP`；停止后的[作业回查](user-stopped-job.json)显示父作业与 1 条任务仍为 `ONLINE`，`crontab=0 0/10 * * * ?`。为避免继续触发，随后调用 `scheduleJobOffline`，回查父作业和 9 条任务均为 `OFFLINE`，Cron 值仍保留。Cron 值何时、如何产生未核实。

用户随后授权继续测试，依然不测试删除。后续实测：

- [`scheduleTaskOffline`](scheduleTaskOffline/README.md)：对已离线任务调用成功，未验证在线到离线的转换。
- [`createToScheduleJob`](createToScheduleJob/README.md)：已有 BATCH 调度的作业再次提交成功，回查仍为 1 条离线调度。
- [`saveScheduleHttpJob`](saveScheduleHttpJob/README.md)：OPTIONS 返回支持 POST，按用户要求不测试 POST；此前仅做 OPTIONS 检查。

`deleteScheduleJob`、`deleteScheduleTask` 按用户要求不测试。随后以测试作业中已释放的队列记录测试：

- [`modifyPriority`](modifyPriority/README.md)：传入队列 ID 和原优先级，业务失败，提示非隶属机构。
- [`forceStartTask`](forceStartTask/README.md)：传入同一队列 ID，业务失败，提示非隶属机构。

两次仅验证失败路径；回查目标队列仍为 `RELEASE`、流程为 `STOP`，作业仍为 `OFFLINE`。接口成功路径和权限失败原因待核。
