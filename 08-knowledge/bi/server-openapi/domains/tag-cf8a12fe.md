# 三方免密登录

> 根据 Swagger 2.0 快照整理，未逐项实测；详见 [使用约定](../conventions.md)。

<a id="op-ad8bff3978b9"></a>
## GET /api/v1/mobile_fuxin/ddqv/thirdFree/thirdFreeLogin

- operationId：`thirdFreeLoginUsingGET`
- 摘要：三方免密登录
- 描述：未声明
- 标签：["三方免密登录"]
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
| appCode | query | True | appCode | `{"name":"appCode","in":"query","description":"appCode","required":true,"type":"string"}` |
| sign | query | True | sign | `{"name":"sign","in":"query","description":"sign","required":true,"type":"string"}` |
| timespan | query | True | timespan | `{"name":"timespan","in":"query","description":"timespan","required":true,"type":"integer","format":"int64"}` |
| userCode | query | True | userCode | `{"name":"userCode","in":"query","description":"userCode","required":true,"type":"string"}` |

### 参数引用模型

无模型引用。

### 响应

```json
{
  "200": {
    "description": "OK",
    "schema": {
      "type": "object"
    }
  }
}
```

### 完整操作定义

```json
{
  "tags": [
    "三方免密登录"
  ],
  "summary": "三方免密登录",
  "operationId": "thirdFreeLoginUsingGET",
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
      "name": "appCode",
      "in": "query",
      "description": "appCode",
      "required": true,
      "type": "string"
    },
    {
      "name": "sign",
      "in": "query",
      "description": "sign",
      "required": true,
      "type": "string"
    },
    {
      "name": "timespan",
      "in": "query",
      "description": "timespan",
      "required": true,
      "type": "integer",
      "format": "int64"
    },
    {
      "name": "userCode",
      "in": "query",
      "description": "userCode",
      "required": true,
      "type": "string"
    }
  ],
  "responses": {
    "200": {
      "description": "OK",
      "schema": {
        "type": "object"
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
