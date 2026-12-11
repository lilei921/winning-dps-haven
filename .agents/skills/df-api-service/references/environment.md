# 环境与工作组

下表列出完整网关路径。

集群查询另见 [datasource](datasource.md)；执行时使用真实工作组与集群配置，不复用样本中的环境标识。

| Method | Path | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|
| POST | /dataintegration/api/v1/env/getWorkerGroups | read | 无 Body 或 {} 均实测成功，无 query | data 工作组对象数组；返回地址不能证明节点可用 | get-worker-groups |

Worker Group、Cluster、Tenant、Environment 是不同配置维度，不能因名称相近互相替代。其他环境接口在集成 OpenAPI 查阅，未逐项实测。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
