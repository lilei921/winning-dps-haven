# app-info-rpc

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-d1546c5bbfb7"></a>
## GET /swagger-resources/api-info/query

- operationId：`testQuery`
- 摘要：未声明
- 描述：未声明
- 标签：["app-info-rpc"]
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
