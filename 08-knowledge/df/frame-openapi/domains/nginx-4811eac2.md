# 框架:nginx配置

> 根据 Swagger 2.0 快照整理，未逐项实测；详见 [使用约定](../conventions.md)。

<a id="op-43af7579d715"></a>
## POST /framework/service/nginx/queryAll

- operationId：`getAllNginxConfigUsingPOST`
- 摘要：getAllNginxConfig
- 描述：未声明
- 标签：["框架:nginx配置"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：未声明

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

引用模型：[WinRpcResponse](../models/W.md#schema-f6bdc51bbe9d)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinRpcResponse",
      "$ref": "#/definitions/WinRpcResponse"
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
    "框架:nginx配置"
  ],
  "summary": "getAllNginxConfig",
  "operationId": "getAllNginxConfigUsingPOST",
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
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinRpcResponse",
        "$ref": "#/definitions/WinRpcResponse"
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
  "deprecated": false
}
```

<a id="op-1f502b954adb"></a>
## POST /framework/service/nginx/upstream/queryAll

- operationId：`getAllNginxUpstreamConfigUsingPOST`
- 摘要：getAllNginxUpstreamConfig
- 描述：未声明
- 标签：["框架:nginx配置"]
- 弃用：False
- consumes：["application/json"]
- produces：["*/*"]
- 安全声明：未声明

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

引用模型：[WinRpcResponse](../models/W.md#schema-f6bdc51bbe9d)

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "originalRef": "WinRpcResponse",
      "$ref": "#/definitions/WinRpcResponse"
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
    "框架:nginx配置"
  ],
  "summary": "getAllNginxUpstreamConfig",
  "operationId": "getAllNginxUpstreamConfigUsingPOST",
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
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "originalRef": "WinRpcResponse",
        "$ref": "#/definitions/WinRpcResponse"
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
  "deprecated": false
}
```
