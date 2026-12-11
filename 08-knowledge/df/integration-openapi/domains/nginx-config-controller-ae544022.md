# nginx-config-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-1f502b954adb"></a>
## POST /framework/service/nginx/upstream/queryAll

- operationId：`getAllNginxUpstreamConfig`
- 摘要：未声明
- 描述：未声明
- 标签：["nginx-config-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinRpcResponse](../models/W.md#schema-WinRpcResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinRpcResponse"
        }
      }
    }
  }
}
```


<a id="op-43af7579d715"></a>
## POST /framework/service/nginx/queryAll

- operationId：`getAllNginxConfig`
- 摘要：未声明
- 描述：未声明
- 标签：["nginx-config-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinRpcResponse](../models/W.md#schema-WinRpcResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinRpcResponse"
        }
      }
    }
  }
}
```
