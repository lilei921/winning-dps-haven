# 查询告警组列表：getNormalAlertGroups

- 用途：查询调度作业可选通知告警组，用于绑定 `ScheduleJobDto.warningGroupId`。
- 方法与路径：`POST /dataintegration/api/v1/env/getNormalAlertGroups`（无 Query、无 Body；Restish 命令 `df-integration get-normal-alert-groups`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回 1 条（`id="1"`, `groupName="default admin warning group"`）。
- 核心字段：`id`（string）、`groupName`、`alertInstanceIds`、`description`。
- 完整报文：[响应](response.json)。
