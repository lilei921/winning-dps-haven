# 字段血缘关系

> 根据 Swagger 2.0 快照整理，未逐项实测；详见 [使用约定](../conventions.md)。

<a id="op-80c60045c76e"></a>
## POST /api/v1/appIndicator/appBloodColumnRelation/delete/{ids}

- operationId：`dv_20`
- 摘要：dv:删除
- 描述：未声明
- 标签：["字段血缘关系"]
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
| ids | path | True | ids | `{"name":"ids","in":"path","description":"ids","required":true,"type":"string"}` |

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
    "字段血缘关系"
  ],
  "summary": "dv:删除",
  "operationId": "dv_20",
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
      "name": "ids",
      "in": "path",
      "description": "ids",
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
  "deprecated": false,
  "winning": {
    "apiStatus": "DONE",
    "apiVersion": "v1",
    "createdAt": "2025-08-20",
    "id": "dv",
    "requirementNo": "",
    "sinceVersion": "1.0.0",
    "updatedAt": "2025-08-20"
  }
}
```

<a id="op-078a6f40f8ba"></a>
## GET /api/v1/appIndicator/appBloodColumnRelation/get/{id}

- operationId：`dv_21`
- 摘要：dv:获取单个信息
- 描述：未声明
- 标签：["字段血缘关系"]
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
| id | path | True | id | `{"name":"id","in":"path","description":"id","required":true,"type":"integer","format":"int64"}` |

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
    "字段血缘关系"
  ],
  "summary": "dv:获取单个信息",
  "operationId": "dv_21",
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
      "name": "id",
      "in": "path",
      "description": "id",
      "required": true,
      "type": "integer",
      "format": "int64"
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
  "deprecated": false,
  "winning": {
    "apiStatus": "DONE",
    "apiVersion": "v1",
    "createdAt": "2025-08-20",
    "id": "dv",
    "requirementNo": "",
    "sinceVersion": "1.0.0",
    "updatedAt": "2025-08-20"
  }
}
```

<a id="op-b695afc1c8bf"></a>
## POST /api/v1/appIndicator/appBloodColumnRelation/list

- operationId：`dv_22`
- 摘要：dv:分页查询
- 描述：未声明
- 标签：["字段血缘关系"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| pageParams | body | True | pageParams | `{"in":"body","name":"pageParams","description":"pageParams","required":true,"schema":{"originalRef":"PageParams«AppBloodColumnRelation»","$ref":"#/definitions/PageParams«AppBloodColumnRelation»"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[PageParams«AppBloodColumnRelation»](../models/P.md#schema-f0d0cdd2df29)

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
    "字段血缘关系"
  ],
  "summary": "dv:分页查询",
  "operationId": "dv_22",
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
        "originalRef": "PageParams«AppBloodColumnRelation»",
        "$ref": "#/definitions/PageParams«AppBloodColumnRelation»"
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
  "deprecated": false,
  "winning": {
    "apiStatus": "DONE",
    "apiVersion": "v1",
    "createdAt": "2025-08-20",
    "id": "dv",
    "requirementNo": "",
    "sinceVersion": "1.0.0",
    "updatedAt": "2025-08-20"
  }
}
```

<a id="op-7ff337f9e3c0"></a>
## POST /api/v1/appIndicator/appBloodColumnRelation/save

- operationId：`dv_23`
- 摘要：dv:保存
- 描述：未声明
- 标签：["字段血缘关系"]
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
| entity | body | True | entity | `{"in":"body","name":"entity","description":"entity","required":true,"schema":{"originalRef":"AppBloodColumnRelation","$ref":"#/definitions/AppBloodColumnRelation"}}` |

### 参数引用模型

引用模型：[AppBloodColumnRelation](../models/A.md#schema-444186d153d7)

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
    "字段血缘关系"
  ],
  "summary": "dv:保存",
  "operationId": "dv_23",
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
      "name": "entity",
      "description": "entity",
      "required": true,
      "schema": {
        "originalRef": "AppBloodColumnRelation",
        "$ref": "#/definitions/AppBloodColumnRelation"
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
  "deprecated": false,
  "winning": {
    "apiStatus": "DONE",
    "apiVersion": "v1",
    "createdAt": "2025-08-20",
    "id": "dv",
    "requirementNo": "",
    "sinceVersion": "1.0.0",
    "updatedAt": "2025-08-20"
  }
}
```
