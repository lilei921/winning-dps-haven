# SCHEDULEMONITOR_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-8e523fee2d99"></a>
## POST /api/v1/monitor/queryScheduleMonitorList

- operationId：`queryScheduleMonitorList`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlTopicDto](../models/E.md#schema-EtlTopicDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlTopicDto"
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


<a id="op-beeb68b55fd3"></a>
## POST /api/v1/monitor/pageTaskInstance

- operationId：`streamJobPage`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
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


<a id="op-63027a01b4b3"></a>
## POST /api/v1/monitor/getScheduleTaskStatusCountMap

- operationId：`getScheduleTaskStatusCountMap`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[ScheduleTaskDto](../models/S.md#schema-ScheduleTaskDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ScheduleTaskDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseMapStringLong](../models/W.md#schema-WinMvcResponseMapStringLong)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseMapStringLong"
        }
      }
    }
  }
}
```


<a id="op-fb6df10c50b7"></a>
## POST /api/v1/monitor/getScheduleTaskStateMap

- operationId：`getScheduleTaskStateMap`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-5e9355ac14e7"></a>
## POST /api/v1/monitor/getScheduleTaskCount

- operationId：`getScheduleTaskCount`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[ScheduleTaskDto](../models/S.md#schema-ScheduleTaskDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ScheduleTaskDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseLong](../models/W.md#schema-WinMvcResponseLong)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseLong"
        }
      }
    }
  }
}
```


<a id="op-62771a52b8a6"></a>
## POST /api/v1/monitor/getScheduleJobCount

- operationId：`getScheduleJobCount`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ScheduleJobDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseLong](../models/W.md#schema-WinMvcResponseLong)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseLong"
        }
      }
    }
  }
}
```


<a id="op-d37fb94d1a0f"></a>
## POST /api/v1/monitor/getLastestTaskInstance

- operationId：`getLastestTaskInstance`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| topicId | query | True | 未声明 | `{"name":"topicId","in":"query","required":true,"schema":{"type":"string"}}` |
| executionMode | query | True | 未声明 | `{"name":"executionMode","in":"query","required":true,"schema":{"type":"string"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-a3283ea29f5e"></a>
## POST /api/v1/monitor/doTaskStop

- operationId：`doTaskStop`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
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


<a id="op-dd400101f163"></a>
## POST /api/v1/monitor/doTaskExecute

- operationId：`doTaskExecute`
- 摘要：未声明
- 描述：未声明
- 标签：["SCHEDULEMONITOR_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| processInstanceId | query | True | 未声明 | `{"name":"processInstanceId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| startNodeList | query | True | 未声明 | `{"name":"startNodeList","in":"query","required":true,"schema":{"type":"string"}}` |
| taskDependType | query | True | 未声明 | `{"name":"taskDependType","in":"query","required":true,"schema":{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}}` |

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
