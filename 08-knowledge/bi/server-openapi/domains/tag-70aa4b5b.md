# 短信模板

> 根据 Swagger 2.0 快照整理，未逐项实测；详见 [使用约定](../conventions.md)。

<a id="op-caf35e7fafee"></a>
## POST /api/v1/msgTemplate/auth

- operationId：`authListUsingPOST`
- 摘要：短信权限分页查询
- 描述：未声明
- 标签：["短信模板"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| pageParams | body | True | pageParams | `{"in":"body","name":"pageParams","description":"pageParams","required":true,"schema":{"originalRef":"PageParams«MsgUserInfo»","$ref":"#/definitions/PageParams«MsgUserInfo»"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[PageParams«MsgUserInfo»](../models/P.md#schema-c723fa72fb2b)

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
    "短信模板"
  ],
  "summary": "短信权限分页查询",
  "operationId": "authListUsingPOST",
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
        "originalRef": "PageParams«MsgUserInfo»",
        "$ref": "#/definitions/PageParams«MsgUserInfo»"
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

<a id="op-7bc793ebcd25"></a>
## POST /api/v1/msgTemplate/delete/{ids}

- operationId：`deleteUsingPOST_28`
- 摘要：删除
- 描述：未声明
- 标签：["短信模板"]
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
    "短信模板"
  ],
  "summary": "删除",
  "operationId": "deleteUsingPOST_28",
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
  "deprecated": false
}
```

<a id="op-5b28706061e8"></a>
## GET /api/v1/msgTemplate/get/{id}

- operationId：`getByIdUsingGET_21`
- 摘要：获取单个信息
- 描述：未声明
- 标签：["短信模板"]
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
    "短信模板"
  ],
  "summary": "获取单个信息",
  "operationId": "getByIdUsingGET_21",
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
  "deprecated": false
}
```

<a id="op-50ebb6233b9b"></a>
## GET /api/v1/msgTemplate/getTemplateUsers

- operationId：`getTemplateUsersUsingGET`
- 摘要：模板的用户
- 描述：未声明
- 标签：["短信模板"]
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
| templateId | query | True | templateId | `{"name":"templateId","in":"query","description":"templateId","required":true,"type":"integer","format":"int64"}` |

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
    "短信模板"
  ],
  "summary": "模板的用户",
  "operationId": "getTemplateUsersUsingGET",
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
      "name": "templateId",
      "in": "query",
      "description": "templateId",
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
  "deprecated": false
}
```

<a id="op-880923059eed"></a>
## POST /api/v1/msgTemplate/list

- operationId：`pageListUsingPOST_30`
- 摘要：分页查询
- 描述：未声明
- 标签：["短信模板"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| pageParams | body | True | pageParams | `{"in":"body","name":"pageParams","description":"pageParams","required":true,"schema":{"originalRef":"PageParams«MsgTemplate»","$ref":"#/definitions/PageParams«MsgTemplate»"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[PageParams«MsgTemplate»](../models/P.md#schema-d9e88518f4b5)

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
    "短信模板"
  ],
  "summary": "分页查询",
  "operationId": "pageListUsingPOST_30",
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
        "originalRef": "PageParams«MsgTemplate»",
        "$ref": "#/definitions/PageParams«MsgTemplate»"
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

<a id="op-b07ba275dcc6"></a>
## POST /api/v1/msgTemplate/logList

- operationId：`dv_39`
- 摘要：dv:历史记录分页查询
- 描述：未声明
- 标签：["短信模板"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：[{"Authorization":["global"]},{"X-DEBUG":["global"]},{"W-FLOW":["global"]},{"W-SEQ":["global"]},{"X-LOCALE":["global"]},{"X-LOGGER":["global"]},{"X-LOGGER-EVENT":["global"]}]

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| pageParams | body | True | pageParams | `{"in":"body","name":"pageParams","description":"pageParams","required":true,"schema":{"originalRef":"PageParams«MsgHistory»","$ref":"#/definitions/PageParams«MsgHistory»"}}` |
| W-FLOW | header | False | W-FLOW | `{"name":"W-FLOW","in":"header","description":"W-FLOW","required":false,"type":"string","enum":["default","canary"]}` |
| W-SEQ | header | False | W-SEQ | `{"name":"W-SEQ","in":"header","description":"W-SEQ","required":false,"type":"string"}` |
| X-DEBUG | header | False | X-DEBUG | `{"name":"X-DEBUG","in":"header","description":"X-DEBUG","required":false,"type":"string","enum":["hybrid","false"]}` |
| X-LOCALE | header | False | X-LOCALE | `{"name":"X-LOCALE","in":"header","description":"X-LOCALE","required":false,"type":"string"}` |
| X-LOGGER | header | False | X-LOGGER | `{"name":"X-LOGGER","in":"header","description":"X-LOGGER","required":false,"type":"string","enum":["off","trace"]}` |
| X-LOGGER-EVENT | header | False | X-LOGGER-EVENT | `{"name":"X-LOGGER-EVENT","in":"header","description":"X-LOGGER-EVENT","required":false,"type":"string"}` |

### 参数引用模型

引用模型：[PageParams«MsgHistory»](../models/P.md#schema-341df7471ab9)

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
    "短信模板"
  ],
  "summary": "dv:历史记录分页查询",
  "operationId": "dv_39",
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
        "originalRef": "PageParams«MsgHistory»",
        "$ref": "#/definitions/PageParams«MsgHistory»"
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
    "createdAt": "2023-01-07",
    "id": "dv",
    "requirementNo": "",
    "sinceVersion": "1.0.0",
    "updatedAt": "2023-01-07"
  }
}
```

<a id="op-7fcd040bfe35"></a>
## GET /api/v1/msgTemplate/refreshUser

- operationId：`refreshUserUsingGET`
- 摘要：抽取用户信息
- 描述：未声明
- 标签：["短信模板"]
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
    "短信模板"
  ],
  "summary": "抽取用户信息",
  "operationId": "refreshUserUsingGET",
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

<a id="op-d72d8be7a132"></a>
## GET /api/v1/msgTemplate/resend/{id}/{userId}

- operationId：`resendUsingGET`
- 摘要：短信日志查看-重发
- 描述：未声明
- 标签：["短信模板"]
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
| userId | path | True | userId | `{"name":"userId","in":"path","description":"userId","required":true,"type":"integer","format":"int64"}` |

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
    "短信模板"
  ],
  "summary": "短信日志查看-重发",
  "operationId": "resendUsingGET",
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
    },
    {
      "name": "userId",
      "in": "path",
      "description": "userId",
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
  "deprecated": false
}
```

<a id="op-beb9aa396b7b"></a>
## POST /api/v1/msgTemplate/save

- operationId：`saveUsingPOST_29`
- 摘要：保存
- 描述：未声明
- 标签：["短信模板"]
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
| entity | body | True | entity | `{"in":"body","name":"entity","description":"entity","required":true,"schema":{"originalRef":"MsgTemplate","$ref":"#/definitions/MsgTemplate"}}` |

### 参数引用模型

引用模型：[MsgTemplate](../models/M.md#schema-265fffa7f842)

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
    "短信模板"
  ],
  "summary": "保存",
  "operationId": "saveUsingPOST_29",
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
        "originalRef": "MsgTemplate",
        "$ref": "#/definitions/MsgTemplate"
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

<a id="op-cb13f0e70780"></a>
## POST /api/v1/msgTemplate/sendLargeScreenMsg

- operationId：`sendLargeScreenMsgUsingPOST`
- 摘要：大屏消息发送
- 描述：未声明
- 标签：["短信模板"]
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
| msgSendDto | body | True | msgSendDto | `{"in":"body","name":"msgSendDto","description":"msgSendDto","required":true,"schema":{"originalRef":"MsgSendReq","$ref":"#/definitions/MsgSendReq"}}` |

### 参数引用模型

引用模型：[MsgSendReq](../models/M.md#schema-6220c987939c)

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
    "短信模板"
  ],
  "summary": "大屏消息发送",
  "operationId": "sendLargeScreenMsgUsingPOST",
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
      "name": "msgSendDto",
      "description": "msgSendDto",
      "required": true,
      "schema": {
        "originalRef": "MsgSendReq",
        "$ref": "#/definitions/MsgSendReq"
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

<a id="op-5e8a56f57f30"></a>
## GET /api/v1/msgTemplate/sendMsg/{id}

- operationId：`sendMsgUsingGET`
- 摘要：手动发送信息（短信，钉钉，企业微信,移动端消息，邮箱）
- 描述：未声明
- 标签：["短信模板"]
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
    "短信模板"
  ],
  "summary": "手动发送信息（短信，钉钉，企业微信,移动端消息，邮箱）",
  "operationId": "sendMsgUsingGET",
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
  "deprecated": false
}
```

<a id="op-076d4c7454d1"></a>
## POST /api/v1/msgTemplate/sendMsgTest

- operationId：`sendMsgTestUsingPOST`
- 摘要：手动发送短信
- 描述：未声明
- 标签：["短信模板"]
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
| msgSendDto | body | True | msgSendDto | `{"in":"body","name":"msgSendDto","description":"msgSendDto","required":true,"schema":{"originalRef":"MsgSendReq","$ref":"#/definitions/MsgSendReq"}}` |

### 参数引用模型

引用模型：[MsgSendReq](../models/M.md#schema-6220c987939c)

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
    "短信模板"
  ],
  "summary": "手动发送短信",
  "operationId": "sendMsgTestUsingPOST",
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
      "name": "msgSendDto",
      "description": "msgSendDto",
      "required": true,
      "schema": {
        "originalRef": "MsgSendReq",
        "$ref": "#/definitions/MsgSendReq"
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

<a id="op-826a2ec532fb"></a>
## POST /api/v1/msgTemplate/test

- operationId：`testUsingPOST`
- 摘要：测试模板结果
- 描述：未声明
- 标签：["短信模板"]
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
| entity | body | True | entity | `{"in":"body","name":"entity","description":"entity","required":true,"schema":{"originalRef":"MsgTemplate","$ref":"#/definitions/MsgTemplate"}}` |

### 参数引用模型

引用模型：[MsgTemplate](../models/M.md#schema-265fffa7f842)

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
    "短信模板"
  ],
  "summary": "测试模板结果",
  "operationId": "testUsingPOST",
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
        "originalRef": "MsgTemplate",
        "$ref": "#/definitions/MsgTemplate"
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

<a id="op-e1d278ba2047"></a>
## POST /api/v1/msgTemplate/updateTemplateUser

- operationId：`updateTemplateUserUsingPOST`
- 摘要：更新模板用户
- 描述：未声明
- 标签：["短信模板"]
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
| req | body | True | req | `{"in":"body","name":"req","description":"req","required":true,"schema":{"originalRef":"UpdateTemplateUserReq","$ref":"#/definitions/UpdateTemplateUserReq"}}` |

### 参数引用模型

引用模型：[UpdateTemplateUserReq](../models/U.md#schema-d8679b58be1e)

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
    "短信模板"
  ],
  "summary": "更新模板用户",
  "operationId": "updateTemplateUserUsingPOST",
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
        "originalRef": "UpdateTemplateUserReq",
        "$ref": "#/definitions/UpdateTemplateUserReq"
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

<a id="op-eb2ecf3ed3a4"></a>
## GET /api/v1/msgTemplate/users

- operationId：`getUsersUsingGET`
- 摘要：所有用户
- 描述：未声明
- 标签：["短信模板"]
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
| templateId | query | True | templateId | `{"name":"templateId","in":"query","description":"templateId","required":true,"type":"integer","format":"int64"}` |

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
    "短信模板"
  ],
  "summary": "所有用户",
  "operationId": "getUsersUsingGET",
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
      "name": "templateId",
      "in": "query",
      "description": "templateId",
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
  "deprecated": false
}
```
