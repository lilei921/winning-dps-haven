# LOGCENTER_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-d637cbe045f6"></a>
## POST /api/v1/log/streamJobPage

- operationId：`streamJobPage_1`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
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


<a id="op-43bf91f045d7"></a>
## POST /api/v1/log/stopStreamTask

- operationId：`stopStreamTask`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| taskInstanceId | query | True | 未声明 | `{"name":"taskInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-856ac22a6f1f"></a>
## POST /api/v1/log/readLog

- operationId：`readLog`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| taskInstanceId | query | True | 未声明 | `{"name":"taskInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| skipLineNum | query | True | 未声明 | `{"name":"skipLineNum","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |
| limit | query | True | 未声明 | `{"name":"limit","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseResponseTaskLog](../models/W.md#schema-WinMvcResponseResponseTaskLog)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseResponseTaskLog"
        }
      }
    }
  }
}
```


<a id="op-d7088d428289"></a>
## POST /api/v1/log/getTaskLogs

- operationId：`getTaskLogs_1`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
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

引用模型：[WinMvcResponseListTaskInstance](../models/W.md#schema-WinMvcResponseListTaskInstance)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskInstance"
        }
      }
    }
  }
}
```


<a id="op-915e39461691"></a>
## POST /api/v1/log/getTaskInstances

- operationId：`getTaskInstances`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[ProcessInstance](../models/P.md#schema-ProcessInstance)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ProcessInstance"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListTaskInstance](../models/W.md#schema-WinMvcResponseListTaskInstance)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskInstance"
        }
      }
    }
  }
}
```


<a id="op-1d7f0a7e8e41"></a>
## POST /api/v1/log/getSubProcessTaskInstances

- operationId：`getSubProcessTaskInstances`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskInstance](../models/T.md#schema-TaskInstance)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskInstance"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListTaskInstance](../models/W.md#schema-WinMvcResponseListTaskInstance)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskInstance"
        }
      }
    }
  }
}
```


<a id="op-c78dbe40fabb"></a>
## POST /api/v1/log/getStreamLogs

- operationId：`getStreamLogs`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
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

引用模型：[WinMvcResponseListTaskInstance](../models/W.md#schema-WinMvcResponseListTaskInstance)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskInstance"
        }
      }
    }
  }
}
```


<a id="op-6f78c2899123"></a>
## POST /api/v1/log/getJobLogs

- operationId：`getJobLogs`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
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

引用模型：[WinMvcResponseListProcessInstance](../models/W.md#schema-WinMvcResponseListProcessInstance)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListProcessInstance"
        }
      }
    }
  }
}
```


<a id="op-0cf3e3fbed5f"></a>
## POST /api/v1/log/getJobLogDetail

- operationId：`getJobLogDetail`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[ProcessInstance](../models/P.md#schema-ProcessInstance)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ProcessInstance"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListTaskInstanceVo](../models/W.md#schema-WinMvcResponseListTaskInstanceVo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskInstanceVo"
        }
      }
    }
  }
}
```


<a id="op-b7bccff855f5"></a>
## POST /api/v1/log/forceTaskSuccess

- operationId：`forceTaskSuccess`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| taskInstanceId | query | True | 未声明 | `{"name":"taskInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-33c73f2af6cd"></a>
## POST /api/v1/log/execute

- operationId：`execute`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| processInstanceId | query | True | 未声明 | `{"name":"processInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| executeType | query | True | 未声明 | `{"name":"executeType","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |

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


<a id="op-ec7422d5b868"></a>
## POST /api/v1/log/downloadLog

- operationId：`downloadLog`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| taskInstanceId | query | True | 未声明 | `{"name":"taskInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

```json
{
  "200": {
    "description": "OK"
  }
}
```


<a id="op-efbd51feb72c"></a>
## POST /api/v1/log/deleteTaskInstances

- operationId：`deleteTaskInstances`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskInstance](../models/T.md#schema-TaskInstance)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "array",
        "items": {
          "$ref": "#/components/schemas/TaskInstance"
        }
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


<a id="op-c7a0b4ca1c80"></a>
## POST /api/v1/log/deleteProcessInstances

- operationId：`deleteProcessInstances`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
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
        "type": "array",
        "items": {
          "type": "integer",
          "format": "int64"
        }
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


<a id="op-e8babe5a98e1"></a>
## POST /api/v1/log/deleteProcessInstance

- operationId：`deleteProcessInstance`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| processInstanceId | query | True | 未声明 | `{"name":"processInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-cf90bfc1d18f"></a>
## POST /api/v1/log/cleanLogs

- operationId：`cleanLogs`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[CleanLog](../models/C.md#schema-CleanLog)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/CleanLog"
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


<a id="op-5f9855b6cd4b"></a>
## POST /api/v1/log/batchJobPage

- operationId：`batchJobPage`
- 摘要：未声明
- 描述：未声明
- 标签：["LOGCENTER_TAG"]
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
