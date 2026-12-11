# job

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-aed3e4172faa"></a>
## POST /api/v1/job/updateRemark

- operationId：`updateRemark_1`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[RemarkDto](../models/R.md#schema-RemarkDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/RemarkDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseObject](../models/W.md#schema-WinMvcResponseObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseObject"
        }
      }
    }
  }
}
```


<a id="op-7beb628fa1f0"></a>
## POST /api/v1/job/updateJobs

- operationId：`updateJobs`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "array",
        "items": {
          "$ref": "#/components/schemas/JobDetail"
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


<a id="op-97934d8511e4"></a>
## POST /api/v1/job/testJob

- operationId：`testJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseObject](../models/W.md#schema-WinMvcResponseObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseObject"
        }
      }
    }
  }
}
```


<a id="op-4e55f9b5b152"></a>
## POST /api/v1/job/singleCreateSchedule

- operationId：`singleCreateSchedule`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseString](../models/W.md#schema-WinMvcResponseString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseString"
        }
      }
    }
  }
}
```


<a id="op-7266342ceec8"></a>
## POST /api/v1/job/saveJob

- operationId：`saveJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseJobDetail](../models/W.md#schema-WinMvcResponseJobDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseJobDetail"
        }
      }
    }
  }
}
```


<a id="op-a5993ae569be"></a>
## POST /api/v1/job/pageEtlJob

- operationId：`pageEtlJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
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

引用模型：[WinMvcResponseJobDetail](../models/W.md#schema-WinMvcResponseJobDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseJobDetail"
        }
      }
    }
  }
}
```


<a id="op-e65ff7ecd7df"></a>
## POST /api/v1/job/getJobDetails

- operationId：`getJobDetails`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlJob](../models/E.md#schema-EtlJob)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlJob"
      }
    }
  }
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


<a id="op-1716facf42c1"></a>
## POST /api/v1/job/getJobDetail

- operationId：`getJobDetail`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseJobDetail](../models/W.md#schema-WinMvcResponseJobDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseJobDetail"
        }
      }
    }
  }
}
```


<a id="op-55853ca14af5"></a>
## POST /api/v1/job/exportJobs

- operationId：`exportJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| multiFile | query | False | 未声明 | `{"name":"multiFile","in":"query","required":false,"schema":{"type":"boolean","default":false}}` |

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "array",
        "items": {
          "$ref": "#/components/schemas/JobDetail"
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
    "description": "OK"
  }
}
```


<a id="op-d115710e31dc"></a>
## POST /api/v1/job/deleteJob

- operationId：`deleteJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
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


<a id="op-98714dcc815d"></a>
## POST /api/v1/job/createSchedule

- operationId：`createSchedule`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseString](../models/W.md#schema-WinMvcResponseString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseString"
        }
      }
    }
  }
}
```


<a id="op-d587e8e8227d"></a>
## POST /api/v1/job/copyJob

- operationId：`copyJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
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


<a id="op-85ce67dd7c5f"></a>
## POST /api/v1/job/checkBigDataJob

- operationId：`checkBigDataJob`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListTaskDetail](../models/W.md#schema-WinMvcResponseListTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-445dca1502ed"></a>
## POST /api/v1/job/checkBatchAndStream

- operationId：`checkBatchAndStream`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[JobDetail](../models/J.md#schema-JobDetail)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDetail"
      }
    }
  },
  "required": true
}
```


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


<a id="op-3c6cc82798b6"></a>
## POST /api/v1/job/batchCreateSchedule

- operationId：`batchCreateSchedule`
- 摘要：未声明
- 描述：未声明
- 标签：["job"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[JobDto](../models/J.md#schema-JobDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/JobDto"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseString](../models/W.md#schema-WinMvcResponseString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseString"
        }
      }
    }
  }
}
```
