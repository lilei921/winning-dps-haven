# ENV_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-629ee6a47a7f"></a>
## POST /api/v1/env/updateTaskGroupStatus

- operationId：`updateTaskGroupStatus`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | query | True | 未声明 | `{"name":"id","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| status | query | True | 未声明 | `{"name":"status","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-WinMvcResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponse"
        }
      }
    }
  }
}
```


<a id="op-542a0fd10a64"></a>
## POST /api/v1/env/setDefaultClusterById

- operationId：`setDefaultClusterById`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | query | True | 未声明 | `{"name":"id","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-eee9e19de012"></a>
## POST /api/v1/env/saveWorkerGroup

- operationId：`saveWorkerGroup`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[WorkerGroup](../models/W.md#schema-WorkerGroup)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/WorkerGroup"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-WinMvcResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponse"
        }
      }
    }
  }
}
```


<a id="op-66d0befccb99"></a>
## POST /api/v1/env/saveTaskGroup

- operationId：`saveTaskGroup`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskGroup](../models/T.md#schema-TaskGroup)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskGroup"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-WinMvcResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponse"
        }
      }
    }
  }
}
```


<a id="op-00dde2d79b4c"></a>
## POST /api/v1/env/saveDfClusterManager

- operationId：`saveDfClusterManager`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[DatatransferClusterManager](../models/D.md#schema-DatatransferClusterManager)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DatatransferClusterManager"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseDatatransferClusterManager](../models/W.md#schema-WinMvcResponseDatatransferClusterManager)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseDatatransferClusterManager"
        }
      }
    }
  }
}
```


<a id="op-0e8145a173a3"></a>
## POST /api/v1/env/queryAllGroup

- operationId：`queryAllGroup`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListString](../models/W.md#schema-WinMvcResponseListString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListString"
        }
      }
    }
  }
}
```


<a id="op-6ae3d0b69301"></a>
## POST /api/v1/env/pageWorkerGroup

- operationId：`pageWorkerGroup`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[PageSet](../models/P.md#schema-PageSet)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/PageSet"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```


<a id="op-b86792afbbd4"></a>
## POST /api/v1/env/pageTaskGroup

- operationId：`pageTaskGroup`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[PageSet](../models/P.md#schema-PageSet)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/PageSet"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```


<a id="op-89fd260e4612"></a>
## POST /api/v1/env/pageDfClusterManager

- operationId：`pageDfClusterManager`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[PageSet](../models/P.md#schema-PageSet)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/PageSet"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```


<a id="op-6c36b74982b1"></a>
## POST /api/v1/env/getWorkerGroups

- operationId：`getWorkerGroups`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[WorkerGroup](../models/W.md#schema-WorkerGroup)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/WorkerGroup"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseListWorkerGroup](../models/W.md#schema-WinMvcResponseListWorkerGroup)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListWorkerGroup"
        }
      }
    }
  }
}
```


<a id="op-4421bca6eb29"></a>
## POST /api/v1/env/getWorkerGroupList

- operationId：`getWorkerGroupList`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListWorkerGroup](../models/W.md#schema-WinMvcResponseListWorkerGroup)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListWorkerGroup"
        }
      }
    }
  }
}
```


<a id="op-33fa6825ae70"></a>
## POST /api/v1/env/getWorkerAddressList

- operationId：`getWorkerAddressList`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseSetString](../models/W.md#schema-WinMvcResponseSetString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSetString"
        }
      }
    }
  }
}
```


<a id="op-21c28b0eaf83"></a>
## POST /api/v1/env/getTaskGroups

- operationId：`getTaskGroups`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskGroup](../models/T.md#schema-TaskGroup)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskGroup"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseListTaskGroup](../models/W.md#schema-WinMvcResponseListTaskGroup)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskGroup"
        }
      }
    }
  }
}
```


<a id="op-5b0db7f5c370"></a>
## POST /api/v1/env/getNormalAlertGroups

- operationId：`getNormalAlertGroups`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListAlertGroup](../models/W.md#schema-WinMvcResponseListAlertGroup)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListAlertGroup"
        }
      }
    }
  }
}
```


<a id="op-46673a7de163"></a>
## POST /api/v1/env/getDfClusterManagers

- operationId：`getDfClusterManagers`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[DatatransferClusterManager](../models/D.md#schema-DatatransferClusterManager)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/DatatransferClusterManager"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseListDatatransferClusterManager](../models/W.md#schema-WinMvcResponseListDatatransferClusterManager)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListDatatransferClusterManager"
        }
      }
    }
  }
}
```


<a id="op-ff6c61418393"></a>
## POST /api/v1/env/getDfClusterManagerById

- operationId：`getDfClusterManagerById`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | query | True | 未声明 | `{"name":"id","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseDatatransferClusterManager](../models/W.md#schema-WinMvcResponseDatatransferClusterManager)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseDatatransferClusterManager"
        }
      }
    }
  }
}
```


<a id="op-de00b19ccfa1"></a>
## POST /api/v1/env/deleteWorkerGroupById

- operationId：`deleteWorkerGroupById`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | query | True | 未声明 | `{"name":"id","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-ed14a17d685a"></a>
## POST /api/v1/env/deleteDfClusterManagerById

- operationId：`deleteDfClusterManagerById`
- 摘要：未声明
- 描述：未声明
- 标签：["ENV_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | query | True | 未声明 | `{"name":"id","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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
