# 查询流程运行状态枚举：getWorkflowExecutionStatus

- 用途：获取 DF 调度流程实例的全部标准运行状态编码与中文分组树。
- 方法与路径：`POST /dataintegration/api/v1/common/getWorkflowExecutionStatus`（无 Query、无 Body；Restish 命令 `df-integration get-workflow-execution-status`）。
- 实测时间：2026-12-17（UTC+8），HTTP 200，`success=true`，返回 3 大分组（`100` 运行中 / `200` 成功 / `300` 失败）及全部子状态码。
- 完整报文：[响应](response.json)。
