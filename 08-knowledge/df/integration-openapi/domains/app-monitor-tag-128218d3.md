# APP_MONITOR_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-b026a22657b3"></a>
## GET /api/v1/appmonitor/{nodeType}

- operationId：`listServer`
- 摘要：未声明
- 描述：未声明
- 标签：["APP_MONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| nodeType | path | True | 未声明 | `{"name":"nodeType","in":"path","required":true,"schema":{"type":"string","enum":["ALL_SERVERS","MASTER","MASTER_NODE_LOCK","STREAMING_MASTER_NODE_LOCK","MASTER_FAILOVER_LOCK","STREAMING_MASTER_FAILOVER_LOCK","MASTER_TASK_GROUP_COORDINATOR_LOCK","WORKER","ALERT_SERVER","ALERT_LOCK"]}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListServer](../models/W.md#schema-WinMvcResponseListServer)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListServer"
        }
      }
    }
  }
}
```


<a id="op-9d6b978c2ef4"></a>
## GET /api/v1/appmonitor/databases

- operationId：`getDatabaseState`
- 摘要：未声明
- 描述：未声明
- 标签：["APP_MONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListDatabaseMetrics](../models/W.md#schema-WinMvcResponseListDatabaseMetrics)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListDatabaseMetrics"
        }
      }
    }
  }
}
```
