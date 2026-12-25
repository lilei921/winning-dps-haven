# 标签 SQL 控制器：tag-sql

- 路径前缀：`/dataintegration/api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}`
- OpenAPI 声明 6 个操作：
  - `GET .../steps/{stepId}?orgId=<orgId>`（`df-integration get-detail <job-id> <task-id> <step-id> <org-id>`）
  - `GET .../steps/{stepId}/versions?orgId=<orgId>`（`df-integration list-versions <job-id> <task-id> <step-id> <org-id>`）
  - `GET .../steps/{stepId}/versions/{versionId}?orgId=<orgId>`（`df-integration get-version <job-id> <task-id> <step-id> <version-id> <org-id>`）
  - `POST .../steps/{stepId}/analysis?orgId=<orgId>`（`df-integration analyze ...`）
  - `PUT .../steps/{stepId}?orgId=<orgId>`（`df-integration save ...`）
  - `PUT .../steps/{stepId}/target?orgId=<orgId>`（`df-integration select-target ...`）
- 2026-12-17 实测边界：在机构 `490029647110144` 上分别对新建 ODR 作业（`etlType=3`）与携带持久化 `ExecuteScript` 步骤的普通作业（`etlType=0`）调用 `get-detail` 和 `list-versions`，网关均正常到达并返回 HTTP 200、`success=false`，业务提示 **`标签作业、任务或ExecuteScript步骤不存在`**。证实本控制器专用于特定标签作业（`tagJob` 体系）的 `ExecuteScript` 步骤，不适用于普通 `etlType=0/3` 作业。
- 样本报文：[非标签作业响应](response-non-tag-job.json)。
