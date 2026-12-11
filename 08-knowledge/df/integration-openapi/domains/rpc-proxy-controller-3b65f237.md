# rpc-proxy-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-568e47afed10"></a>
## POST /api/akso/proxy/remote/call

- operationId：`call`
- 摘要：未声明
- 描述：未声明
- 标签：["rpc-proxy-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| XX-ACTION | header | True | 未声明 | `{"name":"XX-ACTION","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "array",
        "items": {
          "type": "string"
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
          "type": "string"
        }
      }
    }
  }
}
```
