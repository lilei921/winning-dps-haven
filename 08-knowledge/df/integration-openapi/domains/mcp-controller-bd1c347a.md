# mcp-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-d8bfc294db75"></a>
## GET /mcp

- operationId：`blankGet`
- 摘要：未声明
- 描述：未声明
- 标签：["mcp-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

```json
{
  "200": {
    "description": "OK"
  }
}
```


<a id="op-41c9e7080488"></a>
## POST /mcp

- operationId：`handleMcpMessage`
- 摘要：未声明
- 描述：未声明
- 标签：["mcp-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "additionalProperties": {
          "type": "object"
        }
      }
    }
  },
  "required": true
}
```


### 响应

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "type": "object",
          "additionalProperties": {
            "type": "object"
          }
        }
      }
    }
  }
}
```


<a id="op-915ad0035d1b"></a>
## GET /mcp/ping

- operationId：`ping`
- 摘要：未声明
- 描述：未声明
- 标签：["mcp-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "type": "object",
          "additionalProperties": {
            "type": "object"
          }
        }
      }
    }
  }
}
```
