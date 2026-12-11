# caliber

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-386483cf9a8c"></a>
## POST /api/v1/caliber/searchNodeJobs

- operationId：`searchNodeJobs`
- 摘要：未声明
- 描述：未声明
- 标签：["caliber"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[CaliberNodeTaskDetail](../models/C.md#schema-CaliberNodeTaskDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/CaliberNodeTaskDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListJobDetail](../models/W.md#schema-WinMvcResponseListJobDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListJobDetail"
        }
      }
    }
  }
}
```


<a id="op-a9294e023239"></a>
## POST /api/v1/caliber/saveNodeJobs

- operationId：`saveNodeJobs`
- 摘要：未声明
- 描述：未声明
- 标签：["caliber"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[CaliberNodeTaskDetail](../models/C.md#schema-CaliberNodeTaskDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/CaliberNodeTaskDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListJobDetail](../models/W.md#schema-WinMvcResponseListJobDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListJobDetail"
        }
      }
    }
  }
}
```


<a id="op-37f45c09d1be"></a>
## POST /api/v1/caliber/saveCaliberLineage

- operationId：`saveCaliberLineage`
- 摘要：未声明
- 描述：未声明
- 标签：["caliber"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[CaliberDetail](../models/C.md#schema-CaliberDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/CaliberDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseCaliberDetail](../models/W.md#schema-WinMvcResponseCaliberDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseCaliberDetail"
        }
      }
    }
  }
}
```


<a id="op-a74938613cca"></a>
## POST /api/v1/caliber/getNodeJobs

- operationId：`getNodeJobs`
- 摘要：未声明
- 描述：未声明
- 标签：["caliber"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[EtlCaliberNode](../models/E.md#schema-EtlCaliberNode)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlCaliberNode"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListJobDetail](../models/W.md#schema-WinMvcResponseListJobDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListJobDetail"
        }
      }
    }
  }
}
```


<a id="op-f80965e88f0d"></a>
## POST /api/v1/caliber/getCaliberLineage

- operationId：`getCaliberLineage`
- 摘要：未声明
- 描述：未声明
- 标签：["caliber"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[CaliberInfo](../models/C.md#schema-CaliberInfo)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/CaliberInfo"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseCaliberDetail](../models/W.md#schema-WinMvcResponseCaliberDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseCaliberDetail"
        }
      }
    }
  }
}
```
