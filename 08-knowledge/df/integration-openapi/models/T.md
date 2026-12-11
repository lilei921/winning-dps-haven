# Schema 模型：T

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-TagJobCreateRequest"></a>
## TagJobCreateRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetSchemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetTables` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `tasks` | `{"type":"array","items":{"$ref":"#/components/schemas/TagJobTaskRequest"}}`<br>模型：[TagJobTaskRequest](../models/T.md#schema-TagJobTaskRequest) | 未列为必填 | 未声明 |
| `executionModes` | `{"type":"array","items":{"type":"string","enum":["STREAMING","BATCH","MANUAL"]}}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "topicId": {
      "type": "integer",
      "format": "int64"
    },
    "productId": {
      "type": "integer",
      "format": "int64"
    },
    "targetDatasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "targetSchemaName": {
      "type": "string"
    },
    "targetTables": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "tasks": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagJobTaskRequest"
      }
    },
    "executionModes": {
      "type": "array",
      "items": {
        "type": "string",
        "enum": [
          "STREAMING",
          "BATCH",
          "MANUAL"
        ]
      }
    },
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagJobTaskRequest"></a>
## TagJobTaskRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "taskName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagSqlAnalysisRequest"></a>
## TagSqlAnalysisRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `versionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisRequestId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "versionId": {
      "type": "integer",
      "format": "int64"
    },
    "sqlHash": {
      "type": "string"
    },
    "analysisRequestId": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagSqlDetail"></a>
## TagSqlDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `stepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `versionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `historyMatchesStep` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `selectedTarget` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTargetOperator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTargetTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `analysisRequestId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisOperator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analyzedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `analysisStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `candidateTargets` | `{"type":"array","items":{"$ref":"#/components/schemas/TargetTableCandidate"}}`<br>模型：[TargetTableCandidate](../models/T.md#schema-TargetTableCandidate) | 未列为必填 | 未声明 |
| `flags` | `{"type":"array","items":{"$ref":"#/components/schemas/TagSqlFlagView"}}`<br>模型：[TagSqlFlagView](../models/T.md#schema-TagSqlFlagView) | 未列为必填 | 未声明 |
| `diagnostics` | `{"type":"array","items":{"$ref":"#/components/schemas/TagSqlDiagnostic"}}`<br>模型：[TagSqlDiagnostic](../models/T.md#schema-TagSqlDiagnostic) | 未列为必填 | 未声明 |
| `publishHint` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "stepId": {
      "type": "integer",
      "format": "int64"
    },
    "versionId": {
      "type": "integer",
      "format": "int64"
    },
    "versionNo": {
      "type": "integer",
      "format": "int32"
    },
    "sqlText": {
      "type": "string"
    },
    "sqlHash": {
      "type": "string"
    },
    "historyMatchesStep": {
      "type": "boolean"
    },
    "selectedTarget": {
      "type": "string"
    },
    "selectedTargetOperator": {
      "type": "string"
    },
    "selectedTargetTime": {
      "type": "string",
      "format": "date-time"
    },
    "analysisRequestId": {
      "type": "string"
    },
    "analysisOperator": {
      "type": "string"
    },
    "analyzedAt": {
      "type": "string",
      "format": "date-time"
    },
    "analysisStatus": {
      "type": "string"
    },
    "candidateTargets": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TargetTableCandidate"
      }
    },
    "flags": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagSqlFlagView"
      }
    },
    "diagnostics": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagSqlDiagnostic"
      }
    },
    "publishHint": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagSqlDiagnostic"></a>
## TagSqlDiagnostic

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `severity` | `{"type":"string","enum":["WARNING","ERROR"]}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startLine` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `endLine` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "severity": {
      "type": "string",
      "enum": [
        "WARNING",
        "ERROR"
      ]
    },
    "message": {
      "type": "string"
    },
    "startLine": {
      "type": "integer",
      "format": "int32"
    },
    "endLine": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-TagSqlFlagView"></a>
## TagSqlFlagView

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ordinal` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `runtimeParameterDependent` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `multipleAssignmentBranches` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"array","items":{"$ref":"#/components/schemas/TagSqlLocation"}}`<br>模型：[TagSqlLocation](../models/T.md#schema-TagSqlLocation) | 未列为必填 | 未声明 |
| `tagName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mappingStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnName": {
      "type": "string"
    },
    "ordinal": {
      "type": "integer",
      "format": "int32"
    },
    "runtimeParameterDependent": {
      "type": "boolean"
    },
    "multipleAssignmentBranches": {
      "type": "boolean"
    },
    "locations": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagSqlLocation"
      }
    },
    "tagName": {
      "type": "string"
    },
    "mappingStatus": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagSqlLocation"></a>
## TagSqlLocation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `type` | `{"type":"string","enum":["ACTUAL_CALCULATION","INTERMEDIATE_WRITE","FIELD_TRANSFER","FINAL_WRITE","FUNCTION_CALL"]}` | 未列为必填 | 未声明 |
| `startLine` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `endLine` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "type": {
      "type": "string",
      "enum": [
        "ACTUAL_CALCULATION",
        "INTERMEDIATE_WRITE",
        "FIELD_TRANSFER",
        "FINAL_WRITE",
        "FUNCTION_CALL"
      ]
    },
    "startLine": {
      "type": "integer",
      "format": "int32"
    },
    "endLine": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-TagSqlSaveRequest"></a>
## TagSqlSaveRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `versionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `changeDescription` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `saveRequestId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "versionId": {
      "type": "integer",
      "format": "int64"
    },
    "versionNo": {
      "type": "integer",
      "format": "int32"
    },
    "sqlHash": {
      "type": "string"
    },
    "sqlText": {
      "type": "string"
    },
    "changeDescription": {
      "type": "string"
    },
    "saveRequestId": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagSqlTargetRequest"></a>
## TagSqlTargetRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `versionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisRequestId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTarget` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "versionId": {
      "type": "integer",
      "format": "int64"
    },
    "sqlHash": {
      "type": "string"
    },
    "analysisRequestId": {
      "type": "string"
    },
    "selectedTarget": {
      "type": "string"
    }
  }
}
```


<a id="schema-TagSqlVersionDetail"></a>
## TagSqlVersionDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `versionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dialect` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTarget` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTargetOperator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTargetTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `changeDescription` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `sqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisRequestId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisOperator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `candidateTargets` | `{"type":"array","items":{"$ref":"#/components/schemas/TargetTableCandidate"}}`<br>模型：[TargetTableCandidate](../models/T.md#schema-TargetTableCandidate) | 未列为必填 | 未声明 |
| `flags` | `{"type":"array","items":{"$ref":"#/components/schemas/TagSqlFlagView"}}`<br>模型：[TagSqlFlagView](../models/T.md#schema-TagSqlFlagView) | 未列为必填 | 未声明 |
| `diagnostics` | `{"type":"array","items":{"$ref":"#/components/schemas/TagSqlDiagnostic"}}`<br>模型：[TagSqlDiagnostic](../models/T.md#schema-TagSqlDiagnostic) | 未列为必填 | 未声明 |
| `analyzedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "versionId": {
      "type": "integer",
      "format": "int64"
    },
    "versionNo": {
      "type": "integer",
      "format": "int32"
    },
    "sqlHash": {
      "type": "string"
    },
    "dialect": {
      "type": "string"
    },
    "selectedTarget": {
      "type": "string"
    },
    "selectedTargetOperator": {
      "type": "string"
    },
    "selectedTargetTime": {
      "type": "string",
      "format": "date-time"
    },
    "changeDescription": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "sqlText": {
      "type": "string"
    },
    "analysisStatus": {
      "type": "string"
    },
    "analysisRequestId": {
      "type": "string"
    },
    "analysisOperator": {
      "type": "string"
    },
    "candidateTargets": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TargetTableCandidate"
      }
    },
    "flags": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagSqlFlagView"
      }
    },
    "diagnostics": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagSqlDiagnostic"
      }
    },
    "analyzedAt": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-TagSqlVersionSummary"></a>
## TagSqlVersionSummary

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `versionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dialect` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTarget` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTargetOperator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTargetTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `changeDescription` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "versionId": {
      "type": "integer",
      "format": "int64"
    },
    "versionNo": {
      "type": "integer",
      "format": "int32"
    },
    "sqlHash": {
      "type": "string"
    },
    "dialect": {
      "type": "string"
    },
    "selectedTarget": {
      "type": "string"
    },
    "selectedTargetOperator": {
      "type": "string"
    },
    "selectedTargetTime": {
      "type": "string",
      "format": "date-time"
    },
    "changeDescription": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-TargetTableCandidate"></a>
## TargetTableCandidate

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `schemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `qualifiedName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statementIndex` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `startLine` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `endLine` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "schemaName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "qualifiedName": {
      "type": "string"
    },
    "statementIndex": {
      "type": "integer",
      "format": "int32"
    },
    "startLine": {
      "type": "integer",
      "format": "int32"
    },
    "endLine": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-TaskCheckResultDto"></a>
## TaskCheckResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["PENDING","RUNNING","PASSED","FAILED","CANCELLED","SKIPPED"]}` | 未列为必填 | 未声明 |
| `checkType` | `{"type":"string","enum":["RUNTIME","STRUCTURE_ONLY"]}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logRef` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "taskName": {
      "type": "string"
    },
    "status": {
      "type": "string",
      "enum": [
        "PENDING",
        "RUNNING",
        "PASSED",
        "FAILED",
        "CANCELLED",
        "SKIPPED"
      ]
    },
    "checkType": {
      "type": "string",
      "enum": [
        "RUNTIME",
        "STRUCTURE_ONLY"
      ]
    },
    "message": {
      "type": "string"
    },
    "logRef": {
      "type": "string"
    },
    "taskInstanceId": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-TaskDataxDto"></a>
## TaskDataxDto

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/TaskDetail"
    },
    {
      "type": "object",
      "properties": {
        "taskDatax": {
          "$ref": "#/components/schemas/EtlTaskDatax"
        },
        "preSql": {
          "type": "array",
          "items": {
            "$ref": "#/components/schemas/EtlTaskAttribute"
          }
        },
        "preSqls": {
          "type": "string"
        },
        "postSql": {
          "type": "array",
          "items": {
            "$ref": "#/components/schemas/EtlTaskAttribute"
          }
        },
        "postSqls": {
          "type": "string"
        }
      }
    }
  ]
}
```


<a id="schema-TaskDefinition"></a>
## TaskDefinition

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `version` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskParamList` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `taskParamMap` | `{"type":"object","additionalProperties":{"type":"string"}}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `isCache` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `taskPriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `failRetryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failRetryInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `timeoutFlag` | `{"type":"string","enum":["CLOSE","OPEN"]}` | 未列为必填 | 未声明 |
| `timeoutNotifyStrategy` | `{"type":"string","enum":["WARN","FAILED","WARNFAILED"]}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `delayTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `resourceIds` | `{"type":"string","deprecated":true}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `modifyBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `cpuQuota` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `memoryMax` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dependence` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "version": {
      "type": "integer",
      "format": "int32"
    },
    "description": {
      "type": "string"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "userId": {
      "type": "integer",
      "format": "int64"
    },
    "taskType": {
      "type": "string"
    },
    "taskParams": {
      "type": "string"
    },
    "taskParamList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "taskParamMap": {
      "type": "object",
      "additionalProperties": {
        "type": "string"
      }
    },
    "flag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "isCache": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "taskPriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "userName": {
      "type": "string"
    },
    "projectName": {
      "type": "string"
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "failRetryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "failRetryInterval": {
      "type": "integer",
      "format": "int32"
    },
    "timeoutFlag": {
      "type": "string",
      "enum": [
        "CLOSE",
        "OPEN"
      ]
    },
    "timeoutNotifyStrategy": {
      "type": "string",
      "enum": [
        "WARN",
        "FAILED",
        "WARNFAILED"
      ]
    },
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "delayTime": {
      "type": "integer",
      "format": "int32"
    },
    "resourceIds": {
      "type": "string",
      "deprecated": true
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "modifyBy": {
      "type": "string"
    },
    "taskGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "taskGroupPriority": {
      "type": "integer",
      "format": "int32"
    },
    "cpuQuota": {
      "type": "integer",
      "format": "int32"
    },
    "memoryMax": {
      "type": "integer",
      "format": "int32"
    },
    "taskExecuteType": {
      "type": "string",
      "enum": [
        "BATCH",
        "STREAM",
        "EXECUTE_ONCE"
      ]
    },
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "etlTaskId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "dependence": {
      "type": "string"
    }
  }
}
```


<a id="schema-TaskDefinitionDto"></a>
## TaskDefinitionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `version` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskParamList` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `taskParamMap` | `{"type":"object","additionalProperties":{"type":"string"}}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `isCache` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `taskPriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `failRetryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failRetryInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `timeoutFlag` | `{"type":"string","enum":["CLOSE","OPEN"]}` | 未列为必填 | 未声明 |
| `timeoutNotifyStrategy` | `{"type":"string","enum":["WARN","FAILED","WARNFAILED"]}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `delayTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `resourceIds` | `{"type":"string","deprecated":true}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `modifyBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `cpuQuota` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `memoryMax` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskInstance` | `{"$ref":"#/components/schemas/TaskInstance"}`<br>模型：[TaskInstance](../models/T.md#schema-TaskInstance) | 未列为必填 | 未声明 |
| `dependence` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "version": {
      "type": "integer",
      "format": "int32"
    },
    "description": {
      "type": "string"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "userId": {
      "type": "integer",
      "format": "int64"
    },
    "taskType": {
      "type": "string"
    },
    "taskParams": {
      "type": "string"
    },
    "taskParamList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "taskParamMap": {
      "type": "object",
      "additionalProperties": {
        "type": "string"
      }
    },
    "flag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "isCache": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "taskPriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "userName": {
      "type": "string"
    },
    "projectName": {
      "type": "string"
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "failRetryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "failRetryInterval": {
      "type": "integer",
      "format": "int32"
    },
    "timeoutFlag": {
      "type": "string",
      "enum": [
        "CLOSE",
        "OPEN"
      ]
    },
    "timeoutNotifyStrategy": {
      "type": "string",
      "enum": [
        "WARN",
        "FAILED",
        "WARNFAILED"
      ]
    },
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "delayTime": {
      "type": "integer",
      "format": "int32"
    },
    "resourceIds": {
      "type": "string",
      "deprecated": true
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "modifyBy": {
      "type": "string"
    },
    "taskGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "taskGroupPriority": {
      "type": "integer",
      "format": "int32"
    },
    "cpuQuota": {
      "type": "integer",
      "format": "int32"
    },
    "memoryMax": {
      "type": "integer",
      "format": "int32"
    },
    "taskExecuteType": {
      "type": "string",
      "enum": [
        "BATCH",
        "STREAM",
        "EXECUTE_ONCE"
      ]
    },
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "etlTaskId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "taskInstance": {
      "$ref": "#/components/schemas/TaskInstance"
    },
    "dependence": {
      "type": "string"
    }
  }
}
```


<a id="schema-TaskDetail"></a>
## TaskDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `schemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `isPublished` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `useJson` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `qualityRule` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableNameLike` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operateType` | `{"type":"string","enum":["NONE","ADD","EDIT","DELETE"]}` | 未列为必填 | 未声明 |
| `topicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleTasks` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlScheduleTask"}}`<br>模型：[EtlScheduleTask](../models/E.md#schema-EtlScheduleTask) | 未列为必填 | 未声明 |
| `executionMode` | `{"type":"string","enum":["STREAMING","BATCH","MANUAL"]}` | 未列为必填 | 未声明 |
| `whereString` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceSchemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |
| `isReplaceTgt` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isReplaceSrc` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `scheduleState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string","enum":["DF","SHELL","REMOTESHELL","SQL","DATAX","PROCEDURE","EnteringLake","MovingInventory","HTTP"]}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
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
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskName": {
      "type": "string"
    },
    "tableId": {
      "type": "integer",
      "format": "int64"
    },
    "tableName": {
      "type": "string"
    },
    "schemaName": {
      "type": "string"
    },
    "tableComment": {
      "type": "string"
    },
    "sourceDatasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "targetDatasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "taskDetail": {
      "type": "string"
    },
    "releaseState": {
      "type": "string",
      "enum": [
        "OFFLINE",
        "ONLINE",
        "GOINGOFFLINE"
      ]
    },
    "isPublished": {
      "type": "integer",
      "format": "int32"
    },
    "useJson": {
      "type": "integer",
      "format": "int32"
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
    },
    "qualityRule": {
      "type": "integer",
      "format": "int32"
    },
    "tableNameLike": {
      "type": "string"
    },
    "modelName": {
      "type": "string"
    },
    "operateType": {
      "type": "string",
      "enum": [
        "NONE",
        "ADD",
        "EDIT",
        "DELETE"
      ]
    },
    "topicId": {
      "type": "integer",
      "format": "int64"
    },
    "productId": {
      "type": "integer",
      "format": "int64"
    },
    "scheduleTasks": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlScheduleTask"
      }
    },
    "executionMode": {
      "type": "string",
      "enum": [
        "STREAMING",
        "BATCH",
        "MANUAL"
      ]
    },
    "whereString": {
      "type": "string"
    },
    "workerGroup": {
      "type": "string"
    },
    "sourceSchemaName": {
      "type": "string"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    },
    "isReplaceTgt": {
      "type": "integer",
      "format": "int32"
    },
    "isReplaceSrc": {
      "type": "integer",
      "format": "int32"
    },
    "scheduleState": {
      "type": "integer",
      "format": "int32"
    },
    "taskType": {
      "type": "string",
      "enum": [
        "DF",
        "SHELL",
        "REMOTESHELL",
        "SQL",
        "DATAX",
        "PROCEDURE",
        "EnteringLake",
        "MovingInventory",
        "HTTP"
      ]
    },
    "type": {
      "type": "string"
    }
  },
  "discriminator": {
    "propertyName": "type"
  }
}
```


<a id="schema-TaskDfDto"></a>
## TaskDfDto

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/TaskDetail"
    },
    {
      "type": "object",
      "properties": {
        "conversionMode": {
          "type": "string",
          "writeOnly": true
        },
        "conversionReportVersion": {
          "type": "integer",
          "format": "int32"
        },
        "conversionReport": {
          "$ref": "#/components/schemas/ConversionReport"
        },
        "stepList": {
          "type": "array",
          "items": {
            "$ref": "#/components/schemas/TaskStepDto"
          }
        },
        "hopList": {
          "type": "array",
          "items": {
            "$ref": "#/components/schemas/EtlTaskStepHop"
          }
        }
      }
    }
  ]
}
```


<a id="schema-TaskGroup"></a>
## TaskGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `useSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "description": {
      "type": "string"
    },
    "groupSize": {
      "type": "integer",
      "format": "int32"
    },
    "useSize": {
      "type": "integer",
      "format": "int32"
    },
    "userId": {
      "type": "integer",
      "format": "int64"
    },
    "status": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-TaskGroupDto"></a>
## TaskGroupDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `useSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "description": {
      "type": "string"
    },
    "groupSize": {
      "type": "integer",
      "format": "int32"
    },
    "useSize": {
      "type": "integer",
      "format": "int32"
    },
    "userId": {
      "type": "integer",
      "format": "int64"
    },
    "status": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```


<a id="schema-TaskInstance"></a>
## TaskInstance

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processInstanceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `processDefinitionName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["TaskExecutionStatus{code=0, desc='submit success'}","TaskExecutionStatus{code=1, desc='running'}","TaskExecutionStatus{code=3, desc='pause'}","TaskExecutionStatus{code=5, desc='stop'}","TaskExecutionStatus{code=6, desc='failure'}","TaskExecutionStatus{code=7, desc='success'}","TaskExecutionStatus{code=8, desc='need fault tolerance'}","TaskExecutionStatus{code=9, desc='kill'}","TaskExecutionStatus{code=12, desc='delay execution'}","TaskExecutionStatus{code=13, desc='forced success'}","TaskExecutionStatus{code=17, desc='dispatch'}","TaskExecutionStatus{code=16, desc='dispatch failure'}"]}` | 未列为必填 | 未声明 |
| `firstSubmitTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `submitTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `masterHost` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executePath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logPath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `retryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `alertFlag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `processInstance` | `{"$ref":"#/components/schemas/ProcessInstance"}`<br>模型：[ProcessInstance](../models/P.md#schema-ProcessInstance) | 未列为必填 | 未声明 |
| `processDefine` | `{"$ref":"#/components/schemas/ProcessDefinition"}`<br>模型：[ProcessDefinition](../models/P.md#schema-ProcessDefinition) | 未列为必填 | 未声明 |
| `taskDefine` | `{"$ref":"#/components/schemas/TaskDefinition"}`<br>模型：[TaskDefinition](../models/T.md#schema-TaskDefinition) | 未列为必填 | 未声明 |
| `pid` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `appLink` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `isCache` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `cacheKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependency` | `{"$ref":"#/components/schemas/DependentParameters"}`<br>模型：[DependentParameters](../models/D.md#schema-DependentParameters) | 未列为必填 | 未声明 |
| `conditionsParameters` | `{"$ref":"#/components/schemas/ConditionsParameters"}`<br>模型：[ConditionsParameters](../models/C.md#schema-ConditionsParameters) | 未列为必填 | 未声明 |
| `switchDependency` | `{"$ref":"#/components/schemas/SwitchParameters"}`<br>模型：[SwitchParameters](../models/S.md#schema-SwitchParameters) | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `maxRetryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `retryInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `dependentResult` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `environmentConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `delayTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `cpuQuota` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `memoryMax` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `subPorcessInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `testFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `subProcess` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `conditionResult` | `{"$ref":"#/components/schemas/ConditionResult"}`<br>模型：[ConditionResult](../models/C.md#schema-ConditionResult) | 未列为必填 | 未声明 |
| `taskComplete` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dependTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `conditionsTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `switchTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `blockingTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `firstRun` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dynamic` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "taskType": {
      "type": "string"
    },
    "processInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "processInstanceName": {
      "type": "string"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "taskCode": {
      "type": "string"
    },
    "taskDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "processDefinitionName": {
      "type": "string"
    },
    "taskGroupPriority": {
      "type": "integer",
      "format": "int32"
    },
    "state": {
      "type": "string",
      "enum": [
        "TaskExecutionStatus{code=0, desc='submit success'}",
        "TaskExecutionStatus{code=1, desc='running'}",
        "TaskExecutionStatus{code=3, desc='pause'}",
        "TaskExecutionStatus{code=5, desc='stop'}",
        "TaskExecutionStatus{code=6, desc='failure'}",
        "TaskExecutionStatus{code=7, desc='success'}",
        "TaskExecutionStatus{code=8, desc='need fault tolerance'}",
        "TaskExecutionStatus{code=9, desc='kill'}",
        "TaskExecutionStatus{code=12, desc='delay execution'}",
        "TaskExecutionStatus{code=13, desc='forced success'}",
        "TaskExecutionStatus{code=17, desc='dispatch'}",
        "TaskExecutionStatus{code=16, desc='dispatch failure'}"
      ]
    },
    "firstSubmitTime": {
      "type": "string",
      "format": "date-time"
    },
    "submitTime": {
      "type": "string",
      "format": "date-time"
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "host": {
      "type": "string"
    },
    "masterHost": {
      "type": "string"
    },
    "executePath": {
      "type": "string"
    },
    "logPath": {
      "type": "string"
    },
    "retryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "alertFlag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "processInstance": {
      "$ref": "#/components/schemas/ProcessInstance"
    },
    "processDefine": {
      "$ref": "#/components/schemas/ProcessDefinition"
    },
    "taskDefine": {
      "$ref": "#/components/schemas/TaskDefinition"
    },
    "pid": {
      "type": "integer",
      "format": "int32"
    },
    "appLink": {
      "type": "string"
    },
    "flag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "isCache": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "cacheKey": {
      "type": "string"
    },
    "dependency": {
      "$ref": "#/components/schemas/DependentParameters"
    },
    "conditionsParameters": {
      "$ref": "#/components/schemas/ConditionsParameters"
    },
    "switchDependency": {
      "$ref": "#/components/schemas/SwitchParameters"
    },
    "duration": {
      "type": "string"
    },
    "maxRetryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "retryInterval": {
      "type": "integer",
      "format": "int32"
    },
    "taskInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "processInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "dependentResult": {
      "type": "string"
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "environmentConfig": {
      "type": "string"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "varPool": {
      "type": "string"
    },
    "executorName": {
      "type": "string"
    },
    "delayTime": {
      "type": "integer",
      "format": "int32"
    },
    "taskParams": {
      "type": "string"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "taskGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "cpuQuota": {
      "type": "integer",
      "format": "int32"
    },
    "memoryMax": {
      "type": "integer",
      "format": "int32"
    },
    "taskExecuteType": {
      "type": "string",
      "enum": [
        "BATCH",
        "STREAM",
        "EXECUTE_ONCE"
      ]
    },
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "etlTaskId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "orgName": {
      "type": "string"
    },
    "shareOrgIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "shareOrgNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "subPorcessInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "testFlag": {
      "type": "integer",
      "format": "int32"
    },
    "subProcess": {
      "type": "boolean"
    },
    "conditionResult": {
      "$ref": "#/components/schemas/ConditionResult"
    },
    "taskComplete": {
      "type": "boolean"
    },
    "dependTask": {
      "type": "boolean"
    },
    "conditionsTask": {
      "type": "boolean"
    },
    "switchTask": {
      "type": "boolean"
    },
    "blockingTask": {
      "type": "boolean"
    },
    "firstRun": {
      "type": "boolean"
    },
    "dynamic": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-TaskInstanceExecuteDto"></a>
## TaskInstanceExecuteDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `processInstanceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["TaskExecutionStatus{code=0, desc='submit success'}","TaskExecutionStatus{code=1, desc='running'}","TaskExecutionStatus{code=3, desc='pause'}","TaskExecutionStatus{code=5, desc='stop'}","TaskExecutionStatus{code=6, desc='failure'}","TaskExecutionStatus{code=7, desc='success'}","TaskExecutionStatus{code=8, desc='need fault tolerance'}","TaskExecutionStatus{code=9, desc='kill'}","TaskExecutionStatus{code=12, desc='delay execution'}","TaskExecutionStatus{code=13, desc='forced success'}","TaskExecutionStatus{code=17, desc='dispatch'}","TaskExecutionStatus{code=16, desc='dispatch failure'}"]}` | 未列为必填 | 未声明 |
| `firstSubmitTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `submitTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executePath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logPath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `retryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `alertFlag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `pid` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `appLink` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `maxRetryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `retryInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `environmentConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `resources` | `{"type":"object","additionalProperties":{"type":"string"}}` | 未列为必填 | 未声明 |
| `delayTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `cpuQuota` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `memoryMax` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "taskType": {
      "type": "string"
    },
    "processInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "taskCode": {
      "type": "string"
    },
    "taskDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "processInstanceName": {
      "type": "string"
    },
    "taskGroupPriority": {
      "type": "integer",
      "format": "int32"
    },
    "state": {
      "type": "string",
      "enum": [
        "TaskExecutionStatus{code=0, desc='submit success'}",
        "TaskExecutionStatus{code=1, desc='running'}",
        "TaskExecutionStatus{code=3, desc='pause'}",
        "TaskExecutionStatus{code=5, desc='stop'}",
        "TaskExecutionStatus{code=6, desc='failure'}",
        "TaskExecutionStatus{code=7, desc='success'}",
        "TaskExecutionStatus{code=8, desc='need fault tolerance'}",
        "TaskExecutionStatus{code=9, desc='kill'}",
        "TaskExecutionStatus{code=12, desc='delay execution'}",
        "TaskExecutionStatus{code=13, desc='forced success'}",
        "TaskExecutionStatus{code=17, desc='dispatch'}",
        "TaskExecutionStatus{code=16, desc='dispatch failure'}"
      ]
    },
    "firstSubmitTime": {
      "type": "string",
      "format": "date-time"
    },
    "submitTime": {
      "type": "string",
      "format": "date-time"
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "host": {
      "type": "string"
    },
    "executePath": {
      "type": "string"
    },
    "logPath": {
      "type": "string"
    },
    "retryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "alertFlag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "pid": {
      "type": "integer",
      "format": "int32"
    },
    "appLink": {
      "type": "string"
    },
    "flag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "duration": {
      "type": "string"
    },
    "maxRetryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "retryInterval": {
      "type": "integer",
      "format": "int32"
    },
    "taskInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "processInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "environmentConfig": {
      "type": "string"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "varPool": {
      "type": "string"
    },
    "executorName": {
      "type": "string"
    },
    "resources": {
      "type": "object",
      "additionalProperties": {
        "type": "string"
      }
    },
    "delayTime": {
      "type": "integer",
      "format": "int32"
    },
    "taskParams": {
      "type": "string"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "taskGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "cpuQuota": {
      "type": "integer",
      "format": "int32"
    },
    "memoryMax": {
      "type": "integer",
      "format": "int32"
    },
    "taskExecuteType": {
      "type": "string",
      "enum": [
        "BATCH",
        "STREAM",
        "EXECUTE_ONCE"
      ]
    }
  }
}
```


<a id="schema-TaskInstanceVo"></a>
## TaskInstanceVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processInstanceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `processDefinitionName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["TaskExecutionStatus{code=0, desc='submit success'}","TaskExecutionStatus{code=1, desc='running'}","TaskExecutionStatus{code=3, desc='pause'}","TaskExecutionStatus{code=5, desc='stop'}","TaskExecutionStatus{code=6, desc='failure'}","TaskExecutionStatus{code=7, desc='success'}","TaskExecutionStatus{code=8, desc='need fault tolerance'}","TaskExecutionStatus{code=9, desc='kill'}","TaskExecutionStatus{code=12, desc='delay execution'}","TaskExecutionStatus{code=13, desc='forced success'}","TaskExecutionStatus{code=17, desc='dispatch'}","TaskExecutionStatus{code=16, desc='dispatch failure'}"]}` | 未列为必填 | 未声明 |
| `firstSubmitTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `submitTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `masterHost` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executePath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logPath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `retryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `alertFlag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `processInstance` | `{"$ref":"#/components/schemas/ProcessInstance"}`<br>模型：[ProcessInstance](../models/P.md#schema-ProcessInstance) | 未列为必填 | 未声明 |
| `processDefine` | `{"$ref":"#/components/schemas/ProcessDefinition"}`<br>模型：[ProcessDefinition](../models/P.md#schema-ProcessDefinition) | 未列为必填 | 未声明 |
| `taskDefine` | `{"$ref":"#/components/schemas/TaskDefinition"}`<br>模型：[TaskDefinition](../models/T.md#schema-TaskDefinition) | 未列为必填 | 未声明 |
| `pid` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `appLink` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `isCache` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `cacheKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependency` | `{"$ref":"#/components/schemas/DependentParameters"}`<br>模型：[DependentParameters](../models/D.md#schema-DependentParameters) | 未列为必填 | 未声明 |
| `conditionsParameters` | `{"$ref":"#/components/schemas/ConditionsParameters"}`<br>模型：[ConditionsParameters](../models/C.md#schema-ConditionsParameters) | 未列为必填 | 未声明 |
| `switchDependency` | `{"$ref":"#/components/schemas/SwitchParameters"}`<br>模型：[SwitchParameters](../models/S.md#schema-SwitchParameters) | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `maxRetryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `retryInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `dependentResult` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `environmentConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `delayTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `cpuQuota` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `memoryMax` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `subPorcessInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `testFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `childs` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskInstance"}}`<br>模型：[TaskInstance](../models/T.md#schema-TaskInstance) | 未列为必填 | 未声明 |
| `subProcess` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `conditionResult` | `{"$ref":"#/components/schemas/ConditionResult"}`<br>模型：[ConditionResult](../models/C.md#schema-ConditionResult) | 未列为必填 | 未声明 |
| `taskComplete` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dependTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `conditionsTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `switchTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `blockingTask` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `firstRun` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dynamic` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "taskType": {
      "type": "string"
    },
    "processInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "processInstanceName": {
      "type": "string"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "taskCode": {
      "type": "string"
    },
    "taskDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "processDefinitionName": {
      "type": "string"
    },
    "taskGroupPriority": {
      "type": "integer",
      "format": "int32"
    },
    "state": {
      "type": "string",
      "enum": [
        "TaskExecutionStatus{code=0, desc='submit success'}",
        "TaskExecutionStatus{code=1, desc='running'}",
        "TaskExecutionStatus{code=3, desc='pause'}",
        "TaskExecutionStatus{code=5, desc='stop'}",
        "TaskExecutionStatus{code=6, desc='failure'}",
        "TaskExecutionStatus{code=7, desc='success'}",
        "TaskExecutionStatus{code=8, desc='need fault tolerance'}",
        "TaskExecutionStatus{code=9, desc='kill'}",
        "TaskExecutionStatus{code=12, desc='delay execution'}",
        "TaskExecutionStatus{code=13, desc='forced success'}",
        "TaskExecutionStatus{code=17, desc='dispatch'}",
        "TaskExecutionStatus{code=16, desc='dispatch failure'}"
      ]
    },
    "firstSubmitTime": {
      "type": "string",
      "format": "date-time"
    },
    "submitTime": {
      "type": "string",
      "format": "date-time"
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "host": {
      "type": "string"
    },
    "masterHost": {
      "type": "string"
    },
    "executePath": {
      "type": "string"
    },
    "logPath": {
      "type": "string"
    },
    "retryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "alertFlag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "processInstance": {
      "$ref": "#/components/schemas/ProcessInstance"
    },
    "processDefine": {
      "$ref": "#/components/schemas/ProcessDefinition"
    },
    "taskDefine": {
      "$ref": "#/components/schemas/TaskDefinition"
    },
    "pid": {
      "type": "integer",
      "format": "int32"
    },
    "appLink": {
      "type": "string"
    },
    "flag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "isCache": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "cacheKey": {
      "type": "string"
    },
    "dependency": {
      "$ref": "#/components/schemas/DependentParameters"
    },
    "conditionsParameters": {
      "$ref": "#/components/schemas/ConditionsParameters"
    },
    "switchDependency": {
      "$ref": "#/components/schemas/SwitchParameters"
    },
    "duration": {
      "type": "string"
    },
    "maxRetryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "retryInterval": {
      "type": "integer",
      "format": "int32"
    },
    "taskInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "processInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "dependentResult": {
      "type": "string"
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "environmentConfig": {
      "type": "string"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "varPool": {
      "type": "string"
    },
    "executorName": {
      "type": "string"
    },
    "delayTime": {
      "type": "integer",
      "format": "int32"
    },
    "taskParams": {
      "type": "string"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "taskGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "cpuQuota": {
      "type": "integer",
      "format": "int32"
    },
    "memoryMax": {
      "type": "integer",
      "format": "int32"
    },
    "taskExecuteType": {
      "type": "string",
      "enum": [
        "BATCH",
        "STREAM",
        "EXECUTE_ONCE"
      ]
    },
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "etlTaskId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "orgName": {
      "type": "string"
    },
    "shareOrgIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "shareOrgNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "subPorcessInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "testFlag": {
      "type": "integer",
      "format": "int32"
    },
    "childs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskInstance"
      }
    },
    "subProcess": {
      "type": "boolean"
    },
    "conditionResult": {
      "$ref": "#/components/schemas/ConditionResult"
    },
    "taskComplete": {
      "type": "boolean"
    },
    "dependTask": {
      "type": "boolean"
    },
    "conditionsTask": {
      "type": "boolean"
    },
    "switchTask": {
      "type": "boolean"
    },
    "blockingTask": {
      "type": "boolean"
    },
    "firstRun": {
      "type": "boolean"
    },
    "dynamic": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-TaskLoadItemDto"></a>
## TaskLoadItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selected` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "taskName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "selected": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-TaskMappingDto"></a>
## TaskMappingDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `stepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPrimarykey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `lockType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sourceType` | `{"type":"string","enum":["\"field\"","\"fun\""]}` | 未列为必填 | 未声明 |
| `sourceStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceColumnAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceColumnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceColumnPrecision` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sourceColumnScale` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isCheck` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `targetColumnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetColumnPrecision` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `targetColumnScale` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `notNull` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `typeMismatch` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `lengthMismatch` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `notnullMismatch` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `primaryKeyMismatch` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `compareDetails` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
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
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "stepId": {
      "type": "integer",
      "format": "int64"
    },
    "targetTableId": {
      "type": "integer",
      "format": "int64"
    },
    "targetColumnName": {
      "type": "string"
    },
    "isPrimarykey": {
      "type": "integer",
      "format": "int32"
    },
    "lockType": {
      "type": "integer",
      "format": "int32"
    },
    "sourceType": {
      "type": "string",
      "enum": [
        "\"field\"",
        "\"fun\""
      ]
    },
    "sourceStepId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceTableId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceColumnName": {
      "type": "string"
    },
    "sourceColumnAlias": {
      "type": "string"
    },
    "sourceColumnType": {
      "type": "string"
    },
    "sourceColumnPrecision": {
      "type": "integer",
      "format": "int32"
    },
    "sourceColumnScale": {
      "type": "integer",
      "format": "int32"
    },
    "isCheck": {
      "type": "integer",
      "format": "int32"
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
    "targetColumnType": {
      "type": "string"
    },
    "targetColumnPrecision": {
      "type": "integer",
      "format": "int32"
    },
    "targetColumnScale": {
      "type": "integer",
      "format": "int32"
    },
    "notNull": {
      "type": "integer",
      "format": "int32"
    },
    "typeMismatch": {
      "type": "integer",
      "format": "int32"
    },
    "lengthMismatch": {
      "type": "integer",
      "format": "int32"
    },
    "notnullMismatch": {
      "type": "integer",
      "format": "int32"
    },
    "primaryKeyMismatch": {
      "type": "integer",
      "format": "int32"
    },
    "compareDetails": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-TaskProcedureDto"></a>
## TaskProcedureDto

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/TaskDetail"
    },
    {
      "type": "object",
      "properties": {
        "variables": {
          "type": "array",
          "items": {
            "type": "object",
            "additionalProperties": {
              "type": "object"
            }
          }
        }
      }
    }
  ]
}
```


<a id="schema-TaskShellDto"></a>
## TaskShellDto

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/TaskDetail"
    },
    {
      "type": "object",
      "properties": {
        "taskShell": {
          "$ref": "#/components/schemas/EtlTaskShell"
        }
      }
    }
  ]
}
```


<a id="schema-TaskSqlDto"></a>
## TaskSqlDto

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/TaskDetail"
    },
    {
      "type": "object",
      "properties": {
        "taskSql": {
          "$ref": "#/components/schemas/EtlTaskSql"
        },
        "preSql": {
          "type": "array",
          "items": {
            "$ref": "#/components/schemas/EtlTaskAttribute"
          }
        },
        "preSqls": {
          "type": "string"
        },
        "postSql": {
          "type": "array",
          "items": {
            "$ref": "#/components/schemas/EtlTaskAttribute"
          }
        },
        "postSqls": {
          "type": "string"
        },
        "variables": {
          "type": "array",
          "items": {
            "type": "object",
            "additionalProperties": {
              "type": "object"
            }
          }
        }
      }
    }
  ]
}
```


<a id="schema-TaskStepDto"></a>
## TaskStepDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `stepName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stepCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stepType` | `{"type":"string","enum":["\"TableInput\"","\"TableOutput\"","\"TableJoin\"","\"Messages\"","\"SqlInput\"","\"KafaInputs\"","\"EsOutput\"","\"ExecuteScript\"","\"TableMigrate\"","\"EnteringLake\"","\"NlpInput\"","\"MovingInventory\"","\"FlinkRegister\"","\"FlinkScript\"","\"FlinkSql\""]}` | 未列为必填 | 未声明 |
| `sourceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operateType` | `{"type":"string","enum":["merge","update"]}` | 未列为必填 | 未声明 |
| `catalogType` | `{"type":"string","enum":["SOURCE","SINK"]}` | 未列为必填 | 未声明 |
| `boundType` | `{"type":"string","enum":["BIGINT","TIMESTAMP","UNKNOWN"]}` | 未列为必填 | 未声明 |
| `datasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `schemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logicTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dictColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `whereString` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nestedSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `eventTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlScript` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `templateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parseNode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceNodeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `kafkaTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `lookup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `title` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isAll` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isMain` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `nlpJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetDbName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `attributes` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskStepAttribute"}}`<br>模型：[EtlTaskStepAttribute](../models/E.md#schema-EtlTaskStepAttribute) | 未列为必填 | 未声明 |
| `joins` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskStepJoin"}}`<br>模型：[EtlTaskStepJoin](../models/E.md#schema-EtlTaskStepJoin) | 未列为必填 | 未声明 |
| `mappings` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskMappingDto"}}`<br>模型：[TaskMappingDto](../models/T.md#schema-TaskMappingDto) | 未列为必填 | 未声明 |
| `table` | `{"$ref":"#/components/schemas/EtlTaskTable"}`<br>模型：[EtlTaskTable](../models/E.md#schema-EtlTaskTable) | 未列为必填 | 未声明 |
| `relatedTables` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskTableDto"}}`<br>模型：[TaskTableDto](../models/T.md#schema-TaskTableDto) | 未列为必填 | 未声明 |
| `columns` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskColumn"}}`<br>模型：[EtlTaskColumn](../models/E.md#schema-EtlTaskColumn) | 未列为必填 | 未声明 |
| `refreshTable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableInput` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `sqlInput` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `tableJoin` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `tableOutput` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `kafkaInput` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `flinkRegister` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `nlpInput` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `flinkScript` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `stepAttributeMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/EtlTaskStepAttribute"}}`<br>模型：[EtlTaskStepAttribute](../models/E.md#schema-EtlTaskStepAttribute) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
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
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "stepName": {
      "type": "string"
    },
    "stepCode": {
      "type": "string"
    },
    "stepType": {
      "type": "string",
      "enum": [
        "\"TableInput\"",
        "\"TableOutput\"",
        "\"TableJoin\"",
        "\"Messages\"",
        "\"SqlInput\"",
        "\"KafaInputs\"",
        "\"EsOutput\"",
        "\"ExecuteScript\"",
        "\"TableMigrate\"",
        "\"EnteringLake\"",
        "\"NlpInput\"",
        "\"MovingInventory\"",
        "\"FlinkRegister\"",
        "\"FlinkScript\"",
        "\"FlinkSql\""
      ]
    },
    "sourceType": {
      "type": "string"
    },
    "operateType": {
      "type": "string",
      "enum": [
        "merge",
        "update"
      ]
    },
    "catalogType": {
      "type": "string",
      "enum": [
        "SOURCE",
        "SINK"
      ]
    },
    "boundType": {
      "type": "string",
      "enum": [
        "BIGINT",
        "TIMESTAMP",
        "UNKNOWN"
      ]
    },
    "datasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "tableId": {
      "type": "integer",
      "format": "int64"
    },
    "schemaName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "logicTableName": {
      "type": "string"
    },
    "tableAlias": {
      "type": "string"
    },
    "dictColumn": {
      "type": "string"
    },
    "whereString": {
      "type": "string"
    },
    "nestedSql": {
      "type": "string"
    },
    "eventTime": {
      "type": "string"
    },
    "sqlScript": {
      "type": "string"
    },
    "templateKey": {
      "type": "string"
    },
    "topicName": {
      "type": "string"
    },
    "parseNode": {
      "type": "string"
    },
    "sourceNodeType": {
      "type": "string"
    },
    "kafkaTableId": {
      "type": "integer",
      "format": "int64"
    },
    "lookup": {
      "type": "string"
    },
    "title": {
      "type": "string"
    },
    "isAll": {
      "type": "integer",
      "format": "int32"
    },
    "isMain": {
      "type": "integer",
      "format": "int32"
    },
    "nlpJson": {
      "type": "string"
    },
    "targetDbName": {
      "type": "string"
    },
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "locations": {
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
    },
    "attributes": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskStepAttribute"
      }
    },
    "joins": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskStepJoin"
      }
    },
    "mappings": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskMappingDto"
      }
    },
    "table": {
      "$ref": "#/components/schemas/EtlTaskTable"
    },
    "relatedTables": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskTableDto"
      }
    },
    "columns": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskColumn"
      }
    },
    "refreshTable": {
      "type": "integer",
      "format": "int32"
    },
    "tableInput": {
      "type": "boolean"
    },
    "sqlInput": {
      "type": "boolean"
    },
    "tableJoin": {
      "type": "boolean"
    },
    "tableOutput": {
      "type": "boolean"
    },
    "kafkaInput": {
      "type": "boolean"
    },
    "flinkRegister": {
      "type": "boolean"
    },
    "nlpInput": {
      "type": "boolean"
    },
    "flinkScript": {
      "type": "boolean"
    },
    "stepAttributeMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/EtlTaskStepAttribute"
      }
    }
  }
}
```


<a id="schema-TaskTableDto"></a>
## TaskTableDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `table` | `{"$ref":"#/components/schemas/EtlTaskTable"}`<br>模型：[EtlTaskTable](../models/E.md#schema-EtlTaskTable) | 未列为必填 | 未声明 |
| `columns` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskColumn"}}`<br>模型：[EtlTaskColumn](../models/E.md#schema-EtlTaskColumn) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "table": {
      "$ref": "#/components/schemas/EtlTaskTable"
    },
    "columns": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskColumn"
      }
    }
  }
}
```


<a id="schema-Tenant"></a>
## Tenant

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queueId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `queueName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "tenantCode": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "queueId": {
      "type": "integer",
      "format": "int64"
    },
    "queueName": {
      "type": "string"
    },
    "queue": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-TenantDto"></a>
## TenantDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queueId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `queueName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "tenantCode": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "queueId": {
      "type": "integer",
      "format": "int64"
    },
    "queueName": {
      "type": "string"
    },
    "queue": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```


<a id="schema-ThreadBlockChain"></a>
## ThreadBlockChain

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chain` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `deadlock` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `headThread` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "chain": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "deadlock": {
      "type": "boolean"
    },
    "headThread": {
      "type": "string"
    }
  }
}
```


<a id="schema-ThreadPoolHealthResponse"></a>
## ThreadPoolHealthResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `summary` | `{"$ref":"#/components/schemas/Summary"}`<br>模型：[Summary](../models/S.md#schema-Summary) | 未列为必填 | 未声明 |
| `threadPools` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/ThreadPoolStatus"}}`<br>模型：[ThreadPoolStatus](../models/T.md#schema-ThreadPoolStatus) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "summary": {
      "$ref": "#/components/schemas/Summary"
    },
    "threadPools": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/ThreadPoolStatus"
      }
    }
  }
}
```


<a id="schema-ThreadPoolStatus"></a>
## ThreadPoolStatus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `coreSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `poolSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `largestPoolSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `shutdown` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `activeCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `maxSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `queueSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `queueCapacity` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `completedTaskCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `blockedCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deadlockCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `waitingCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pressure` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `backlog` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `blockChains` | `{"type":"array","items":{"$ref":"#/components/schemas/ThreadBlockChain"}}`<br>模型：[ThreadBlockChain](../models/T.md#schema-ThreadBlockChain) | 未列为必填 | 未声明 |
| `status` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hint` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "name": {
      "type": "string"
    },
    "type": {
      "type": "string"
    },
    "coreSize": {
      "type": "integer",
      "format": "int32"
    },
    "poolSize": {
      "type": "integer",
      "format": "int32"
    },
    "largestPoolSize": {
      "type": "integer",
      "format": "int32"
    },
    "taskCount": {
      "type": "integer",
      "format": "int64"
    },
    "shutdown": {
      "type": "boolean"
    },
    "activeCount": {
      "type": "integer",
      "format": "int32"
    },
    "maxSize": {
      "type": "integer",
      "format": "int32"
    },
    "queueSize": {
      "type": "integer",
      "format": "int32"
    },
    "queueCapacity": {
      "type": "integer",
      "format": "int32"
    },
    "completedTaskCount": {
      "type": "integer",
      "format": "int64"
    },
    "blockedCount": {
      "type": "integer",
      "format": "int32"
    },
    "deadlockCount": {
      "type": "integer",
      "format": "int32"
    },
    "waitingCount": {
      "type": "integer",
      "format": "int32"
    },
    "pressure": {
      "type": "number",
      "format": "double"
    },
    "backlog": {
      "type": "number",
      "format": "double"
    },
    "blockChains": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ThreadBlockChain"
      }
    },
    "status": {
      "type": "string"
    },
    "hint": {
      "type": "string"
    }
  }
}
```


<a id="schema-TopicAdapterHintDto"></a>
## TopicAdapterHintDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `topicCategory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `recommendedFirmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `recommendedAccessMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "topicCategory": {
      "type": "string"
    },
    "recommendedFirmId": {
      "type": "integer",
      "format": "int64"
    },
    "recommendedAccessMethod": {
      "type": "string"
    }
  }
}
```
