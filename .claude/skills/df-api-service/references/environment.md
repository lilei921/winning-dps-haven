# 环境与工作组

下表列出完整网关路径。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

集群查询另见 [datasource](datasource.md)；执行时使用真实工作组与集群配置，不复用样本中的环境标识。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | /dataintegration/api/v1/env/getWorkerGroups | `df-integration get-worker-groups` | read | 无 Body（传 `-`）或 {} 均实测成功，无 query | data 工作组对象数组；返回地址不能证明节点可用 | get-worker-groups |
| POST | /dataintegration/api/v1/env/getDfClusterManagers | `df-integration get-df-cluster-managers <org-id>` | read | Query orgId；Body {} | data 集群管理器数组；**必须取字符串 `clusterId`，勿取裸整数 `id`（长 ID 超 JS 安全整数）**；模型含账号/密码字段，按敏感响应保护 | get-df-cluster-managers |
| POST | /dataintegration/api/v1/env/getNormalAlertGroups | `df-integration get-normal-alert-groups` | read | 无 Query、无 Body（传 `-`） | data 告警组数组（string `id`、`groupName`、`alertInstanceIds`）；绑定调度 `warningGroupId` | get-normal-alert-groups |
| POST | /dataintegration/api/v1/env/getTaskGroups | `df-integration get-task-groups` | read | 无 Query；Body {} | data 任务组数组（string `id`、`name`、`groupSize`、`useSize`、`status`）；绑定调度任务 `taskGroupId` | get-task-groups |

Worker Group、Cluster、Tenant、Environment 是不同配置维度，不能因名称相近互相替代。其他环境接口在集成 OpenAPI 查阅，未逐项实测。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
