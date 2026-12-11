# classload-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-0fdf9b031d87"></a>
## GET /framework/profile/class/loaded-classes

- operationId：`getLoadedClasses`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-3924b705c4dc"></a>
## GET /framework/profile/class/state

- operationId：`classState_1`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-78e36f785f6f"></a>
## PUT /framework/profile/class/state

- operationId：`classState`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-9ea7224aa819"></a>
## POST /framework/profile/class/state

- operationId：`classState_5`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-5b64d637c9a7"></a>
## DELETE /framework/profile/class/state

- operationId：`classState_4`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-2b8d3207b205"></a>
## OPTIONS /framework/profile/class/state

- operationId：`classState_6`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-73de4d8c8d16"></a>
## HEAD /framework/profile/class/state

- operationId：`classState_3`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-676d66379dcb"></a>
## PATCH /framework/profile/class/state

- operationId：`classState_2`
- 摘要：未声明
- 描述：未声明
- 标签：["classload-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| className | query | True | 未声明 | `{"name":"className","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ProfileResponseMapStringObject](../models/P.md#schema-ProfileResponseMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ProfileResponseMapStringObject"
        }
      }
    }
  }
}
```
