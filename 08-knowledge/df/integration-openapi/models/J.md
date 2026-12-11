# Schema 模型：J

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-JSONConfig"></a>
## JSONConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `keyComparator` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `ignoreError` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `ignoreCase` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dateFormat` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ignoreNullValue` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `transientSupport` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `stripTrailingZeros` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `order` | `{"type":"boolean","deprecated":true}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "keyComparator": {
      "type": "object"
    },
    "ignoreError": {
      "type": "boolean"
    },
    "ignoreCase": {
      "type": "boolean"
    },
    "dateFormat": {
      "type": "string"
    },
    "ignoreNullValue": {
      "type": "boolean"
    },
    "transientSupport": {
      "type": "boolean"
    },
    "stripTrailingZeros": {
      "type": "boolean"
    },
    "order": {
      "type": "boolean",
      "deprecated": true
    }
  }
}
```


<a id="schema-JSONObject"></a>
## JSONObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `raw` | `{"type":"object","additionalProperties":{"type":"object"}}` | 未列为必填 | 未声明 |
| `config` | `{"$ref":"#/components/schemas/JSONConfig"}`<br>模型：[JSONConfig](../models/J.md#schema-JSONConfig) | 未列为必填 | 未声明 |
| `empty` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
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
}
```


<a id="schema-JobCheckResultDto"></a>
## JobCheckResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `businessSystems` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `riskConfirmed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `sourceDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceDatasourceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetDatasourceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["PENDING","RUNNING","PASSED","FAILED","PARTIAL","CANCELLED","SKIPPED"]}` | 未列为必填 | 未声明 |
| `tasks` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskCheckResultDto"}}`<br>模型：[TaskCheckResultDto](../models/T.md#schema-TaskCheckResultDto) | 未列为必填 | 未声明 |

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
    "businessSystems": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "riskConfirmed": {
      "type": "boolean"
    },
    "existFlag": {
      "type": "boolean"
    },
    "sourceDatasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceDatasourceName": {
      "type": "string"
    },
    "targetDatasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "targetDatasourceName": {
      "type": "string"
    },
    "status": {
      "type": "string",
      "enum": [
        "PENDING",
        "RUNNING",
        "PASSED",
        "FAILED",
        "PARTIAL",
        "CANCELLED",
        "SKIPPED"
      ]
    },
    "tasks": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskCheckResultDto"
      }
    }
  }
}
```


<a id="schema-JobDetail"></a>
## JobDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetSchemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceDatasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceSchemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceSysId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceSysVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `etlType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPublished` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableNameLike` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expectedConfigDigest` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tasks` | `{"type":"array","items":{"oneOf":[{"$ref":"#/components/schemas/TaskDetail"},{"$ref":"#/components/schemas/TaskDataxDto"},{"$ref":"#/components/schemas/TaskDfDto"},{"$ref":"#/components/schemas/TaskProcedureDto"},{"$ref":"#/components/schemas/TaskShellDto"},{"$ref":"#/components/schemas/TaskSqlDto"}]}}`<br>模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto) | 未列为必填 | 未声明 |
| `executionModes` | `{"type":"array","items":{"type":"string","enum":["STREAMING","BATCH","MANUAL"]}}` | 未列为必填 | 未声明 |
| `scheduleJobs` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlScheduleJob"}}`<br>模型：[EtlScheduleJob](../models/E.md#schema-EtlScheduleJob) | 未列为必填 | 未声明 |
| `workCluster` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isAll` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `refreshMeta` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `debugTaskIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |
| `isReplaceTgt` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isReplaceSrc` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `shareOrgIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `shared` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `editable` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `scheduleState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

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
    "sourceDatasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceSchemaName": {
      "type": "string"
    },
    "sourceSysId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceSysVersion": {
      "type": "string"
    },
    "firmId": {
      "type": "integer",
      "format": "int64"
    },
    "releaseState": {
      "type": "string",
      "enum": [
        "OFFLINE",
        "ONLINE",
        "GOINGOFFLINE"
      ]
    },
    "etlType": {
      "type": "integer",
      "format": "int32"
    },
    "isPublished": {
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
    "tableNameLike": {
      "type": "string"
    },
    "expectedConfigDigest": {
      "type": "string"
    },
    "tasks": {
      "type": "array",
      "items": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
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
    "scheduleJobs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlScheduleJob"
      }
    },
    "workCluster": {
      "type": "integer",
      "format": "int64"
    },
    "isAll": {
      "type": "integer",
      "format": "int32"
    },
    "refreshMeta": {
      "type": "integer",
      "format": "int32"
    },
    "debugTaskIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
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
    "shareOrgIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "orgName": {
      "type": "string"
    },
    "shareOrgNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "shared": {
      "type": "boolean"
    },
    "editable": {
      "type": "boolean"
    },
    "scheduleState": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-JobDto"></a>
## JobDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobList` | `{"type":"array","items":{"$ref":"#/components/schemas/JobDetail"}}`<br>模型：[JobDetail](../models/J.md#schema-JobDetail) | 未列为必填 | 未声明 |
| `workCluster` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executionModes` | `{"type":"array","items":{"type":"string","enum":["STREAMING","BATCH","MANUAL"]}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/JobDetail"
      }
    },
    "workCluster": {
      "type": "integer",
      "format": "int64"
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
    }
  }
}
```


<a id="schema-JobShareRequest"></a>
## JobShareRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `shareOrgIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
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
    "shareOrgIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    }
  }
}
```


<a id="schema-JvmStatus"></a>
## JvmStatus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jvmName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jvmVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `javaVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `uptime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `heapInit` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `heapMax` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `heapCommitted` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `heapUsed` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `heapUsage` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `nonHeapUsed` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `nonHeapMax` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `loadedClassCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `totalLoadedClassCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `threadCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `peakThreadCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deadlockCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `gcInfos` | `{"type":"array","items":{"$ref":"#/components/schemas/GcInfo"}}`<br>模型：[GcInfo](../models/G.md#schema-GcInfo) | 未列为必填 | 未声明 |
| `ygcCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `ygcTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `gcType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fgcCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `fgcTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `concurrentGcCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `concurrentGcTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `inputArgs` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `osName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osArch` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `availableProcessors` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `compilerName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `totalCompilationTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jvmName": {
      "type": "string"
    },
    "jvmVersion": {
      "type": "string"
    },
    "javaVersion": {
      "type": "string"
    },
    "startTime": {
      "type": "integer",
      "format": "int64"
    },
    "uptime": {
      "type": "integer",
      "format": "int64"
    },
    "heapInit": {
      "type": "integer",
      "format": "int64"
    },
    "heapMax": {
      "type": "integer",
      "format": "int64"
    },
    "heapCommitted": {
      "type": "integer",
      "format": "int64"
    },
    "heapUsed": {
      "type": "integer",
      "format": "int64"
    },
    "heapUsage": {
      "type": "number",
      "format": "double"
    },
    "nonHeapUsed": {
      "type": "integer",
      "format": "int64"
    },
    "nonHeapMax": {
      "type": "integer",
      "format": "int64"
    },
    "loadedClassCount": {
      "type": "integer",
      "format": "int32"
    },
    "totalLoadedClassCount": {
      "type": "integer",
      "format": "int64"
    },
    "threadCount": {
      "type": "integer",
      "format": "int32"
    },
    "peakThreadCount": {
      "type": "integer",
      "format": "int32"
    },
    "deadlockCount": {
      "type": "integer",
      "format": "int32"
    },
    "gcInfos": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/GcInfo"
      }
    },
    "ygcCount": {
      "type": "integer",
      "format": "int64"
    },
    "ygcTime": {
      "type": "integer",
      "format": "int64"
    },
    "gcType": {
      "type": "string"
    },
    "fgcCount": {
      "type": "integer",
      "format": "int64"
    },
    "fgcTime": {
      "type": "integer",
      "format": "int64"
    },
    "concurrentGcCount": {
      "type": "integer",
      "format": "int64"
    },
    "concurrentGcTime": {
      "type": "integer",
      "format": "int64"
    },
    "inputArgs": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "osName": {
      "type": "string"
    },
    "osVersion": {
      "type": "string"
    },
    "osArch": {
      "type": "string"
    },
    "availableProcessors": {
      "type": "integer",
      "format": "int32"
    },
    "compilerName": {
      "type": "string"
    },
    "totalCompilationTime": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```
