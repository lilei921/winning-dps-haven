# 查询任务运行状态枚举：getTaskExecutionStatus

- 用途：获取 DF 任务实例的全部标准运行状态编码与中文分组树。
- 方法与路径：`POST /dataintegration/api/v1/common/getTaskExecutionStatus`（无 Query、无 Body；Restish 命令 `df-integration get-task-execution-status`）。
- 实测时间：2026-12-17（UTC+8），HTTP 200，`success=true`，返回 3 大分组：`100` 运行中（0 提交成功 / 1 正在执行 / 12 延时执行 / 17 派发）、`200` 成功（7 成功 / 13 强制成功）、`300` 失败（含暂停/停止/失败/容错/终止等）。
- 完整报文：[响应](response.json)。
