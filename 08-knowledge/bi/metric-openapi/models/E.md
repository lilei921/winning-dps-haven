# Schema 模型：E

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-bcb672550822"></a>
## EnvVersion

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCode` | `{"type":"string","description":"应用编码"}` | 未列为必填 | 应用编码 |
| `appId` | `{"type":"integer","format":"int64","description":"应用ID"}` | 未列为必填 | 应用ID |
| `envId` | `{"type":"string","description":"环境ID"}` | 未列为必填 | 环境ID |
| `envType` | `{"type":"string","description":"环境类型"}` | 未列为必填 | 环境类型 |
| `type` | `{"type":"string","description":"类型"}` | 未列为必填 | 类型 |
| `version` | `{"type":"string","description":"系统版本"}` | 未列为必填 | 系统版本 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCode": {
      "type": "string",
      "description": "应用编码"
    },
    "appId": {
      "type": "integer",
      "format": "int64",
      "description": "应用ID"
    },
    "envId": {
      "type": "string",
      "description": "环境ID"
    },
    "envType": {
      "type": "string",
      "description": "环境类型"
    },
    "type": {
      "type": "string",
      "description": "类型"
    },
    "version": {
      "type": "string",
      "description": "系统版本"
    }
  },
  "title": "EnvVersion"
}
```

<a id="schema-245b08fa1a6e"></a>
## EnvVersionQueryDTO

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `envId` | `{"type":"string","description":"环境id"}` | 未列为必填 | 环境id |
| `envVersions` | `{"type":"array","description":"环境版本信息","items":{"originalRef":"EnvVersion","$ref":"#/definitions/EnvVersion"}}`<br>模型：[EnvVersion](../models/E.md#schema-bcb672550822) | 未列为必填 | 环境版本信息 |
| `queryFlag` | `{"type":"boolean","description":"查询标识，true 则查询并更新，false 只查询"}` | 未列为必填 | 查询标识，true 则查询并更新，false 只查询 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "envId": {
      "type": "string",
      "description": "环境id"
    },
    "envVersions": {
      "type": "array",
      "description": "环境版本信息",
      "items": {
        "originalRef": "EnvVersion",
        "$ref": "#/definitions/EnvVersion"
      }
    },
    "queryFlag": {
      "type": "boolean",
      "description": "查询标识，true 则查询并更新，false 只查询"
    }
  },
  "title": "EnvVersionQueryDTO"
}
```

<a id="schema-186493a7a2e6"></a>
## ExportReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `expType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "expType": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "ExportReq"
}
```
