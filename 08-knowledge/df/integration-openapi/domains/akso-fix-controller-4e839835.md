# akso-fix-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-9297a1df264b"></a>
## POST /framework/service/fix/reflect

- operationId：`reflect`
- 摘要：未声明
- 描述：未声明
- 标签：["akso-fix-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| akso-token | header | False | 未声明 | `{"name":"akso-token","in":"header","required":false,"schema":{"type":"string"}}` |

### 请求体

引用模型：[ReflectFixInputDTO](../models/R.md#schema-ReflectFixInputDTO)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ReflectFixInputDTO"
      }
    }
  },
  "required": true
}
```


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
