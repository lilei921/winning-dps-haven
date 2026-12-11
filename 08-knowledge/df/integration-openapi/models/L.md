# Schema 模型：L

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-LakeMetadataPageDto"></a>
## LakeMetadataPageDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `rows` | `{"type":"array","items":{"$ref":"#/components/schemas/LakeTableMetadataDto"}}`<br>模型：[LakeTableMetadataDto](../models/L.md#schema-LakeTableMetadataDto) | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "rows": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/LakeTableMetadataDto"
      }
    },
    "total": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-LakeMetadataRefreshResultDto"></a>
## LakeMetadataRefreshResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `accepted` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `alreadyProcessing` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `requiresSave` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "accepted": {
      "type": "integer",
      "format": "int32"
    },
    "alreadyProcessing": {
      "type": "integer",
      "format": "int32"
    },
    "requiresSave": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-LakeMetadataRequest"></a>
## LakeMetadataRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 是 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `page` | `{"minimum":1,"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"maximum":200,"minimum":1,"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scope` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "jobId"
  ],
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "page": {
      "minimum": 1,
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "maximum": 200,
      "minimum": 1,
      "type": "integer",
      "format": "int32"
    },
    "status": {
      "type": "string"
    },
    "scope": {
      "type": "string"
    },
    "tableIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    }
  }
}
```


<a id="schema-LakeMetadataSummaryDto"></a>
## LakeMetadataSummaryDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `total` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `metadataReady` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `canPrepare` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `canExecute` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dispatcherEnabled` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `WAITING` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `PENDING` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `RUNNING` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `SUCCESS` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `FAILED` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `MISSING` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `STALE` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "total": {
      "type": "integer",
      "format": "int64"
    },
    "metadataReady": {
      "type": "boolean"
    },
    "canPrepare": {
      "type": "boolean"
    },
    "canExecute": {
      "type": "boolean"
    },
    "dispatcherEnabled": {
      "type": "boolean"
    },
    "WAITING": {
      "type": "integer",
      "format": "int64"
    },
    "PENDING": {
      "type": "integer",
      "format": "int64"
    },
    "RUNNING": {
      "type": "integer",
      "format": "int64"
    },
    "SUCCESS": {
      "type": "integer",
      "format": "int64"
    },
    "FAILED": {
      "type": "integer",
      "format": "int64"
    },
    "MISSING": {
      "type": "integer",
      "format": "int64"
    },
    "STALE": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-LakeTableMetadataDto"></a>
## LakeTableMetadataDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `errorCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `errorMessage` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `refreshedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `error` | `{"type":"string","deprecated":true}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "tableId": {
      "type": "integer",
      "format": "int64"
    },
    "tableName": {
      "type": "string"
    },
    "status": {
      "type": "string"
    },
    "errorCode": {
      "type": "string"
    },
    "errorMessage": {
      "type": "string"
    },
    "errorDetail": {
      "type": "string"
    },
    "refreshedAt": {
      "type": "string",
      "format": "date-time"
    },
    "error": {
      "type": "string",
      "deprecated": true
    }
  }
}
```
