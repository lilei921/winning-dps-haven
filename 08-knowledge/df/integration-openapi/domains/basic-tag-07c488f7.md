# BASIC_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-d0c4a161d6f5"></a>
## POST /api/v1/basic/updateTopic

- operationId：`updateTopic`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[EtlTopic](../models/E.md#schema-EtlTopic)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlTopic"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlTopic](../models/W.md#schema-WinMvcResponseEtlTopic)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlTopic"
        }
      }
    }
  }
}
```


<a id="op-0ee1303281f9"></a>
## POST /api/v1/basic/updateEtlParameter

- operationId：`updateEtlParameter`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlParameter](../models/E.md#schema-EtlParameter)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlParameter"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlParameter](../models/W.md#schema-WinMvcResponseEtlParameter)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlParameter"
        }
      }
    }
  }
}
```


<a id="op-5a1e5a418964"></a>
## POST /api/v1/basic/selectSysDictDatas

- operationId：`selectSysDictDatas`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[SysDictData](../models/S.md#schema-SysDictData)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/SysDictData"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListSysDictData](../models/W.md#schema-WinMvcResponseListSysDictData)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListSysDictData"
        }
      }
    }
  }
}
```


<a id="op-78cd7cb802a3"></a>
## POST /api/v1/basic/saveTopic

- operationId：`saveTopic`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlTopic](../models/E.md#schema-EtlTopic)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlTopic"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlTopic](../models/W.md#schema-WinMvcResponseEtlTopic)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlTopic"
        }
      }
    }
  }
}
```


<a id="op-2d28f1dfead0"></a>
## POST /api/v1/basic/saveTemplate

- operationId：`saveTemplate`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MsgTemplate](../models/M.md#schema-MsgTemplate)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MsgTemplate"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseMsgTemplate](../models/W.md#schema-WinMvcResponseMsgTemplate)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseMsgTemplate"
        }
      }
    }
  }
}
```


<a id="op-0f2ccb4adf3d"></a>
## POST /api/v1/basic/saveNlpSource

- operationId：`saveNlpSource`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[NlpSource](../models/N.md#schema-NlpSource)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/NlpSource"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseNlpSource](../models/W.md#schema-WinMvcResponseNlpSource)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseNlpSource"
        }
      }
    }
  }
}
```


<a id="op-db62bfd02ed9"></a>
## POST /api/v1/basic/saveMsgSource

- operationId：`saveMsgSource`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlMsgSource](../models/E.md#schema-EtlMsgSource)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlMsgSource"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlMsgSource](../models/W.md#schema-WinMvcResponseEtlMsgSource)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlMsgSource"
        }
      }
    }
  }
}
```


<a id="op-d892d0334d1c"></a>
## POST /api/v1/basic/saveEtlProduct

- operationId：`saveEtlProduct`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[EtlProduct](../models/E.md#schema-EtlProduct)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlProduct"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlProduct](../models/W.md#schema-WinMvcResponseEtlProduct)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlProduct"
        }
      }
    }
  }
}
```


<a id="op-a04997cd8b8a"></a>
## POST /api/v1/basic/saveEtlParameter

- operationId：`saveEtlParameter`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[ParameterDto](../models/P.md#schema-ParameterDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/ParameterDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseEtlParameter](../models/W.md#schema-WinMvcResponseEtlParameter)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlParameter"
        }
      }
    }
  }
}
```


<a id="op-7240e7adfdd8"></a>
## POST /api/v1/basic/pageNlpSource

- operationId：`pageNlpSource`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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


<a id="op-683cbb719b34"></a>
## POST /api/v1/basic/pageMsgTemplate

- operationId：`pageMsgTemplate`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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


<a id="op-30c2ab490138"></a>
## POST /api/v1/basic/pageMsgSource

- operationId：`pageMsgSource`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MsgSourcePage](../models/M.md#schema-MsgSourcePage)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MsgSourcePage"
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


<a id="op-883449768946"></a>
## POST /api/v1/basic/pageEtlProduct

- operationId：`pageEtlProduct`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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


<a id="op-866b2e3feffa"></a>
## POST /api/v1/basic/pageEtlParameter

- operationId：`pageEtlParameter`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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


<a id="op-2d19c5b5901c"></a>
## POST /api/v1/basic/getTopicTree

- operationId：`getTopicTree`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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
        "type": "object",
        "additionalProperties": {
          "type": "string"
        }
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListEtlTopicTreeVo](../models/W.md#schema-WinMvcResponseListEtlTopicTreeVo)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListEtlTopicTreeVo"
        }
      }
    }
  }
}
```


<a id="op-cd90b0feb2df"></a>
## POST /api/v1/basic/getTenantList

- operationId：`getTenantList`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListTenant](../models/W.md#schema-WinMvcResponseListTenant)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListTenant"
        }
      }
    }
  }
}
```


<a id="op-9703d4596b9a"></a>
## POST /api/v1/basic/getTables

- operationId：`getTables`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MetadataParam](../models/M.md#schema-MetadataParam)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MetadataParam"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListEtlTaskTable](../models/W.md#schema-WinMvcResponseListEtlTaskTable)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListEtlTaskTable"
        }
      }
    }
  }
}
```


<a id="op-1ddc35042daf"></a>
## POST /api/v1/basic/getSysOrgs

- operationId：`getSysOrgs`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListSysOrg](../models/W.md#schema-WinMvcResponseListSysOrg)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListSysOrg"
        }
      }
    }
  }
}
```


<a id="op-e6c7afcde0ac"></a>
## POST /api/v1/basic/getSchemas

- operationId：`getSchemas`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MetadataParam](../models/M.md#schema-MetadataParam)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MetadataParam"
      }
    }
  },
  "required": true
}
```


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


<a id="op-7531d6a7807c"></a>
## POST /api/v1/basic/getParameterScope

- operationId：`getParameterScope`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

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


<a id="op-67b5aee5cc91"></a>
## POST /api/v1/basic/getOffsetTypes

- operationId：`getOffsetTypes`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListMap](../models/W.md#schema-WinMvcResponseListMap)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListMap"
        }
      }
    }
  }
}
```


<a id="op-891ae554761a"></a>
## POST /api/v1/basic/getId

- operationId：`getId`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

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


<a id="op-332925a8ba93"></a>
## POST /api/v1/basic/getEtlProducts

- operationId：`getEtlProducts`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[EtlProduct](../models/E.md#schema-EtlProduct)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlProduct"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseListEtlProduct](../models/W.md#schema-WinMvcResponseListEtlProduct)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListEtlProduct"
        }
      }
    }
  }
}
```


<a id="op-01ad18c4fe85"></a>
## POST /api/v1/basic/getEtlProductById

- operationId：`getEtlProductById`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| id | query | True | 未声明 | `{"name":"id","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseEtlProduct](../models/W.md#schema-WinMvcResponseEtlProduct)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseEtlProduct"
        }
      }
    }
  }
}
```


<a id="op-0e93cbc6f5fe"></a>
## POST /api/v1/basic/getEtlParameters

- operationId：`getEtlParameters_1`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[EtlParameter](../models/E.md#schema-EtlParameter)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlParameter"
      }
    }
  }
}
```


### 响应

引用模型：[WinMvcResponseListEtlParameter](../models/W.md#schema-WinMvcResponseListEtlParameter)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListEtlParameter"
        }
      }
    }
  }
}
```


<a id="op-f6c797c98e10"></a>
## POST /api/v1/basic/getColumns

- operationId：`getColumns`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MetadataParam](../models/M.md#schema-MetadataParam)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MetadataParam"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseListEtlTaskColumn](../models/W.md#schema-WinMvcResponseListEtlTaskColumn)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListEtlTaskColumn"
        }
      }
    }
  }
}
```


<a id="op-0a247c7d9e8f"></a>
## POST /api/v1/basic/functionList

- operationId：`list`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListHashMapStringString](../models/W.md#schema-WinMvcResponseListHashMapStringString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListHashMapStringString"
        }
      }
    }
  }
}
```


<a id="op-d952b1f77da4"></a>
## POST /api/v1/basic/functionListGroup

- operationId：`listGroup`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseArrayListHashMapObjectObject](../models/W.md#schema-WinMvcResponseArrayListHashMapObjectObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseArrayListHashMapObjectObject"
        }
      }
    }
  }
}
```


<a id="op-c3e2c62cdb14"></a>
## POST /api/v1/basic/deleteTemplate

- operationId：`deleteTemplate`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[MsgTemplate](../models/M.md#schema-MsgTemplate)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MsgTemplate"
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


<a id="op-905c235ab0a4"></a>
## POST /api/v1/basic/deleteNlpSource

- operationId：`deleteNlpSource`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[NlpSource](../models/N.md#schema-NlpSource)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/NlpSource"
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


<a id="op-d06b86cb8296"></a>
## POST /api/v1/basic/deleteMsgSource

- operationId：`deleteMsgSource`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[EtlMsgSource](../models/E.md#schema-EtlMsgSource)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EtlMsgSource"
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


<a id="op-4d91bbad1abc"></a>
## POST /api/v1/basic/deleteEtlProductById

- operationId：`deleteEtlProductById`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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


<a id="op-a432c021b6a2"></a>
## POST /api/v1/basic/deleteEtlParameterById

- operationId：`deleteEtlParameterById`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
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


<a id="op-c95b7335821b"></a>
## POST /api/v1/basic/delTopic

- operationId：`delTopic`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| etlTopicId | query | True | 未声明 | `{"name":"etlTopicId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseInteger](../models/W.md#schema-WinMvcResponseInteger)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseInteger"
        }
      }
    }
  }
}
```


<a id="op-47fd61671292"></a>
## POST /api/v1/basic/analysisKafkaNode

- operationId：`analysisKafkaNode`
- 摘要：未声明
- 描述：未声明
- 标签：["BASIC_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| templateCode | query | True | 未声明 | `{"name":"templateCode","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListJSONObject](../models/W.md#schema-WinMvcResponseListJSONObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListJSONObject"
        }
      }
    }
  }
}
```
