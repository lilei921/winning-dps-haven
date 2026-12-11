# Schema 模型：M

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-MetadataCaseAdaptJobResult"></a>
## MetadataCaseAdaptJobResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["SUCCESS","UNCHANGED","FAILED"]}` | 未列为必填 | 未声明 |
| `schemaUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnAliasUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnTypeUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `mappingUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `stepAliasUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `joinUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `conditionScriptUpdated` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `typeMismatchCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `typeLockedDifferenceCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `typeMetadataIncompleteCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `warnings` | `{"type":"array","items":{"$ref":"#/components/schemas/MetadataCaseAdaptWarning"}}`<br>模型：[MetadataCaseAdaptWarning](../models/M.md#schema-MetadataCaseAdaptWarning) | 未列为必填 | 未声明 |
| `errorCode` | `{"type":"string","enum":["JOB_NOT_FOUND","UNSUPPORTED_JOB_TYPE","DATASOURCE_NOT_FOUND","DATASOURCE_CONNECTION_FAILED","SCHEMA_NOT_FOUND","SCHEMA_AMBIGUOUS","TABLE_NOT_FOUND","TABLE_AMBIGUOUS","COLUMN_NOT_FOUND","COLUMN_AMBIGUOUS","MAPPING_INVALID","CONDITION_SCRIPT_AMBIGUOUS","CONDITION_SCRIPT_UNSUPPORTED","CONCURRENT_MODIFICATION","PERSIST_FAILED"]}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "status": {
      "type": "string",
      "enum": [
        "SUCCESS",
        "UNCHANGED",
        "FAILED"
      ]
    },
    "schemaUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "tableUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "columnUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "columnAliasUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "columnTypeUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "mappingUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "stepAliasUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "joinUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "conditionScriptUpdated": {
      "type": "integer",
      "format": "int32"
    },
    "typeMismatchCount": {
      "type": "integer",
      "format": "int32"
    },
    "typeLockedDifferenceCount": {
      "type": "integer",
      "format": "int32"
    },
    "typeMetadataIncompleteCount": {
      "type": "integer",
      "format": "int32"
    },
    "warnings": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/MetadataCaseAdaptWarning"
      }
    },
    "errorCode": {
      "type": "string",
      "enum": [
        "JOB_NOT_FOUND",
        "UNSUPPORTED_JOB_TYPE",
        "DATASOURCE_NOT_FOUND",
        "DATASOURCE_CONNECTION_FAILED",
        "SCHEMA_NOT_FOUND",
        "SCHEMA_AMBIGUOUS",
        "TABLE_NOT_FOUND",
        "TABLE_AMBIGUOUS",
        "COLUMN_NOT_FOUND",
        "COLUMN_AMBIGUOUS",
        "MAPPING_INVALID",
        "CONDITION_SCRIPT_AMBIGUOUS",
        "CONDITION_SCRIPT_UNSUPPORTED",
        "CONCURRENT_MODIFICATION",
        "PERSIST_FAILED"
      ]
    },
    "message": {
      "type": "string"
    }
  }
}
```


<a id="schema-MetadataCaseAdaptRequest"></a>
## MetadataCaseAdaptRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `typeSyncMode` | `{"type":"string","enum":["CASE_ONLY","ACTUAL_METADATA"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "typeSyncMode": {
      "type": "string",
      "enum": [
        "CASE_ONLY",
        "ACTUAL_METADATA"
      ]
    }
  }
}
```


<a id="schema-MetadataCaseAdaptResult"></a>
## MetadataCaseAdaptResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `requestedCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `successCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `unchangedCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failedCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `warningCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `results` | `{"type":"array","items":{"$ref":"#/components/schemas/MetadataCaseAdaptJobResult"}}`<br>模型：[MetadataCaseAdaptJobResult](../models/M.md#schema-MetadataCaseAdaptJobResult) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "requestedCount": {
      "type": "integer",
      "format": "int32"
    },
    "successCount": {
      "type": "integer",
      "format": "int32"
    },
    "unchangedCount": {
      "type": "integer",
      "format": "int32"
    },
    "failedCount": {
      "type": "integer",
      "format": "int32"
    },
    "warningCount": {
      "type": "integer",
      "format": "int32"
    },
    "results": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/MetadataCaseAdaptJobResult"
      }
    }
  }
}
```


<a id="schema-MetadataCaseAdaptWarning"></a>
## MetadataCaseAdaptWarning

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `warningCode` | `{"type":"string","enum":["COLUMN_TYPE_MISMATCH","TYPE_LOCKED_DIFFERENCE","TYPE_METADATA_INCOMPLETE"]}` | 未列为必填 | 未声明 |
| `entityId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `field` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `importedValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `actualValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `importedTypeDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `actualTypeDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "warningCode": {
      "type": "string",
      "enum": [
        "COLUMN_TYPE_MISMATCH",
        "TYPE_LOCKED_DIFFERENCE",
        "TYPE_METADATA_INCOMPLETE"
      ]
    },
    "entityId": {
      "type": "integer",
      "format": "int64"
    },
    "field": {
      "type": "string"
    },
    "importedValue": {
      "type": "string"
    },
    "actualValue": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "columnName": {
      "type": "string"
    },
    "importedTypeDetail": {
      "type": "string"
    },
    "actualTypeDetail": {
      "type": "string"
    }
  }
}
```


<a id="schema-MetadataParam"></a>
## MetadataParam

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `datasourceId` | `{"type":"integer","format":"int64"}` | 是 | 未声明 |
| `schemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "datasourceId"
  ],
  "type": "object",
  "properties": {
    "datasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "schemaName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  }
}
```


<a id="schema-MigrateDto"></a>
## MigrateDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceDbId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceSchema` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `overWritten` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `migrateId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `writeFile` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `writeDb` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `print` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceDbId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceSchema": {
      "type": "string"
    },
    "jobIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "overWritten": {
      "type": "boolean"
    },
    "migrateId": {
      "type": "string"
    },
    "writeFile": {
      "type": "boolean"
    },
    "writeDb": {
      "type": "boolean"
    },
    "print": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-MinimumDeliveryMenuVo"></a>
## MinimumDeliveryMenuVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selected` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `locked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `loadStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `unavailable` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"$ref":"#/components/schemas/MinimumDeliveryMenuVo"}}`<br>模型：[MinimumDeliveryMenuVo](../models/M.md#schema-MinimumDeliveryMenuVo) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "string"
    },
    "menuName": {
      "type": "string"
    },
    "parentId": {
      "type": "string"
    },
    "sysCode": {
      "type": "string"
    },
    "reportId": {
      "type": "string"
    },
    "selected": {
      "type": "integer",
      "format": "int32"
    },
    "locked": {
      "type": "boolean"
    },
    "loadStatus": {
      "type": "string"
    },
    "unavailable": {
      "type": "boolean"
    },
    "children": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/MinimumDeliveryMenuVo"
      }
    }
  }
}
```


<a id="schema-MsgSourcePage"></a>
## MsgSourcePage

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `index` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `size` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sort` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `field` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `key` | `{"type":"object","additionalProperties":{"type":"object"}}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `optimizeCountSql` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `optimizeOrderSql` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `content` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlMsgSource"}}`<br>模型：[EtlMsgSource](../models/E.md#schema-EtlMsgSource) | 未列为必填 | 未声明 |
| `totalElements` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `totalPages` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32","writeOnly":true}` | 未列为必填 | 未声明 |
| `pageNum` | `{"type":"integer","format":"int32","writeOnly":true}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "index": {
      "type": "integer",
      "format": "int32"
    },
    "size": {
      "type": "integer",
      "format": "int32"
    },
    "sort": {
      "type": "string"
    },
    "field": {
      "type": "string"
    },
    "searchKey": {
      "type": "string"
    },
    "key": {
      "type": "object",
      "additionalProperties": {
        "type": "object"
      }
    },
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "etlTaskId": {
      "type": "integer",
      "format": "int64"
    },
    "optimizeCountSql": {
      "type": "boolean"
    },
    "optimizeOrderSql": {
      "type": "boolean"
    },
    "content": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlMsgSource"
      }
    },
    "totalElements": {
      "type": "integer",
      "format": "int64"
    },
    "totalPages": {
      "type": "integer",
      "format": "int64"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "writeOnly": true
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "writeOnly": true
    }
  }
}
```


<a id="schema-MsgTemplate"></a>
## MsgTemplate

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 是 | 未声明 |
| `type` | `{"type":"string","enum":["JSON","XML"]}` | 未列为必填 | 未声明 |
| `templateContent` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `successReplay` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `abnormalReplay` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `codeTemplate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "name"
  ],
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "type": {
      "type": "string",
      "enum": [
        "JSON",
        "XML"
      ]
    },
    "templateContent": {
      "type": "string"
    },
    "successReplay": {
      "type": "string"
    },
    "abnormalReplay": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "codeTemplate": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    }
  }
}
```
