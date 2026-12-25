# 删除调度任务：deleteScheduleTask

- 用途：删除调度作业下的单条调度任务记录。
- 方法与路径：`POST /dataintegration/api/v1/schedule/deleteScheduleTask`（无 Query；Body 为 `getScheduleChild` 或 `getScheduleJob` 返回的单条 `scheduleTasks[]` 对象；Restish 命令 `df-integration delete-schedule-task`）。
- **此接口实际写入/删除。** 2026-12-17（UTC+8）在机构 `490029647110144` 对隔离测试调度作业 `544425326288896` 下两条重复子任务实测删除均返回 `success=true, data="成功！"`，随后允许 `deleteScheduleJob` 正常删除父调度作业。
- 样本报文：[请求](request.json) | [响应](response.json)。
