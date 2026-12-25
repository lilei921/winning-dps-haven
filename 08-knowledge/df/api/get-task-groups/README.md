# 查询任务组列表：getTaskGroups

- 用途：查询可用任务组（并发配额控制），用于绑定调度任务 `taskGroupId`。
- 方法与路径：`POST /dataintegration/api/v1/env/getTaskGroups`（无 Query，Body `{}`；Restish 命令 `df-integration get-task-groups`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回 39 条任务组。
- 核心字段：`id`（string）、`name`、`projectCode`、`groupSize`、`useSize`、`status`（如 `YES`）。
- 样本报文：[请求](request.json) | [响应样本（前 5 条）](response-sample.json)。
