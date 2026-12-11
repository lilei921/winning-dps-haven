# druid-pool-monitor-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-ed5a1b891b10"></a>
## GET /framework/profile/dbpool/state

- operationId：`state_1`
- 摘要：未声明
- 描述：未声明
- 标签：["druid-pool-monitor-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseDruidPoolHealthResponse](../models/P.md#schema-ProfileResponseDruidPoolHealthResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseDruidPoolHealthResponse"
        }
      }
    }
  }
}
```


<a id="op-ff7388a720aa"></a>
## GET /framework/profile/dbpool/active-connections

- operationId：`activeConnections`
- 摘要：未声明
- 描述：未声明
- 标签：["druid-pool-monitor-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dataSource | query | False | 未声明 | `{"name":"dataSource","in":"query","required":false,"schema":{"type":"string"}}` |
| topN | query | False | 未声明 | `{"name":"topN","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":50}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseListDruidActiveConnectionStatus](../models/P.md#schema-ProfileResponseListDruidActiveConnectionStatus)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseListDruidActiveConnectionStatus"
        }
      }
    }
  }
}
```
