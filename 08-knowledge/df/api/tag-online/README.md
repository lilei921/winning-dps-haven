# 设置调度备注上线标记：tagOnline

`POST /dataintegration/api/v1/schedule/tagOnline`；2026-12-11 在组织 `490029692674048` 测试。请求体含 `releaseFlag`、`remark` 和 `scheduleJobs` 数组，本次传入目标调度作业和已有任务的当前值；这是实际写入操作。

[请求](request.json) | [响应](response.json)。本次 HTTP 200、`success=true`、`data="成功！"`。标记与真正的调度上线状态不能混为一谈；该调用后的独立字段回查未保存，具体影响以现场为准。仅验证一个已有作业的当前值；其他标记值和备注未验证。
