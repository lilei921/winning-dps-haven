# akso-check-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-bcdcf0eb380d"></a>
## GET /framework/service/akso/check/class/loadable

- operationId：`checkClassLoadable`
- 摘要：未声明
- 描述：未声明
- 标签：["akso-check-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseBoolean](../models/W.md#schema-WinMvcResponseBoolean)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseBoolean"
        }
      }
    }
  }
}
```


<a id="op-351fd1175f8b"></a>
## POST /framework/service/akso/check/class/loadable

- operationId：`checkClassLoadable_1`
- 摘要：未声明
- 描述：未声明
- 标签：["akso-check-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseBoolean](../models/W.md#schema-WinMvcResponseBoolean)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseBoolean"
        }
      }
    }
  }
}
```


<a id="op-96c426cf01d1"></a>
## POST /framework/service/akso/check/queryAll

- operationId：`getAllCheckInfo`
- 摘要：未声明
- 描述：未声明
- 标签：["akso-check-controller"]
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

引用模型：[WinMvcResponseListAksoCheckInfo](../models/W.md#schema-WinMvcResponseListAksoCheckInfo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListAksoCheckInfo"
        }
      }
    }
  }
}
```
