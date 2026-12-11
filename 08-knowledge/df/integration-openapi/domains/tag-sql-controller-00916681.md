# tag-sql-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-1156d891aa67"></a>
## GET /api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}

- operationId：`getDetail`
- 摘要：未声明
- 描述：未声明
- 标签：["tag-sql-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | path | True | 未声明 | `{"name":"taskId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| stepId | path | True | 未声明 | `{"name":"stepId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseTagSqlDetail](../models/W.md#schema-WinMvcResponseTagSqlDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTagSqlDetail"
        }
      }
    }
  }
}
```


<a id="op-ad23be2467a0"></a>
## PUT /api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}

- operationId：`save`
- 摘要：未声明
- 描述：未声明
- 标签：["tag-sql-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | path | True | 未声明 | `{"name":"taskId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| stepId | path | True | 未声明 | `{"name":"stepId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TagSqlSaveRequest](../models/T.md#schema-TagSqlSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "operator": {
            "type": "string"
          },
          "request": {
            "$ref": "#/components/schemas/TagSqlSaveRequest"
          }
        }
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTagSqlDetail](../models/W.md#schema-WinMvcResponseTagSqlDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTagSqlDetail"
        }
      }
    }
  }
}
```


<a id="op-80086101c847"></a>
## PUT /api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/target

- operationId：`selectTarget`
- 摘要：未声明
- 描述：未声明
- 标签：["tag-sql-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | path | True | 未声明 | `{"name":"taskId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| stepId | path | True | 未声明 | `{"name":"stepId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TagSqlTargetRequest](../models/T.md#schema-TagSqlTargetRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "operator": {
            "type": "string"
          },
          "request": {
            "$ref": "#/components/schemas/TagSqlTargetRequest"
          }
        }
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTagSqlDetail](../models/W.md#schema-WinMvcResponseTagSqlDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTagSqlDetail"
        }
      }
    }
  }
}
```


<a id="op-b05b26670987"></a>
## POST /api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/analysis

- operationId：`analyze`
- 摘要：未声明
- 描述：未声明
- 标签：["tag-sql-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | path | True | 未声明 | `{"name":"taskId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| stepId | path | True | 未声明 | `{"name":"stepId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TagSqlAnalysisRequest](../models/T.md#schema-TagSqlAnalysisRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "operator": {
            "type": "string"
          },
          "request": {
            "$ref": "#/components/schemas/TagSqlAnalysisRequest"
          }
        }
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTagSqlDetail](../models/W.md#schema-WinMvcResponseTagSqlDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTagSqlDetail"
        }
      }
    }
  }
}
```


<a id="op-bc0f0bc16357"></a>
## GET /api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/versions

- operationId：`listVersions`
- 摘要：未声明
- 描述：未声明
- 标签：["tag-sql-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | path | True | 未声明 | `{"name":"taskId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| stepId | path | True | 未声明 | `{"name":"stepId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListTagSqlVersionSummary](../models/W.md#schema-WinMvcResponseListTagSqlVersionSummary)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTagSqlVersionSummary"
        }
      }
    }
  }
}
```


<a id="op-a2bd721bd3cb"></a>
## GET /api/v1/tag-sql/jobs/{jobId}/tasks/{taskId}/steps/{stepId}/versions/{versionId}

- operationId：`getVersion`
- 摘要：未声明
- 描述：未声明
- 标签：["tag-sql-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | path | True | 未声明 | `{"name":"taskId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| stepId | path | True | 未声明 | `{"name":"stepId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| versionId | path | True | 未声明 | `{"name":"versionId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseTagSqlVersionDetail](../models/W.md#schema-WinMvcResponseTagSqlVersionDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTagSqlVersionDetail"
        }
      }
    }
  }
}
```
