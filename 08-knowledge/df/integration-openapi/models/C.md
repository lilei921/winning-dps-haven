# Schema 模型：C

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-CaliberDetail"></a>
## CaliberDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `caliberId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorDataId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCategoryId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nodes` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlCaliberNode"}}`<br>模型：[EtlCaliberNode](../models/E.md#schema-EtlCaliberNode) | 未列为必填 | 未声明 |
| `edges` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlCaliberEdge"}}`<br>模型：[EtlCaliberEdge](../models/E.md#schema-EtlCaliberEdge) | 未列为必填 | 未声明 |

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
    "caliberId": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "indicatorDataId": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorCategoryId": {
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
    "nodes": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlCaliberNode"
      }
    },
    "edges": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlCaliberEdge"
      }
    }
  }
}
```


<a id="schema-CaliberInfo"></a>
## CaliberInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCategoryId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `businessCaliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `businessDomainFullName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `businessDomainId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimension` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDefaultCaliber` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `publishStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSceneFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isCheck` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `compositeType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDefineDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deliverCaliberSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorCategoryId": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "businessCaliberCode": {
      "type": "string"
    },
    "businessDomainFullName": {
      "type": "string"
    },
    "businessDomainId": {
      "type": "string"
    },
    "dimension": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isDefaultCaliber": {
      "type": "integer",
      "format": "int32"
    },
    "publishStatus": {
      "type": "integer",
      "format": "int32"
    },
    "isSceneFlag": {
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
    "compositeType": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "caliberDefineDesc": {
      "type": "string"
    },
    "deliverCaliberSource": {
      "type": "string"
    },
    "createTime": {
      "type": "string"
    },
    "updateTime": {
      "type": "string"
    }
  }
}
```


<a id="schema-CaliberNodeTaskDetail"></a>
## CaliberNodeTaskDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorCaliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `caliberId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nodeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isAtomCaliber` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tasks` | `{"type":"array","items":{"oneOf":[{"$ref":"#/components/schemas/TaskDetail"},{"$ref":"#/components/schemas/TaskDataxDto"},{"$ref":"#/components/schemas/TaskDfDto"},{"$ref":"#/components/schemas/TaskProcedureDto"},{"$ref":"#/components/schemas/TaskShellDto"},{"$ref":"#/components/schemas/TaskSqlDto"}]}}`<br>模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto) | 未列为必填 | 未声明 |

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
    "indicatorCaliberId": {
      "type": "integer",
      "format": "int64"
    },
    "caliberId": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "nodeType": {
      "type": "string"
    },
    "modelId": {
      "type": "string"
    },
    "modelName": {
      "type": "string"
    },
    "modelComment": {
      "type": "string"
    },
    "locations": {
      "type": "string"
    },
    "caliberType": {
      "type": "integer",
      "format": "int32"
    },
    "isAtomCaliber": {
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
    "taskName": {
      "type": "string"
    },
    "jobName": {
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
    }
  }
}
```


<a id="schema-CleanLog"></a>
## CleanLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `days` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "days": {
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


<a id="schema-ConditionResult"></a>
## ConditionResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `successNode` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `failedNode` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "successNode": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "failedNode": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-ConditionsParameters"></a>
## ConditionsParameters

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `localParams` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `varPool` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `dependTaskList` | `{"type":"array","items":{"$ref":"#/components/schemas/DependentTaskModel"}}`<br>模型：[DependentTaskModel](../models/D.md#schema-DependentTaskModel) | 未列为必填 | 未声明 |
| `relation` | `{"type":"string","enum":["AND","OR"]}` | 未列为必填 | 未声明 |
| `conditionSuccess` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `resourceFilesList` | `{"type":"array","items":{"$ref":"#/components/schemas/ResourceInfo"}}`<br>模型：[ResourceInfo](../models/R.md#schema-ResourceInfo) | 未列为必填 | 未声明 |
| `localParametersMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `inputLocalParametersMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `varPoolMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `resources` | `{"$ref":"#/components/schemas/ResourceParametersHelper"}`<br>模型：[ResourceParametersHelper](../models/R.md#schema-ResourceParametersHelper) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "jobId": {
      "type": "string"
    },
    "etlTaskId": {
      "type": "string"
    },
    "localParams": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "varPool": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "dependTaskList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DependentTaskModel"
      }
    },
    "relation": {
      "type": "string",
      "enum": [
        "AND",
        "OR"
      ]
    },
    "conditionSuccess": {
      "type": "boolean"
    },
    "resourceFilesList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ResourceInfo"
      }
    },
    "localParametersMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "inputLocalParametersMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "varPoolMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "resources": {
      "$ref": "#/components/schemas/ResourceParametersHelper"
    }
  }
}
```


<a id="schema-ConfirmResult"></a>
## ConfirmResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `lockVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pendingDeploy` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `blocked` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "lockVersion": {
      "type": "integer",
      "format": "int32"
    },
    "pendingDeploy": {
      "type": "integer",
      "format": "int32"
    },
    "blocked": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-ConversionReport"></a>
## ConversionReport

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `reportVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `conversionId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `requestedMode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `effectiveMode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `converterVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `policyFingerprint` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceSqlHash` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceTaskFingerprint` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `summary` | `{"type":"object","additionalProperties":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `diagnostics` | `{"type":"array","items":{"$ref":"#/components/schemas/Diagnostic"}}`<br>模型：[Diagnostic](../models/D.md#schema-Diagnostic) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "reportVersion": {
      "type": "integer",
      "format": "int32"
    },
    "conversionId": {
      "type": "string"
    },
    "requestedMode": {
      "type": "string"
    },
    "effectiveMode": {
      "type": "string"
    },
    "converterVersion": {
      "type": "string"
    },
    "policyFingerprint": {
      "type": "string"
    },
    "sourceSqlHash": {
      "type": "string"
    },
    "sourceTaskFingerprint": {
      "type": "string"
    },
    "status": {
      "type": "string"
    },
    "summary": {
      "type": "object",
      "additionalProperties": {
        "type": "integer",
        "format": "int32"
      }
    },
    "diagnostics": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Diagnostic"
      }
    }
  }
}
```
