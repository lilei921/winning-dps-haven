# swagger-access-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-90a68cac8a49"></a>
## POST /framework/swagger/extend

- operationId：`extend`
- 摘要：未声明
- 描述：未声明
- 标签：["swagger-access-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| additionalMinutes | query | False | 未声明 | `{"name":"additionalMinutes","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":10}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseSwaggerActivateOutputDTO](../models/W.md#schema-WinMvcResponseSwaggerActivateOutputDTO)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSwaggerActivateOutputDTO"
        }
      }
    }
  }
}
```


<a id="op-3ef22efea206"></a>
## POST /framework/swagger/deactivate

- operationId：`deactivate`
- 摘要：未声明
- 描述：未声明
- 标签：["swagger-access-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseSwaggerActivateOutputDTO](../models/W.md#schema-WinMvcResponseSwaggerActivateOutputDTO)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSwaggerActivateOutputDTO"
        }
      }
    }
  }
}
```


<a id="op-da5427465b2a"></a>
## POST /framework/swagger/activate

- operationId：`activate`
- 摘要：未声明
- 描述：未声明
- 标签：["swagger-access-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| duration | query | False | 未声明 | `{"name":"duration","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":10}}` |
| token | query | False | 未声明 | `{"name":"token","in":"query","required":false,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseSwaggerActivateOutputDTO](../models/W.md#schema-WinMvcResponseSwaggerActivateOutputDTO)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSwaggerActivateOutputDTO"
        }
      }
    }
  }
}
```


<a id="op-5e40ff9e7741"></a>
## GET /framework/swagger/status

- operationId：`getStatus`
- 摘要：未声明
- 描述：未声明
- 标签：["swagger-access-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseSwaggerStatusOutputDTO](../models/W.md#schema-WinMvcResponseSwaggerStatusOutputDTO)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSwaggerStatusOutputDTO"
        }
      }
    }
  }
}
```
