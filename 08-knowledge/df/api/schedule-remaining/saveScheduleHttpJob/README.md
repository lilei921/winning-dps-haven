# HTTP 调度作业保存：saveScheduleHttpJob（待实测）

OpenAPI 列有 `POST /api/v1/schedule/saveScheduleHttpJob`，请求体为 `ScheduleJobDto`，并声明查询参数 `orgId`。2026-12-11 对 `http://172.17.1.96:8888/dataintegration/api/v1/schedule/saveScheduleHttpJob?orgId=490029692674048` 发送 OPTIONS，HTTP 200，`Allow: POST,OPTIONS`，见[响应](options-response.json)。

OPTIONS 只说明路由接受的方法，不代表 POST 已验证。当前列表样本中未识别出 HTTP 调度作业。用户已明确要求不测试本接口，未发送 POST。
