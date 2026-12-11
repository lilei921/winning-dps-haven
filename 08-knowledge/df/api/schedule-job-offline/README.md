# 下线调度作业：scheduleJobOffline

`POST /dataintegration/api/v1/schedule/scheduleJobOffline`，JSON 请求。2026-12-11 在组织 `490029692674048` 对测试调度作业 `542387322699776` 操作：由于上线后回查发现作业 `ONLINE` 且存在 Cron `0 0/10 * * * ?`，为避免继续触发而下线。此前用户已停止流程实例，并明确不测试删除。

请求使用此前 `getScheduleJob.data` 的完整调度作业对象：[请求](request.json) | [响应](response.json) | [下线后回查](after-response.json)。请求头 `accept-system-org: 490029692674048`、`authorization: <authorization>`，真实认证值未保存。

本次 HTTP 200、`success=true`、`data="成功！"`。回查父作业 `releaseState=OFFLINE`，9 个调度任务均为 `OFFLINE`；`crontab` 仍为 `0 0/10 * * * ?`。这是一次实际状态变更，不代表删除或清空 Cron。用户表示没有设置 Cron，具体由哪个环节写入尚未核实。

仅测试一个已上线的普通 BATCH 作业；下线对运行中的实例、其他作业类型和错误场景的效果未验证。HTTP 200 应结合 `success` 判断。
