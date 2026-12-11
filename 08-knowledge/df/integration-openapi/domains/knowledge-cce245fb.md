# knowledge

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-3b112f632ae6"></a>
## POST /api/v1/knowledge/saveJobAdapterRelations

- operationId：`saveJobAdapterRelations`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[DkJobAdapterSaveRequest](../models/D.md#schema-DkJobAdapterSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DkJobAdapterSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultVoid](../models/R.md#schema-ResultVoid)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultVoid"
        }
      }
    }
  }
}
```


<a id="op-7cee4d35ccc2"></a>
## POST /api/v1/knowledge/listDkJob

- operationId：`listDkJob`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[DkJobListRequest](../models/D.md#schema-DkJobListRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DkJobListRequest"
      }
    }
  }
}
```


### 响应

引用模型：[ResultIPageDkJobListItemDto](../models/R.md#schema-ResultIPageDkJobListItemDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultIPageDkJobListItemDto"
        }
      }
    }
  }
}
```


<a id="op-4d0fdba088cd"></a>
## POST /api/v1/knowledge/listDkDatasource

- operationId：`listDkDatasource`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultIPageDkDatasource](../models/R.md#schema-ResultIPageDkDatasource)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultIPageDkDatasource"
        }
      }
    }
  }
}
```


<a id="op-25aa1aa0a277"></a>
## POST /api/v1/knowledge/listDkClusterManager

- operationId：`listDkClusterManager`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultIPageDkClusterManager](../models/R.md#schema-ResultIPageDkClusterManager)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultIPageDkClusterManager"
        }
      }
    }
  }
}
```


<a id="op-b2218742fdd9"></a>
## POST /api/v1/knowledge/import

- operationId：`importKnowledge`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| targetPlatform | query | True | 未声明 | `{"name":"targetPlatform","in":"query","required":true,"schema":{"type":"string"}}` |
| dkVersion | query | False | 未声明 | `{"name":"dkVersion","in":"query","required":false,"schema":{"type":"string","default":"V2612"}}` |

### 请求体

```json
{
  "content": {
    "application/json": {
      "schema": {
        "required": [
          "file"
        ],
        "type": "object",
        "properties": {
          "file": {
            "type": "string",
            "format": "binary"
          }
        }
      }
    }
  }
}
```


### 响应

引用模型：[ResultDkImportResult](../models/R.md#schema-ResultDkImportResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultDkImportResult"
        }
      }
    }
  }
}
```


<a id="op-3eb5499e2d4e"></a>
## POST /api/v1/knowledge/getSysConfigs

- operationId：`getSysConfigs`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[DkSysConfig](../models/D.md#schema-DkSysConfig)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DkSysConfig"
      }
    }
  }
}
```


### 响应

引用模型：[ResultListDkSysConfig](../models/R.md#schema-ResultListDkSysConfig)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultListDkSysConfig"
        }
      }
    }
  }
}
```


<a id="op-96172b8f52c2"></a>
## POST /api/v1/knowledge/getJobAdapterRelations

- operationId：`getJobAdapterRelations`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[DkJobAdapterQueryRequest](../models/D.md#schema-DkJobAdapterQueryRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DkJobAdapterQueryRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultDkJobAdapterDetailDto](../models/R.md#schema-ResultDkJobAdapterDetailDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultDkJobAdapterDetailDto"
        }
      }
    }
  }
}
```


<a id="op-75f07ff4132e"></a>
## POST /api/v1/knowledge/getFirmConfigs

- operationId：`getFirmConfigs`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[DkFirmConfig](../models/D.md#schema-DkFirmConfig)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DkFirmConfig"
      }
    }
  }
}
```


### 响应

引用模型：[ResultListDkFirmConfig](../models/R.md#schema-ResultListDkFirmConfig)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultListDkFirmConfig"
        }
      }
    }
  }
}
```


<a id="op-b7d3dd43f747"></a>
## POST /api/v1/knowledge/getAdapterOptions

- operationId：`getAdapterOptions`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultDkAdapterOptionsDto](../models/R.md#schema-ResultDkAdapterOptionsDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultDkAdapterOptionsDto"
        }
      }
    }
  }
}
```


<a id="op-f25e48309c15"></a>
## GET /api/v1/knowledge/getDkDatasource/{id}

- operationId：`getDkDatasource`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | path | True | 未声明 | `{"name":"id","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| targetPlatform | query | True | 未声明 | `{"name":"targetPlatform","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultDkDatasource](../models/R.md#schema-ResultDkDatasource)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultDkDatasource"
        }
      }
    }
  }
}
```


<a id="op-0706ba093758"></a>
## GET /api/v1/knowledge/getDkClusterManager/{id}

- operationId：`getDkClusterManager`
- 摘要：未声明
- 描述：未声明
- 标签：["knowledge"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | path | True | 未声明 | `{"name":"id","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| targetPlatform | query | True | 未声明 | `{"name":"targetPlatform","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultDkClusterManager](../models/R.md#schema-ResultDkClusterManager)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultDkClusterManager"
        }
      }
    }
  }
}
```
