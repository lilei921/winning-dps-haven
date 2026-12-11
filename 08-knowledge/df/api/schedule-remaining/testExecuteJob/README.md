# 调度测试执行：testExecuteJob

`POST /dataintegration/api/v1/schedule/testExecuteJob`；`application/json`；2026-12-11 在组织 `490029692674048` 实测。网关前缀 `http://172.17.1.96:8888`，请求头 `accept-system-org: 490029692674048`、`authorization: <authorization>`。认证信息未保存。

## 入参和调用关系

传入测试作业执行设置对象；请求中 `runType=3`。

[请求](request.json) | [响应](response.json)。需要作业和任务对象的请求来自已有 `getScheduleJob` 或 `getTaskDetails` 的数据；具体完整字段以本次请求为准。

## 返回与边界

HTTP 200、`success=true`、`data="成功！"`，表示提交成功。**本地源码会重新加载父作业并将所有调度任务的 `checkOnline` 设为 `1`**，不能认为只执行请求中选中的一条；现场版本是否一致未核实。

HTTP 200 不等于业务成功。仅验证本次一个组织、一个作业及请求体，其他入参、权限和场景未测试。执行接口可能运行真实任务；保存与更新接口实际写入。
