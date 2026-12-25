# 删除调度作业：deleteScheduleJob

- 用途：删除离线调度作业。
- 方法与路径：`POST /dataintegration/api/v1/schedule/deleteScheduleJob`（无 Query；Body 为目标调度作业对象；Restish 命令 `df-integration delete-schedule-job`）。
- **此接口实际写入/删除。** 2026-12-17（UTC+8）在机构 `490029647110144` 实测清理隔离测试调度作业 `544425326288896`：
  - 若调度下存在重复 `taskId` 的 `scheduleTasks`（见 `batchCreateSchedule` 坑点），直接删除报 `10001: Duplicate key EtlTask`；
  - 经 `getScheduleChild` + `deleteScheduleTask` 清理子任务后，调用本接口返回 `success=true, data="成功！"`，经 `pageEtlScheduleJob` 回查剩余 `0` 条。
- 样本报文：[请求](request.json) | [响应](response.json)。
