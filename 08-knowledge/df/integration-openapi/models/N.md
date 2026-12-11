# Schema 模型：N

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-NlpSource"></a>
## NlpSource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `nlpsourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `url` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reqHeaderConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reqBodyConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `respDataNode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchKey` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "nlpsourceId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "string"
    },
    "url": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "reqHeaderConfig": {
      "type": "string"
    },
    "reqBodyConfig": {
      "type": "string"
    },
    "respDataNode": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "searchKey": {
      "type": "string"
    }
  }
}
```


<a id="schema-NlpTestParam"></a>
## NlpTestParam

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `text` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rule` | `{"type":"object","properties":{"raw":{"type":"object","additionalProperties":{"type":"object"}},"config":{"$ref":"#/components/schemas/JSONConfig"},"empty":{"type":"boolean"}},"additionalProperties":{"type":"object"}}`<br>模型：[JSONConfig](../models/J.md#schema-JSONConfig) | 未列为必填 | 未声明 |
| `processType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `postScript` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nlpsourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "text": {
      "type": "string"
    },
    "rule": {
      "type": "object",
      "properties": {
        "raw": {
          "type": "object",
          "additionalProperties": {
            "type": "object"
          }
        },
        "config": {
          "$ref": "#/components/schemas/JSONConfig"
        },
        "empty": {
          "type": "boolean"
        }
      },
      "additionalProperties": {
        "type": "object"
      }
    },
    "processType": {
      "type": "string"
    },
    "postScript": {
      "type": "string"
    },
    "nlpsourceId": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```
