# Task

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-7a436c9faa20"></a>
## POST /api/v1/task/testTask

- operationId：`testTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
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


<a id="op-032afa907ad6"></a>
## POST /api/v1/task/testSqlTask

- operationId：`testSqlTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskSqlDto"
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


<a id="op-49f049373923"></a>
## POST /api/v1/task/testShellTask

- operationId：`testShellTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskShellDto](../models/T.md#schema-TaskShellDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskShellDto"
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


<a id="op-49fb8bff8351"></a>
## POST /api/v1/task/testDfTask

- operationId：`testDfTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDfDto](../models/T.md#schema-TaskDfDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDfDto"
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


<a id="op-8e6ff4e8998a"></a>
## POST /api/v1/task/testDataXTask

- operationId：`testDataXTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDataxDto"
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


<a id="op-8ddf310dde56"></a>
## POST /api/v1/task/stopTask

- operationId：`stopTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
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


<a id="op-fb8a2f0779b6"></a>
## POST /api/v1/task/sqlInputConvert

- operationId：`sqlInputConvert`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskDfDto](../models/T.md#schema-TaskDfDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDfDto"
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


<a id="op-9d63a9c9aff2"></a>
## POST /api/v1/task/saveTaskSql

- operationId：`saveTaskSql`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskSqlDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDetail](../models/W.md#schema-WinMvcResponseTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-4cf00418d40d"></a>
## POST /api/v1/task/saveTaskShell

- operationId：`saveTaskShell`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskShellDto](../models/T.md#schema-TaskShellDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskShellDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDetail](../models/W.md#schema-WinMvcResponseTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-a5f90e22ae84"></a>
## POST /api/v1/task/saveTaskProcedure

- operationId：`saveTaskProcedure`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskProcedureDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDetail](../models/W.md#schema-WinMvcResponseTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-9bcf1a47b072"></a>
## POST /api/v1/task/saveTaskDf

- operationId：`saveTaskDf`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskDfDto](../models/T.md#schema-TaskDfDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDfDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDetail](../models/W.md#schema-WinMvcResponseTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-550263eb4386"></a>
## POST /api/v1/task/saveTaskDatax

- operationId：`saveTaskDatax`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDataxDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDetail](../models/W.md#schema-WinMvcResponseTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-f0cb6cc63512"></a>
## POST /api/v1/task/reloadTaskTable

- operationId：`loadTaskTable`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskStepDto](../models/T.md#schema-TaskStepDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskStepDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskTableDto](../models/W.md#schema-WinMvcResponseTaskTableDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskTableDto"
        }
      }
    }
  }
}
```


<a id="op-5593aeacee28"></a>
## POST /api/v1/task/reloadTaskStep

- operationId：`reloadTaskStep`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskStepDto](../models/T.md#schema-TaskStepDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskStepDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskStepDto](../models/W.md#schema-WinMvcResponseTaskStepDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskStepDto"
        }
      }
    }
  }
}
```


<a id="op-6abfd46561be"></a>
## POST /api/v1/task/queryValueMappingMeta

- operationId：`queryValueMappingMeta`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dbId | query | True | 未声明 | `{"name":"dbId","in":"query","required":true,"schema":{"type":"string"}}` |
| currentOrgId | query | True | 未声明 | `{"name":"currentOrgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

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


<a id="op-d38adb01b01a"></a>
## POST /api/v1/task/queryPlat

- operationId：`queryPlat`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dbId | query | True | 未声明 | `{"name":"dbId","in":"query","required":true,"schema":{"type":"string"}}` |
| orgId | query | False | 未声明 | `{"name":"orgId","in":"query","required":false,"schema":{"type":"string","default":"1853781195335671810"}}` |
| currentOrgId | query | True | 未声明 | `{"name":"currentOrgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListPlatformVo](../models/W.md#schema-WinMvcResponseListPlatformVo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListPlatformVo"
        }
      }
    }
  }
}
```


<a id="op-7acff51c7ab4"></a>
## POST /api/v1/task/queryPlatDomain

- operationId：`queryPlatDomain`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dbId | query | True | 未声明 | `{"name":"dbId","in":"query","required":true,"schema":{"type":"string"}}` |
| sysId | query | True | 未声明 | `{"name":"sysId","in":"query","required":true,"schema":{"type":"string"}}` |
| currentOrgId | query | True | 未声明 | `{"name":"currentOrgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListDomainVo](../models/W.md#schema-WinMvcResponseListDomainVo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListDomainVo"
        }
      }
    }
  }
}
```


<a id="op-d54cbfde0254"></a>
## POST /api/v1/task/queryOrg

- operationId：`queryOrg`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dbId | query | False | 未声明 | `{"name":"dbId","in":"query","required":false,"schema":{"type":"string"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListOrganizationVo](../models/W.md#schema-WinMvcResponseListOrganizationVo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListOrganizationVo"
        }
      }
    }
  }
}
```


<a id="op-144af413be8e"></a>
## POST /api/v1/task/queryDomainList

- operationId：`queryDomainList`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dbId | query | True | 未声明 | `{"name":"dbId","in":"query","required":true,"schema":{"type":"string"}}` |
| platSysId | query | False | 未声明 | `{"name":"platSysId","in":"query","required":false,"schema":{"type":"string"}}` |
| thirdSysId | query | True | 未声明 | `{"name":"thirdSysId","in":"query","required":true,"schema":{"type":"string"}}` |
| codeSystemId | query | True | 未声明 | `{"name":"codeSystemId","in":"query","required":true,"schema":{"type":"string"}}` |
| currentOrgId | query | True | 未声明 | `{"name":"currentOrgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListDomainResultVo](../models/W.md#schema-WinMvcResponseListDomainResultVo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListDomainResultVo"
        }
      }
    }
  }
}
```


<a id="op-c6379017ec62"></a>
## POST /api/v1/task/queryBaseDataSystemNames

- operationId：`queryBaseDataSystemNames`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-c1dcd06b321a"></a>
## POST /api/v1/task/queryBaseDataFirmNames

- operationId：`queryBaseDataFirmNames`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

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


<a id="op-7d1e2845aad6"></a>
## POST /api/v1/task/preview

- operationId：`preview`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[PreviewDto](../models/P.md#schema-PreviewDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/PreviewDto"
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


<a id="op-05959609bec5"></a>
## POST /api/v1/task/previewTaskSql

- operationId：`previewTaskSql`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskStepDto](../models/T.md#schema-TaskStepDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskStepDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListMapStringObject](../models/W.md#schema-WinMvcResponseListMapStringObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListMapStringObject"
        }
      }
    }
  }
}
```


<a id="op-794ab380c3b4"></a>
## POST /api/v1/task/previewExecute

- operationId：`previewExecute`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[TaskDfDto](../models/T.md#schema-TaskDfDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDfDto"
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


<a id="op-393a74eeeae4"></a>
## POST /api/v1/task/nlpSqlDebug

- operationId：`nlpSqlDebug`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskStepDto](../models/T.md#schema-TaskStepDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskStepDto"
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


<a id="op-c08780c726fd"></a>
## POST /api/v1/task/nlpRuleTest

- operationId：`nlpTest`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[NlpTestParam](../models/N.md#schema-NlpTestParam)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/NlpTestParam"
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


<a id="op-bae3574791cf"></a>
## POST /api/v1/task/getTaskLogs

- operationId：`getTaskLogs`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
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


<a id="op-1df94f5e5a66"></a>
## POST /api/v1/task/getTaskDetails

- operationId：`getTaskDetails`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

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


<a id="op-be5cbb5e5ff7"></a>
## POST /api/v1/task/getTaskDetail

- operationId：`getTaskDetail`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDetail](../models/W.md#schema-WinMvcResponseTaskDetail)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDetail"
        }
      }
    }
  }
}
```


<a id="op-d21f67014cf0"></a>
## POST /api/v1/task/generateSql

- operationId：`generateSql`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
      }
    }
  },
  "required": true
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


<a id="op-f881a88791e3"></a>
## POST /api/v1/task/generateMapping

- operationId：`generateMapping`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDfDto](../models/T.md#schema-TaskDfDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/TaskDfDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseTaskDfDto](../models/W.md#schema-WinMvcResponseTaskDfDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseTaskDfDto"
        }
      }
    }
  }
}
```


<a id="op-470ed961fab0"></a>
## POST /api/v1/task/deleteTask

- operationId：`deleteTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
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


<a id="op-464bf9b4dd13"></a>
## POST /api/v1/task/createStepTemplate

- operationId：`createStepTemplate`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListTaskStepDto](../models/W.md#schema-WinMvcResponseListTaskStepDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTaskStepDto"
        }
      }
    }
  }
}
```


<a id="op-a94a21159481"></a>
## POST /api/v1/task/copyTask

- operationId：`copyTask`
- 摘要：未声明
- 描述：未声明
- 标签：["Task"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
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
