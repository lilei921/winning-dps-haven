# thread-pool-monitor-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-a6b831ab4edf"></a>
## POST /framework/profile/threadpool/headvalidate/set

- operationId：`setHeadValidateFlag`
- 摘要：未声明
- 描述：未声明
- 标签：["thread-pool-monitor-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| enable | query | False | 未声明 | `{"name":"enable","in":"query","required":false,"schema":{"type":"boolean","default":true}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseString](../models/P.md#schema-ProfileResponseString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseString"
        }
      }
    }
  }
}
```


<a id="op-e977e3cac9ab"></a>
## POST /framework/profile/threadpool/blockchains/set

- operationId：`setBlockChainsFlag`
- 摘要：未声明
- 描述：未声明
- 标签：["thread-pool-monitor-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| enable | query | False | 未声明 | `{"name":"enable","in":"query","required":false,"schema":{"type":"boolean","default":true}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseString](../models/P.md#schema-ProfileResponseString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseString"
        }
      }
    }
  }
}
```


<a id="op-201324204886"></a>
## GET /framework/profile/threadpool/state/all

- operationId：`allState`
- 摘要：未声明
- 描述：未声明
- 标签：["thread-pool-monitor-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseThreadPoolHealthResponse](../models/P.md#schema-ProfileResponseThreadPoolHealthResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseThreadPoolHealthResponse"
        }
      }
    }
  }
}
```


<a id="op-b64935501b03"></a>
## GET /framework/profile/threadpool/state/akso

- operationId：`aksoState`
- 摘要：未声明
- 描述：未声明
- 标签：["thread-pool-monitor-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseThreadPoolHealthResponse](../models/P.md#schema-ProfileResponseThreadPoolHealthResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseThreadPoolHealthResponse"
        }
      }
    }
  }
}
```
