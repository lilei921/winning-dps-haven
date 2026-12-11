# inspection-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-f176a84d630d"></a>
## GET /api/v1/inspection/saveInspection

- operationId：`saveInspection_1`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| inspectionDto | query | True | 未声明 | `{"name":"inspectionDto","in":"query","required":true,"schema":{"$ref":"#/components/schemas/EtlInspectionDto"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-a884a20eb55d"></a>
## PUT /api/v1/inspection/saveInspection

- operationId：`saveInspection`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-099a6d627d12"></a>
## POST /api/v1/inspection/saveInspection

- operationId：`saveInspection_5`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-3256465e0385"></a>
## DELETE /api/v1/inspection/saveInspection

- operationId：`saveInspection_4`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-098f1379d075"></a>
## OPTIONS /api/v1/inspection/saveInspection

- operationId：`saveInspection_6`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-963d693c0cb7"></a>
## HEAD /api/v1/inspection/saveInspection

- operationId：`saveInspection_3`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-367d9f7c6dcf"></a>
## PATCH /api/v1/inspection/saveInspection

- operationId：`saveInspection_2`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-cf424478ac29"></a>
## GET /api/v1/inspection/removeInspection

- operationId：`removeInspection_1`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| scheduleJobDto | query | True | 未声明 | `{"name":"scheduleJobDto","in":"query","required":true,"schema":{"$ref":"#/components/schemas/ScheduleJobDto"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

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


<a id="op-526a58af44b8"></a>
## PUT /api/v1/inspection/removeInspection

- operationId：`removeInspection`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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


<a id="op-4439517fbc45"></a>
## POST /api/v1/inspection/removeInspection

- operationId：`removeInspection_5`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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


<a id="op-e3a52300a005"></a>
## DELETE /api/v1/inspection/removeInspection

- operationId：`removeInspection_4`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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


<a id="op-ca9563728cab"></a>
## OPTIONS /api/v1/inspection/removeInspection

- operationId：`removeInspection_6`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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


<a id="op-0a665d633136"></a>
## HEAD /api/v1/inspection/removeInspection

- operationId：`removeInspection_3`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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


<a id="op-95b5d8a7e4d1"></a>
## PATCH /api/v1/inspection/removeInspection

- operationId：`removeInspection_2`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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


<a id="op-a139829c86d6"></a>
## GET /api/v1/inspection/joinInspection

- operationId：`joinInspection_1`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| inspectionDto | query | True | 未声明 | `{"name":"inspectionDto","in":"query","required":true,"schema":{"$ref":"#/components/schemas/EtlInspectionDto"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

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


<a id="op-464a870aecf9"></a>
## PUT /api/v1/inspection/joinInspection

- operationId：`joinInspection`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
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


<a id="op-491b5162c979"></a>
## POST /api/v1/inspection/joinInspection

- operationId：`joinInspection_5`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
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


<a id="op-87dfeb8184cd"></a>
## DELETE /api/v1/inspection/joinInspection

- operationId：`joinInspection_4`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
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


<a id="op-8d68a82b12d4"></a>
## OPTIONS /api/v1/inspection/joinInspection

- operationId：`joinInspection_6`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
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


<a id="op-0179405c33a1"></a>
## HEAD /api/v1/inspection/joinInspection

- operationId：`joinInspection_3`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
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


<a id="op-c020e8a3b5f9"></a>
## PATCH /api/v1/inspection/joinInspection

- operationId：`joinInspection_2`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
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


<a id="op-fec09c387527"></a>
## GET /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree_1`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| scheduleJobDto | query | True | 未声明 | `{"name":"scheduleJobDto","in":"query","required":true,"schema":{"$ref":"#/components/schemas/ScheduleJobDto"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-671b688df376"></a>
## PUT /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-99f2229f133a"></a>
## POST /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree_5`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-4c208bc8d3de"></a>
## DELETE /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree_4`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-da131159057d"></a>
## OPTIONS /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree_6`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-027ac6d1be0a"></a>
## HEAD /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree_3`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-761df2dd6b36"></a>
## PATCH /api/v1/inspection/getScheduleJobTree

- operationId：`getScheduleJobTree_2`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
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

引用模型：[WinMvcResponseScheduleJobDto](../models/W.md#schema-WinMvcResponseScheduleJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseScheduleJobDto"
        }
      }
    }
  }
}
```


<a id="op-53e18f02aac6"></a>
## GET /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo_1`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| inspection | query | True | 未声明 | `{"name":"inspection","in":"query","required":true,"schema":{"$ref":"#/components/schemas/EtlInspectionDto"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-abe29263eb55"></a>
## PUT /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-29f112b90fb9"></a>
## POST /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo_5`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-2075a8de08d7"></a>
## DELETE /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo_4`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-1711b8da4728"></a>
## OPTIONS /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo_6`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-28d4f60c633b"></a>
## HEAD /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo_3`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```


<a id="op-acf429bad191"></a>
## PATCH /api/v1/inspection/getInspectionInfo

- operationId：`getInspectionInfo_2`
- 摘要：未声明
- 描述：未声明
- 标签：["inspection-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlInspectionDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlInspectionDto](../models/W.md#schema-WinMvcResponseEtlInspectionDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlInspectionDto"
        }
      }
    }
  }
}
```
