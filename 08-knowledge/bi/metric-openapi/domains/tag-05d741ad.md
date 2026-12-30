# 指标管理

> 根据 Swagger 2.0 快照整理，未逐项实测；详见 [使用约定](../conventions.md)。

<a id="op-3f36e4a26546"></a>
## GET /api/v1/appIndicator/assembleIndicatorCaliberByPublicCaliber

- operationId：`assembleIndicatorCaliberByPublicCaliberUsingGET`
- 摘要：指标公共口径条件组装公共口径说明
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| caliberCode | query | True | caliberCode | `{"name":"caliberCode","in":"query","description":"caliberCode","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "指标公共口径条件组装公共口径说明",
  "operationId": "assembleIndicatorCaliberByPublicCaliberUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "caliberCode",
      "in": "query",
      "description": "caliberCode",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-d83fa3785d5f"></a>
## POST /api/v1/appIndicator/copyIndicatorInfo

- operationId：`copyIndicatorInfoUsingPOST`
- 摘要：复制指标（指定类型和分类）
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"CopyIndicatorReq","$ref":"#/definitions/CopyIndicatorReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[CopyIndicatorReq](../models/C.md#schema-18794b2a1009)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "复制指标（指定类型和分类）",
  "operationId": "copyIndicatorInfoUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "CopyIndicatorReq",
        "$ref": "#/definitions/CopyIndicatorReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-795fc43abcdb"></a>
## POST /api/v1/appIndicator/customSql/syncFields

- operationId：`syncLocalCustomSqlFieldsUsingPOST`
- 摘要：解析ODR60自定义SQL输出字段
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| params | body | True | params | `{"in":"body","name":"params","description":"params","required":true,"schema":{"type":"object"}}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "解析ODR60自定义SQL输出字段",
  "operationId": "syncLocalCustomSqlFieldsUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "params",
      "description": "params",
      "required": true,
      "schema": {
        "type": "object"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-bb785018e023"></a>
## POST /api/v1/appIndicator/defaultCalc

- operationId：`defaultCalcUsingPOST`
- 摘要：指标校验-根据指标id进行默认计算
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| previewSqlReq | body | True | previewSqlReq | `{"in":"body","name":"previewSqlReq","description":"previewSqlReq","required":true,"schema":{"originalRef":"IndicatorPreviewSqlReq","$ref":"#/definitions/IndicatorPreviewSqlReq"}}` |

### 参数引用模型

引用模型：[IndicatorPreviewSqlReq](../models/I.md#schema-37ecd981a4f2)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "指标校验-根据指标id进行默认计算",
  "operationId": "defaultCalcUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "previewSqlReq",
      "description": "previewSqlReq",
      "required": true,
      "schema": {
        "originalRef": "IndicatorPreviewSqlReq",
        "$ref": "#/definitions/IndicatorPreviewSqlReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-e7b0f43fae4c"></a>
## GET /api/v1/appIndicator/deleteCaliberDetail

- operationId：`deleteCaliberDetailUsingGET`
- 摘要：删除子口径
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| detailId | query | True | detailId | `{"name":"detailId","in":"query","description":"detailId","required":true,"type":"integer","format":"int64","allowEmptyValue":false}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "删除子口径",
  "operationId": "deleteCaliberDetailUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "detailId",
      "in": "query",
      "description": "detailId",
      "required": true,
      "type": "integer",
      "format": "int64",
      "allowEmptyValue": false
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-729d58af1fc3"></a>
## GET /api/v1/appIndicator/deleteIndicator

- operationId：`deleteIndicatorUsingGET`
- 摘要：删除指标
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string","allowEmptyValue":false}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "删除指标",
  "operationId": "deleteIndicatorUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string",
      "allowEmptyValue": false
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-23bf0e6fac69"></a>
## GET /api/v1/appIndicator/deleteIndicatorCaliberDefine

- operationId：`deleteIndicatorCaliberDefineUsingGET`
- 摘要：删除口径
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| caliberCode | query | True | caliberCode | `{"name":"caliberCode","in":"query","description":"caliberCode","required":true,"type":"string","allowEmptyValue":false}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "删除口径",
  "operationId": "deleteIndicatorCaliberDefineUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "caliberCode",
      "in": "query",
      "description": "caliberCode",
      "required": true,
      "type": "string",
      "allowEmptyValue": false
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-76b7d8ef544c"></a>
## GET /api/v1/appIndicator/generateIndicatorCaliberDesc

- operationId：`generateIndicatorCaliberDescUsingGET`
- 摘要：generateIndicatorCaliberDesc
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "generateIndicatorCaliberDesc",
  "operationId": "generateIndicatorCaliberDescUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-63e108d020c4"></a>
## GET /api/v1/appIndicator/getAreaFilterCondition

- operationId：`getAreaFilterConditionUsingGET`
- 摘要：获取维度过滤条件(下拉框选择,区域)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| factTableName | query | True | factTableName | `{"name":"factTableName","in":"query","description":"factTableName","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取维度过滤条件(下拉框选择,区域)",
  "operationId": "getAreaFilterConditionUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "factTableName",
      "in": "query",
      "description": "factTableName",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-f09cefd16d37"></a>
## GET /api/v1/appIndicator/getCaliberDefineDetail

- operationId：`getCaliberDefineDetailUsingGET`
- 摘要：查询口径详情
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| caliberCode | query | True | caliberCode | `{"name":"caliberCode","in":"query","description":"caliberCode","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "查询口径详情",
  "operationId": "getCaliberDefineDetailUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "caliberCode",
      "in": "query",
      "description": "caliberCode",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-ceab4822499f"></a>
## GET /api/v1/appIndicator/getCaliberDetails

- operationId：`getCaliberDetailsUsingGET`
- 摘要：查询口径及明细详情
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "查询口径及明细详情",
  "operationId": "getCaliberDetailsUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-2b7203281cb0"></a>
## POST /api/v1/appIndicator/getCaliberPublishStatus

- operationId：`getCaliberPublishStatusUsingPOST`
- 摘要：批量查询口径发布状态
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| caliberCodes | body | True | caliberCodes | `{"in":"body","name":"caliberCodes","description":"caliberCodes","required":true,"schema":{"type":"array","items":{"type":"string"}}}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "批量查询口径发布状态",
  "operationId": "getCaliberPublishStatusUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "caliberCodes",
      "description": "caliberCodes",
      "required": true,
      "schema": {
        "type": "array",
        "items": {
          "type": "string"
        }
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-ab90d489148f"></a>
## GET /api/v1/appIndicator/getDependCaliberDefineList

- operationId：`getDependCaliberDefineListUsingGET`
- 摘要：根据口径代码查找所有依赖的口径
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| caliberCode | query | True | caliberCode | `{"name":"caliberCode","in":"query","description":"caliberCode","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "根据口径代码查找所有依赖的口径",
  "operationId": "getDependCaliberDefineListUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "caliberCode",
      "in": "query",
      "description": "caliberCode",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-bd81aa146db0"></a>
## GET /api/v1/appIndicator/getDependIndicatorList

- operationId：`getDependIndicatorListUsingGET`
- 摘要：根据指标ID查找所有依赖的指标
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "根据指标ID查找所有依赖的指标",
  "operationId": "getDependIndicatorListUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-59909c70d4e4"></a>
## POST /api/v1/appIndicator/getDimDrillDownSeqList

- operationId：`getDimDrillDownSeqListUsingPOST`
- 摘要：获取维度下钻顺序
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"type":"array","items":{"type":"string"}}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取维度下钻顺序",
  "operationId": "getDimDrillDownSeqListUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "type": "array",
        "items": {
          "type": "string"
        }
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-61bfe09656de"></a>
## GET /api/v1/appIndicator/getFactTableDl

- operationId：`getFactTableDlUsingGET`
- 摘要：获取事实表度量(下拉框)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| factTableName | query | True | factTableName | `{"name":"factTableName","in":"query","description":"factTableName","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取事实表度量(下拉框)",
  "operationId": "getFactTableDlUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "factTableName",
      "in": "query",
      "description": "factTableName",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-f3c54b6a2e3f"></a>
## GET /api/v1/appIndicator/getFilterCondition

- operationId：`getFilterConditionUsingGET`
- 摘要：获取维度过滤条件(下拉框选择)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| domainId | query | True | domainId | `{"name":"domainId","in":"query","description":"domainId","required":true,"type":"integer","format":"int64"}` |
| factTableName | query | True | factTableName | `{"name":"factTableName","in":"query","description":"factTableName","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取维度过滤条件(下拉框选择)",
  "operationId": "getFilterConditionUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "domainId",
      "in": "query",
      "description": "domainId",
      "required": true,
      "type": "integer",
      "format": "int64"
    },
    {
      "name": "factTableName",
      "in": "query",
      "description": "factTableName",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-231ea72f0937"></a>
## GET /api/v1/appIndicator/getIndicatorBasicDetail

- operationId：`getIndicatorBasicDetailUsingGET`
- 摘要：根据口径编码查询指标基础详情
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| caliberCode | query | True | caliberCode | `{"name":"caliberCode","in":"query","description":"caliberCode","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "根据口径编码查询指标基础详情",
  "operationId": "getIndicatorBasicDetailUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "caliberCode",
      "in": "query",
      "description": "caliberCode",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-76203205d7b4"></a>
## GET /api/v1/appIndicator/getIndicatorDefine/{indicatorId}

- operationId：`getIndicatorDefineUsingGET`
- 摘要：查询指标对应的口径
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | path | True | indicatorId | `{"name":"indicatorId","in":"path","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "查询指标对应的口径",
  "operationId": "getIndicatorDefineUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "path",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-dd44a6f5b112"></a>
## GET /api/v1/appIndicator/getIndicatorDependReference/{indicatorId}

- operationId：`getIndicatorDependReferenceUsingGET`
- 摘要：获取指标依赖引用
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | path | True | indicatorId | `{"name":"indicatorId","in":"path","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "type": "object",
      "additionalProperties": {
        "type": "object",
        "additionalProperties": {
          "type": "string"
        }
      }
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取指标依赖引用",
  "operationId": "getIndicatorDependReferenceUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "path",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "type": "object",
        "additionalProperties": {
          "type": "object",
          "additionalProperties": {
            "type": "string"
          }
        }
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-e1d485c78bf9"></a>
## GET /api/v1/appIndicator/getIndicatorDependReference2/{indicatorId}

- operationId：`getIndicatorDependReference2UsingGET`
- 摘要：获取指标依赖引用2
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | path | True | indicatorId | `{"name":"indicatorId","in":"path","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取指标依赖引用2",
  "operationId": "getIndicatorDependReference2UsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "path",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-545e2ee9ba98"></a>
## GET /api/v1/appIndicator/getIndicatorDetail

- operationId：`getIndicatorDetailUsingGET`
- 摘要：查询指标详情
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "查询指标详情",
  "operationId": "getIndicatorDetailUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-68f2d89d8b67"></a>
## GET /api/v1/appIndicator/getIndicatorDimMapping

- operationId：`getIndicatorDimMappingUsingGET`
- 摘要：获取指标维度
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取指标维度",
  "operationId": "getIndicatorDimMappingUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-d2bc979acd72"></a>
## POST /api/v1/appIndicator/indicatorsMerge

- operationId：`indicatorsMergeUsingPOST`
- 摘要：多口径指标合并
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dto | body | True | dto | `{"in":"body","name":"dto","description":"dto","required":true,"schema":{"originalRef":"MergeIndicatorsDto","$ref":"#/definitions/MergeIndicatorsDto"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[MergeIndicatorsDto](../models/M.md#schema-76858e0dad9a)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "多口径指标合并",
  "operationId": "indicatorsMergeUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "dto",
      "description": "dto",
      "required": true,
      "schema": {
        "originalRef": "MergeIndicatorsDto",
        "$ref": "#/definitions/MergeIndicatorsDto"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-ff4b6110be31"></a>
## GET /api/v1/appIndicator/initSupplementData

- operationId：`initSupplementDataUsingGET`
- 摘要：口径初始化增加补录数据
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "口径初始化增加补录数据",
  "operationId": "initSupplementDataUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-bdbcde8f863e"></a>
## POST /api/v1/appIndicator/previewSql

- operationId：`previewSqlUsingPOST_1`
- 摘要：sql预览
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"SqlPreviewReq","$ref":"#/definitions/SqlPreviewReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[SqlPreviewReq](../models/S.md#schema-21309e7d3455)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "sql预览",
  "operationId": "previewSqlUsingPOST_1",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "SqlPreviewReq",
        "$ref": "#/definitions/SqlPreviewReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-a695dfe52562"></a>
## POST /api/v1/appIndicator/previewSql2

- operationId：`previewSql2UsingPOST`
- 摘要：sql预览2-根据指标id查询配置sql
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| previewSqlReq | body | True | previewSqlReq | `{"in":"body","name":"previewSqlReq","description":"previewSqlReq","required":true,"schema":{"originalRef":"IndicatorPreviewSqlReq","$ref":"#/definitions/IndicatorPreviewSqlReq"}}` |

### 参数引用模型

引用模型：[IndicatorPreviewSqlReq](../models/I.md#schema-37ecd981a4f2)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "sql预览2-根据指标id查询配置sql",
  "operationId": "previewSql2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "previewSqlReq",
      "description": "previewSqlReq",
      "required": true,
      "schema": {
        "originalRef": "IndicatorPreviewSqlReq",
        "$ref": "#/definitions/IndicatorPreviewSqlReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-fdeb7a05ed33"></a>
## GET /api/v1/appIndicator/queryAreaFactTableList

- operationId：`queryAreaFactTableListUsingGET`
- 摘要：获取所有事实表(下拉框,区域)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取所有事实表(下拉框,区域)",
  "operationId": "queryAreaFactTableListUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-dfd724f2d368"></a>
## GET /api/v1/appIndicator/queryAreaFactTableWd

- operationId：`queryAreaFactTableWdUsingGET`
- 摘要：获取事实表维度(下拉框,区域)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| factTableName | query | True | factTableName | `{"name":"factTableName","in":"query","description":"factTableName","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取事实表维度(下拉框,区域)",
  "operationId": "queryAreaFactTableWdUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "factTableName",
      "in": "query",
      "description": "factTableName",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-b45bea14ccc8"></a>
## GET /api/v1/appIndicator/queryFactTableDimTableAndColumns

- operationId：`queryFactTableDimTableAndColumnsUsingGET`
- 摘要：查询事实表对应的维度表和维度表的列名
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| factTableName | query | True | factTableName | `{"name":"factTableName","in":"query","description":"factTableName","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "查询事实表对应的维度表和维度表的列名",
  "operationId": "queryFactTableDimTableAndColumnsUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "factTableName",
      "in": "query",
      "description": "factTableName",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-e79ac6b750ff"></a>
## GET /api/v1/appIndicator/queryFactTableList

- operationId：`queryFactTableListUsingGET`
- 摘要：获取所有事实表(下拉框)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取所有事实表(下拉框)",
  "operationId": "queryFactTableListUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-7462d747547d"></a>
## GET /api/v1/appIndicator/queryFactTableWd

- operationId：`queryFactTableWdUsingGET`
- 摘要：获取事实表维度(下拉框)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| factTableName | query | True | factTableName | `{"name":"factTableName","in":"query","description":"factTableName","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "获取事实表维度(下拉框)",
  "operationId": "queryFactTableWdUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "factTableName",
      "in": "query",
      "description": "factTableName",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-024827120875"></a>
## POST /api/v1/appIndicator/queryIndicatorList

- operationId：`queryIndicatorListUsingPOST`
- 摘要：指标列表分页查询
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| pageParams | body | True | pageParams | `{"in":"body","name":"pageParams","description":"pageParams","required":true,"schema":{"originalRef":"PageParams«AppIndicatorReq»","$ref":"#/definitions/PageParams«AppIndicatorReq»"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[PageParams«AppIndicatorReq»](../models/P.md#schema-28ff774163ff)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "指标列表分页查询",
  "operationId": "queryIndicatorListUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "pageParams",
      "description": "pageParams",
      "required": true,
      "schema": {
        "originalRef": "PageParams«AppIndicatorReq»",
        "$ref": "#/definitions/PageParams«AppIndicatorReq»"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-f6e4956dad7c"></a>
## POST /api/v1/appIndicator/saveCaliberDetail

- operationId：`saveCaliberDetailUsingPOST_1`
- 摘要：保存口径明细
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorCaliberDefineReq","$ref":"#/definitions/IndicatorCaliberDefineReq"}}` |

### 参数引用模型

引用模型：[IndicatorCaliberDefineReq](../models/I.md#schema-068b35206dff)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "保存口径明细",
  "operationId": "saveCaliberDetailUsingPOST_1",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorCaliberDefineReq",
        "$ref": "#/definitions/IndicatorCaliberDefineReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-97191a84f28f"></a>
## POST /api/v1/appIndicator/saveDimDrillDownSeq

- operationId：`saveDimDrillDownSeqUsingPOST`
- 摘要：保存维度下钻顺序
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"type":"array","items":{"originalRef":"IndicatorDimDrillDownSeqDto","$ref":"#/definitions/IndicatorDimDrillDownSeqDto"}}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[IndicatorDimDrillDownSeqDto](../models/I.md#schema-166868bc9eb6)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "保存维度下钻顺序",
  "operationId": "saveDimDrillDownSeqUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "type": "array",
        "items": {
          "originalRef": "IndicatorDimDrillDownSeqDto",
          "$ref": "#/definitions/IndicatorDimDrillDownSeqDto"
        }
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-364e4044d611"></a>
## POST /api/v1/appIndicator/saveIndicatorInfo

- operationId：`saveIndicatorInfoUsingPOST_1`
- 摘要：保存指标
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorInfoReq","$ref":"#/definitions/IndicatorInfoReq"}}` |

### 参数引用模型

引用模型：[IndicatorInfoReq](../models/I.md#schema-72d88d59451d)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "保存指标",
  "operationId": "saveIndicatorInfoUsingPOST_1",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorInfoReq",
        "$ref": "#/definitions/IndicatorInfoReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-6eb27df1fb88"></a>
## POST /api/v1/appIndicator/sqlConfigCheck

- operationId：`sqlConfigCheckUsingPOST`
- 摘要：sql配置接口-sql校验
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dto | body | True | dto | `{"in":"body","name":"dto","description":"dto","required":true,"schema":{"originalRef":"IndicatorSqlConfigDto","$ref":"#/definitions/IndicatorSqlConfigDto"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[IndicatorSqlConfigDto](../models/I.md#schema-4839a3233e6e)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "sql配置接口-sql校验",
  "operationId": "sqlConfigCheckUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "dto",
      "description": "dto",
      "required": true,
      "schema": {
        "originalRef": "IndicatorSqlConfigDto",
        "$ref": "#/definitions/IndicatorSqlConfigDto"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-c31c309deaeb"></a>
## POST /api/v1/appIndicator/sqlConfigTemplate

- operationId：`sqlConfigTemplateUsingPOST`
- 摘要：sql配置接口
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| dto | body | True | dto | `{"in":"body","name":"dto","description":"dto","required":true,"schema":{"originalRef":"IndicatorSqlConfigDto","$ref":"#/definitions/IndicatorSqlConfigDto"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[IndicatorSqlConfigDto](../models/I.md#schema-4839a3233e6e)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "sql配置接口",
  "operationId": "sqlConfigTemplateUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "dto",
      "description": "dto",
      "required": true,
      "schema": {
        "originalRef": "IndicatorSqlConfigDto",
        "$ref": "#/definitions/IndicatorSqlConfigDto"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-6457b6acd77c"></a>
## GET /api/v1/appIndicator/updateCompositeIndicator

- operationId：`updateCompositeIndicatorUsingGET`
- 摘要：根据复合指标ID更新指标的sql口径
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| indicatorId | query | True | indicatorId | `{"name":"indicatorId","in":"query","description":"indicatorId","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "根据复合指标ID更新指标的sql口径",
  "operationId": "updateCompositeIndicatorUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "indicatorId",
      "in": "query",
      "description": "indicatorId",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-fbedd61f54f9"></a>
## POST /api/v1/appIndicator/updateIndicatorStatus

- operationId：`updateIndicatorStatusUsingPOST`
- 摘要：修改指标状态
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"AppIndicatorStatusReq","$ref":"#/definitions/AppIndicatorStatusReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[AppIndicatorStatusReq](../models/A.md#schema-e10b4e5c1421)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "修改指标状态",
  "operationId": "updateIndicatorStatusUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "AppIndicatorStatusReq",
        "$ref": "#/definitions/AppIndicatorStatusReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-a6e5a5ece000"></a>
## GET /api/v1/appIndicator/v2/deleteIndicatorByBusinessCode

- operationId：`deleteIndicatorByBusinessCodeV2UsingGET`
- 摘要：新指标体系-删除指标(按指标外码)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| indicatorBusinessCode | query | True | indicatorBusinessCode | `{"name":"indicatorBusinessCode","in":"query","description":"indicatorBusinessCode","required":true,"type":"string","allowEmptyValue":false}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-删除指标(按指标外码)",
  "operationId": "deleteIndicatorByBusinessCodeV2UsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "indicatorBusinessCode",
      "in": "query",
      "description": "indicatorBusinessCode",
      "required": true,
      "type": "string",
      "allowEmptyValue": false
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-d241709f1df9"></a>
## POST /api/v1/appIndicator/v2/exportIndicatorBatch

- operationId：`exportIndicatorBatchV2UsingPOST`
- 摘要：新指标体系-指标列表批量导出(补齐依赖原子指标)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorExportReq","$ref":"#/definitions/IndicatorExportReq"}}` |

### 参数引用模型

引用模型：[IndicatorExportReq](../models/I.md#schema-1eed7101e938)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-指标列表批量导出(补齐依赖原子指标)",
  "operationId": "exportIndicatorBatchV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorExportReq",
        "$ref": "#/definitions/IndicatorExportReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-14d483efe430"></a>
## POST /api/v1/appIndicator/v2/exportIndicatorBatchInternal

- operationId：`exportIndicatorBatchInternalV2UsingPOST`
- 摘要：新指标体系-指标列表批量导出(两层zip,补齐依赖原子指标)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorExportReq","$ref":"#/definitions/IndicatorExportReq"}}` |

### 参数引用模型

引用模型：[IndicatorExportReq](../models/I.md#schema-1eed7101e938)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-指标列表批量导出(两层zip,补齐依赖原子指标)",
  "operationId": "exportIndicatorBatchInternalV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorExportReq",
        "$ref": "#/definitions/IndicatorExportReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-9612c3f3b118"></a>
## POST /api/v1/appIndicator/v2/exportIndicatorList

- operationId：`exportIndicatorListV2UsingPOST`
- 摘要：新指标体系-指标列表导出
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorExportReq","$ref":"#/definitions/IndicatorExportReq"}}` |

### 参数引用模型

引用模型：[IndicatorExportReq](../models/I.md#schema-1eed7101e938)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-指标列表导出",
  "operationId": "exportIndicatorListV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorExportReq",
        "$ref": "#/definitions/IndicatorExportReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-fa588a23b1c9"></a>
## POST /api/v1/appIndicator/v2/generateIndicatorBusinessCode

- operationId：`generateIndicatorBusinessCodeV2UsingPOST`
- 摘要：新指标体系-生成指标业务代码(原子/派生/复合)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorInfoNewReq","$ref":"#/definitions/IndicatorInfoNewReq"}}` |

### 参数引用模型

引用模型：[IndicatorInfoNewReq](../models/I.md#schema-3111463e2393)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-生成指标业务代码(原子/派生/复合)",
  "operationId": "generateIndicatorBusinessCodeV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorInfoNewReq",
        "$ref": "#/definitions/IndicatorInfoNewReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-802dac1c311d"></a>
## POST /api/v1/appIndicator/v2/generateIndicatorBusinessName

- operationId：`generateIndicatorBusinessNameV2UsingPOST`
- 摘要：新指标体系-生成指标中文名称(原子/派生/复合)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorInfoNewReq","$ref":"#/definitions/IndicatorInfoNewReq"}}` |

### 参数引用模型

引用模型：[IndicatorInfoNewReq](../models/I.md#schema-3111463e2393)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-生成指标中文名称(原子/派生/复合)",
  "operationId": "generateIndicatorBusinessNameV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorInfoNewReq",
        "$ref": "#/definitions/IndicatorInfoNewReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-40970ad4337b"></a>
## POST /api/v1/appIndicator/v2/importIndicatorList/import

- operationId：`importIndicatorListV2UsingPOST`
- 摘要：新指标体系-指标导入
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| file | formData | True | file | `{"name":"file","in":"formData","description":"file","required":true,"type":"array","items":{"type":"file"},"collectionFormat":"multi"}` |
| isOverWrite | query | True | isOverWrite | `{"name":"isOverWrite","in":"query","description":"isOverWrite","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-指标导入",
  "operationId": "importIndicatorListV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "name": "file",
      "in": "formData",
      "description": "file",
      "required": true,
      "type": "array",
      "items": {
        "type": "file"
      },
      "collectionFormat": "multi"
    },
    {
      "name": "isOverWrite",
      "in": "query",
      "description": "isOverWrite",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-6d51a3b74ff3"></a>
## POST /api/v1/appIndicator/v2/previewSql

- operationId：`previewSqlV2UsingPOST`
- 摘要：sql预览
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"SqlPreviewReq","$ref":"#/definitions/SqlPreviewReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[SqlPreviewReq](../models/S.md#schema-21309e7d3455)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "sql预览",
  "operationId": "previewSqlV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "SqlPreviewReq",
        "$ref": "#/definitions/SqlPreviewReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-811d220819ad"></a>
## GET /api/v1/appIndicator/v2/queryAtomIndicatorByBusinessCode

- operationId：`queryAtomIndicatorByBusinessCodeUsingGET`
- 摘要：新指标体系-按指标外码查询指标完整信息(指标+口径定义+口径明细)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| indicatorBusinessCode | query | True | indicatorBusinessCode | `{"name":"indicatorBusinessCode","in":"query","description":"indicatorBusinessCode","required":true,"type":"string","allowEmptyValue":false}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-按指标外码查询指标完整信息(指标+口径定义+口径明细)",
  "operationId": "queryAtomIndicatorByBusinessCodeUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "indicatorBusinessCode",
      "in": "query",
      "description": "indicatorBusinessCode",
      "required": true,
      "type": "string",
      "allowEmptyValue": false
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-954505405bf3"></a>
## GET /api/v1/appIndicator/v2/queryAtomIndicatorList

- operationId：`queryAtomIndicatorListV2UsingGET`
- 摘要：新指标体系-查询所有原子指标
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-查询所有原子指标",
  "operationId": "queryAtomIndicatorListV2UsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-0fdd3360ce29"></a>
## POST /api/v1/appIndicator/v2/queryIncrementIndicatorList

- operationId：`queryIncrementIndicatorListUsingPOST`
- 摘要：新指标体系-按更新时间增量查询管理指标
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | False | 增量查询参数 | `{"in":"body","name":"req","description":"增量查询参数","required":false,"schema":{"originalRef":"IndicatorIncrementPageReq","$ref":"#/definitions/IndicatorIncrementPageReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[IndicatorIncrementPageReq](../models/I.md#schema-9b3acd4793b7)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-按更新时间增量查询管理指标",
  "operationId": "queryIncrementIndicatorListUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "增量查询参数",
      "required": false,
      "schema": {
        "originalRef": "IndicatorIncrementPageReq",
        "$ref": "#/definitions/IndicatorIncrementPageReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-54aa550e93c8"></a>
## GET /api/v1/appIndicator/v2/queryIndicatorDetailByBusinessCode

- operationId：`queryIndicatorDetailByBusinessCodeUsingGET`
- 摘要：新指标体系-按指标外码查询指标详情(基础信息+业务路径+口径定义+口径明细)
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：未声明
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| indicatorBusinessCode | query | True | indicatorBusinessCode | `{"name":"indicatorBusinessCode","in":"query","description":"indicatorBusinessCode","required":true,"type":"string","allowEmptyValue":false}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-按指标外码查询指标详情(基础信息+业务路径+口径定义+口径明细)",
  "operationId": "queryIndicatorDetailByBusinessCodeUsingGET",
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "indicatorBusinessCode",
      "in": "query",
      "description": "indicatorBusinessCode",
      "required": true,
      "type": "string",
      "allowEmptyValue": false
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-d91dcb321d70"></a>
## POST /api/v1/appIndicator/v2/queryIndicatorDetailList

- operationId：`queryIndicatorDetailListUsingPOST`
- 摘要：新指标体系-按指标外码或指标ID查询指标详情
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | False | 指标详情查询参数 | `{"in":"body","name":"req","description":"指标详情查询参数","required":false,"schema":{"originalRef":"IndicatorDetailQueryReq","$ref":"#/definitions/IndicatorDetailQueryReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[IndicatorDetailQueryReq](../models/I.md#schema-d88ee0bed6d8)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-按指标外码或指标ID查询指标详情",
  "operationId": "queryIndicatorDetailListUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "指标详情查询参数",
      "required": false,
      "schema": {
        "originalRef": "IndicatorDetailQueryReq",
        "$ref": "#/definitions/IndicatorDetailQueryReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-2473220a0a45"></a>
## POST /api/v1/appIndicator/v2/queryIndicatorList

- operationId：`queryIndicatorListV2UsingPOST`
- 摘要：新指标体系-指标列表分页查询
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorPageReq","$ref":"#/definitions/IndicatorPageReq"}}` |

### 参数引用模型

引用模型：[IndicatorPageReq](../models/I.md#schema-bf40da92eaea)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-指标列表分页查询",
  "operationId": "queryIndicatorListV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorPageReq",
        "$ref": "#/definitions/IndicatorPageReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-758d5804e09f"></a>
## POST /api/v1/appIndicator/v2/queryIndicatorSimplePageList

- operationId：`queryIndicatorSimplePageListV2UsingPOST`
- 摘要：新指标体系-指标精简列表分页查询
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorSimplePageReq","$ref":"#/definitions/IndicatorSimplePageReq"}}` |

### 参数引用模型

引用模型：[IndicatorSimplePageReq](../models/I.md#schema-c356417b7eb2)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-指标精简列表分页查询",
  "operationId": "queryIndicatorSimplePageListV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorSimplePageReq",
        "$ref": "#/definitions/IndicatorSimplePageReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-e06fcd2b333d"></a>
## POST /api/v1/appIndicator/v2/queryReconcileIndicatorList

- operationId：`queryReconcileIndicatorListUsingPOST`
- 摘要：新指标体系-按开始/结束日期增量对账查询指标清单
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| req | body | False | 对账查询参数 | `{"in":"body","name":"req","description":"对账查询参数","required":false,"schema":{"originalRef":"IndicatorReconcileReq","$ref":"#/definitions/IndicatorReconcileReq"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[IndicatorReconcileReq](../models/I.md#schema-e4209cf2bb39)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-按开始/结束日期增量对账查询指标清单",
  "operationId": "queryReconcileIndicatorListUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "in": "body",
      "name": "req",
      "description": "对账查询参数",
      "required": false,
      "schema": {
        "originalRef": "IndicatorReconcileReq",
        "$ref": "#/definitions/IndicatorReconcileReq"
      }
    },
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-8f804225d276"></a>
## POST /api/v1/appIndicator/v2/saveCaliberDetail

- operationId：`saveCaliberDetailV2UsingPOST`
- 摘要：保存口径明细
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorInfoNewReq","$ref":"#/definitions/IndicatorInfoNewReq"}}` |

### 参数引用模型

引用模型：[IndicatorInfoNewReq](../models/I.md#schema-3111463e2393)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "保存口径明细",
  "operationId": "saveCaliberDetailV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorInfoNewReq",
        "$ref": "#/definitions/IndicatorInfoNewReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-ad384c54be96"></a>
## POST /api/v1/appIndicator/v2/saveIndicatorConfig

- operationId：`saveIndicatorConfigUsingPOST`
- 摘要：saveIndicatorConfig
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"SaveReq","$ref":"#/definitions/SaveReq"}}` |

### 参数引用模型

引用模型：[SaveReq](../models/S.md#schema-1132d7dc4987)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "saveIndicatorConfig",
  "operationId": "saveIndicatorConfigUsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "SaveReq",
        "$ref": "#/definitions/SaveReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```

<a id="op-36f1636927ef"></a>
## POST /api/v1/appIndicator/v2/saveIndicatorInfo

- operationId：`saveIndicatorInfoV2UsingPOST`
- 摘要：新指标体系-保存指标
- 描述：未声明
- 标签：["指标管理"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"IndicatorInfoNewReq","$ref":"#/definitions/IndicatorInfoNewReq"}}` |

### 参数引用模型

引用模型：[IndicatorInfoNewReq](../models/I.md#schema-3111463e2393)

### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-a5720a5fff15)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinMvcResponse",
      "$ref": "#/definitions/WinMvcResponse"
    }
  },
  "401": {
    "description": "认证失败"
  },
  "403": {
    "description": "权限不足"
  },
  "429": {
    "description": "请求过多"
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "指标管理"
  ],
  "summary": "新指标体系-保存指标",
  "operationId": "saveIndicatorInfoV2UsingPOST",
  "consumes": [
    "application/json"
  ],
  "produces": [
    "*/*"
  ],
  "parameters": [
    {
      "name": "W-FLOW",
      "in": "header",
      "description": "W-FLOW",
      "required": false,
      "type": "string",
      "enum": [
        "default",
        "canary"
      ]
    },
    {
      "name": "W-SEQ",
      "in": "header",
      "description": "W-SEQ",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-DEBUG",
      "in": "header",
      "description": "X-DEBUG",
      "required": false,
      "type": "string",
      "enum": [
        "hybrid",
        "false"
      ]
    },
    {
      "name": "X-LOCALE",
      "in": "header",
      "description": "X-LOCALE",
      "required": false,
      "type": "string"
    },
    {
      "name": "X-LOGGER",
      "in": "header",
      "description": "X-LOGGER",
      "required": false,
      "type": "string",
      "enum": [
        "off",
        "trace"
      ]
    },
    {
      "name": "X-LOGGER-EVENT",
      "in": "header",
      "description": "X-LOGGER-EVENT",
      "required": false,
      "type": "string"
    },
    {
      "in": "body",
      "name": "req",
      "description": "req",
      "required": true,
      "schema": {
        "originalRef": "IndicatorInfoNewReq",
        "$ref": "#/definitions/IndicatorInfoNewReq"
      }
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinMvcResponse",
        "$ref": "#/definitions/WinMvcResponse"
      }
    },
    "401": {
      "description": "认证失败"
    },
    "403": {
      "description": "权限不足"
    },
    "429": {
      "description": "请求过多"
    }
  },
  "security": [
    {
      "Authorization": [
        "global"
      ]
    },
    {
      "X-DEBUG": [
        "global"
      ]
    },
    {
      "W-FLOW": [
        "global"
      ]
    },
    {
      "W-SEQ": [
        "global"
      ]
    },
    {
      "X-LOCALE": [
        "global"
      ]
    },
    {
      "X-LOGGER": [
        "global"
      ]
    },
    {
      "X-LOGGER-EVENT": [
        "global"
      ]
    }
  ],
  "deprecated": false
}
```
