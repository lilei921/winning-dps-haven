# Schema 模型：E

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-EnvAdapterOptionDto"></a>
## EnvAdapterOptionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `firmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `firmName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `accessMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `exactVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionFamily` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `thirdPartyTopicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `thirdPartyTopicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `locked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "firmId": {
      "type": "integer",
      "format": "int64"
    },
    "firmName": {
      "type": "string"
    },
    "accessMethod": {
      "type": "string"
    },
    "exactVersion": {
      "type": "string"
    },
    "versionFamily": {
      "type": "string"
    },
    "thirdPartyTopicId": {
      "type": "integer",
      "format": "int64"
    },
    "thirdPartyTopicName": {
      "type": "string"
    },
    "locked": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-EnvConditionItemDto"></a>
## EnvConditionItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `sysId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `conditionScope` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isCheck` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `locked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "sysId": {
      "type": "integer",
      "format": "int64"
    },
    "sysCode": {
      "type": "string"
    },
    "conditionScope": {
      "type": "string"
    },
    "menuId": {
      "type": "string"
    },
    "reportId": {
      "type": "string"
    },
    "menuName": {
      "type": "string"
    },
    "isCheck": {
      "type": "integer",
      "format": "int32"
    },
    "locked": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-EnvMenuTableDto"></a>
## EnvMenuTableDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `tableNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "sysCode": {
      "type": "string"
    },
    "menuIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "tableNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-EnvSystemItemDto"></a>
## EnvSystemItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adapterOptions` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvAdapterOptionDto"}}`<br>模型：[EnvAdapterOptionDto](../models/E.md#schema-EnvAdapterOptionDto) | 未列为必填 | 未声明 |
| `selectedAdapterOptions` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvAdapterOptionDto"}}`<br>模型：[EnvAdapterOptionDto](../models/E.md#schema-EnvAdapterOptionDto) | 未列为必填 | 未声明 |
| `lineNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `systemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `systemCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `firmName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `accessMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `buildStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `exactVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionFamily` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `thirdPartyTopicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isComplete` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `systemVersions` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `locked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adapterOptions": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvAdapterOptionDto"
      }
    },
    "selectedAdapterOptions": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvAdapterOptionDto"
      }
    },
    "lineNo": {
      "type": "integer",
      "format": "int32"
    },
    "systemId": {
      "type": "integer",
      "format": "int64"
    },
    "systemCode": {
      "type": "string"
    },
    "systemName": {
      "type": "string"
    },
    "firmId": {
      "type": "integer",
      "format": "int64"
    },
    "firmName": {
      "type": "string"
    },
    "accessMethod": {
      "type": "string"
    },
    "buildStatus": {
      "type": "string"
    },
    "exactVersion": {
      "type": "string"
    },
    "versionFamily": {
      "type": "string"
    },
    "thirdPartyTopicId": {
      "type": "integer",
      "format": "int64"
    },
    "versionNo": {
      "type": "string"
    },
    "isComplete": {
      "type": "integer",
      "format": "int32"
    },
    "systemVersions": {
      "type": "string"
    },
    "locked": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-EnvSystemParseResultDto"></a>
## EnvSystemParseResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `systems` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvSystemItemDto"}}`<br>模型：[EnvSystemItemDto](../models/E.md#schema-EnvSystemItemDto) | 未列为必填 | 未声明 |
| `warnings` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvSystemParseWarningDto"}}`<br>模型：[EnvSystemParseWarningDto](../models/E.md#schema-EnvSystemParseWarningDto) | 未列为必填 | 未声明 |
| `errors` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvSystemParseWarningDto"}}`<br>模型：[EnvSystemParseWarningDto](../models/E.md#schema-EnvSystemParseWarningDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "systems": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvSystemItemDto"
      }
    },
    "warnings": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvSystemParseWarningDto"
      }
    },
    "errors": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvSystemParseWarningDto"
      }
    }
  }
}
```


<a id="schema-EnvSystemParseWarningDto"></a>
## EnvSystemParseWarningDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `lineNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `field` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "lineNo": {
      "type": "integer",
      "format": "int32"
    },
    "field": {
      "type": "string"
    },
    "message": {
      "type": "string"
    },
    "systemId": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlCaliberEdge"></a>
## EtlCaliberEdge

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorCaliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceCaliberNodeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetCaliberNodeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "sourceCaliberNodeId": {
      "type": "integer",
      "format": "int64"
    },
    "targetCaliberNodeId": {
      "type": "integer",
      "format": "int64"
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


<a id="schema-EtlCaliberNode"></a>
## EtlCaliberNode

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
    }
  }
}
```


<a id="schema-EtlConfigDto"></a>
## EtlConfigDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `configType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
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
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "configType": {
      "type": "string"
    },
    "configKey": {
      "type": "string"
    },
    "configName": {
      "type": "string"
    },
    "configValue": {
      "type": "string"
    },
    "isEnable": {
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


<a id="schema-EtlInspectionDetail"></a>
## EtlInspectionDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleTaskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "scheduleJobId": {
      "type": "integer",
      "format": "int64"
    },
    "scheduleTaskId": {
      "type": "integer",
      "format": "int64"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlInspectionDto"></a>
## EtlInspectionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `title` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `cronTab` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `inspectionDetailList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlInspectionDetail"}}`<br>模型：[EtlInspectionDetail](../models/E.md#schema-EtlInspectionDetail) | 未列为必填 | 未声明 |
| `scheduleJobList` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleJobDto"}}`<br>模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto) | 未列为必填 | 未声明 |
| `recentInspectionList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlInspectionReport"}}`<br>模型：[EtlInspectionReport](../models/E.md#schema-EtlInspectionReport) | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "title": {
      "type": "string"
    },
    "cronTab": {
      "type": "string"
    },
    "isEnable": {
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
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "inspectionDetailList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlInspectionDetail"
      }
    },
    "scheduleJobList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleJobDto"
      }
    },
    "recentInspectionList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlInspectionReport"
      }
    },
    "orgName": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlInspectionReport"></a>
## EtlInspectionReport

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `batchNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `reportLevel` | `{"type":"string","enum":["JOB","ORG","ALL","TOPIC"]}` | 未列为必填 | 未声明 |
| `businessId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `reportContent` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isSend` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sendTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "batchNo": {
      "type": "string"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "reportLevel": {
      "type": "string",
      "enum": [
        "JOB",
        "ORG",
        "ALL",
        "TOPIC"
      ]
    },
    "businessId": {
      "type": "integer",
      "format": "int64"
    },
    "reportContent": {
      "type": "string"
    },
    "isSend": {
      "type": "integer",
      "format": "int32"
    },
    "sendTime": {
      "type": "string",
      "format": "date-time"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-EtlJob"></a>
## EtlJob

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
    }
  }
}
```


<a id="schema-EtlJobShare"></a>
## EtlJobShare

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `shareOrgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "shareOrgId": {
      "type": "integer",
      "format": "int64"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "createBy": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlMsgSource"></a>
## EtlMsgSource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `topicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `alias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `password` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `serviceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `consumerJsonConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `producerJsonConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "type": {
      "type": "string"
    },
    "ip": {
      "type": "string"
    },
    "port": {
      "type": "integer",
      "format": "int32"
    },
    "topicName": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "alias": {
      "type": "string"
    },
    "userName": {
      "type": "string"
    },
    "password": {
      "type": "string"
    },
    "serviceType": {
      "type": "string"
    },
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "consumerJsonConfig": {
      "type": "string"
    },
    "producerJsonConfig": {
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


<a id="schema-EtlParameter"></a>
## EtlParameter

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `paramScope` | `{"type":"string","enum":["SYSTEM","GLOBAL","ORG","JOB","TASK"]}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `paramKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `paramDirect` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `paramType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `paramValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `paramCategory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "paramScope": {
      "type": "string",
      "enum": [
        "SYSTEM",
        "GLOBAL",
        "ORG",
        "JOB",
        "TASK"
      ]
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "paramKey": {
      "type": "string"
    },
    "paramDirect": {
      "type": "string"
    },
    "paramType": {
      "type": "string"
    },
    "paramValue": {
      "type": "string"
    },
    "isEnable": {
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
    "paramCategory": {
      "type": "string"
    },
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlParameterDto"></a>
## EtlParameterDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `paramScope` | `{"type":"string","enum":["SYSTEM","GLOBAL","ORG","JOB","TASK"]}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `paramKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `paramDirect` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `paramType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `paramValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `paramCategory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "paramScope": {
      "type": "string",
      "enum": [
        "SYSTEM",
        "GLOBAL",
        "ORG",
        "JOB",
        "TASK"
      ]
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "paramKey": {
      "type": "string"
    },
    "paramDirect": {
      "type": "string"
    },
    "paramType": {
      "type": "string"
    },
    "paramValue": {
      "type": "string"
    },
    "isEnable": {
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
    "paramCategory": {
      "type": "string"
    },
    "remark": {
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
    }
  }
}
```


<a id="schema-EtlParameterGroupDto"></a>
## EtlParameterGroupDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedParameter` | `{"$ref":"#/components/schemas/EtlParameterDto"}`<br>模型：[EtlParameterDto](../models/E.md#schema-EtlParameterDto) | 未列为必填 | 未声明 |
| `duplicateCandidates` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlParameterDto"}}`<br>模型：[EtlParameterDto](../models/E.md#schema-EtlParameterDto) | 未列为必填 | 未声明 |
| `existInDb` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessKey": {
      "type": "string"
    },
    "selectedParameter": {
      "$ref": "#/components/schemas/EtlParameterDto"
    },
    "duplicateCandidates": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlParameterDto"
      }
    },
    "existInDb": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-EtlProduct"></a>
## EtlProduct

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `productName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPublished` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "productCode": {
      "type": "string"
    },
    "productName": {
      "type": "string"
    },
    "isPublished": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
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


<a id="schema-EtlProductDto"></a>
## EtlProductDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `productName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPublished` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "productCode": {
      "type": "string"
    },
    "productName": {
      "type": "string"
    },
    "isPublished": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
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


<a id="schema-EtlScheduleJob"></a>
## EtlScheduleJob

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executionMode` | `{"type":"string","enum":["STREAMING","BATCH","MANUAL"]}` | 未列为必填 | 未声明 |
| `scheduleType` | `{"type":"string","enum":["REALTIME","NORMAL","WORKFLOW"]}` | 未列为必填 | 未声明 |
| `useCron` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `offsetTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `executionType` | `{"type":"string","enum":["PARALLEL","SERIAL_WAIT","SERIAL_DISCARD","SERIAL_PRIORITY"]}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `timezoneId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `crontab` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `workCluster` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `workHandler` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskPriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `timeoutFlag` | `{"type":"string","enum":["CLOSE","OPEN"]}` | 未列为必填 | 未声明 |
| `timeoutNotifyStrategy` | `{"type":"string","enum":["WARN","FAILED","WARNFAILED"]}` | 未列为必填 | 未声明 |
| `releaseFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `executeState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `startMode` | `{"type":"string","enum":["INITIAL","RECOVER","LATEST"]}` | 未列为必填 | 未声明 |
| `nameLike` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "executionMode": {
      "type": "string",
      "enum": [
        "STREAMING",
        "BATCH",
        "MANUAL"
      ]
    },
    "scheduleType": {
      "type": "string",
      "enum": [
        "REALTIME",
        "NORMAL",
        "WORKFLOW"
      ]
    },
    "useCron": {
      "type": "integer",
      "format": "int32"
    },
    "name": {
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
    "offsetTime": {
      "type": "string"
    },
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "executionType": {
      "type": "string",
      "enum": [
        "PARALLEL",
        "SERIAL_WAIT",
        "SERIAL_DISCARD",
        "SERIAL_PRIORITY"
      ]
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "timezoneId": {
      "type": "string"
    },
    "crontab": {
      "type": "string"
    },
    "failureStrategy": {
      "type": "string",
      "enum": [
        "END",
        "CONTINUE"
      ]
    },
    "releaseState": {
      "type": "string",
      "enum": [
        "OFFLINE",
        "ONLINE",
        "GOINGOFFLINE"
      ]
    },
    "warningType": {
      "type": "string",
      "enum": [
        "NONE",
        "SUCCESS",
        "FAILURE",
        "ALL",
        "GLOBAL"
      ]
    },
    "warningGroupId": {
      "type": "integer",
      "format": "int64"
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
    "tenantCode": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "workCluster": {
      "type": "integer",
      "format": "int64"
    },
    "workHandler": {
      "type": "string"
    },
    "description": {
      "type": "string"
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
    "extendParams": {
      "type": "string"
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
    "taskGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "taskGroupPriority": {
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
    "releaseFlag": {
      "type": "integer",
      "format": "int32"
    },
    "executeState": {
      "type": "integer",
      "format": "int32"
    },
    "startMode": {
      "type": "string",
      "enum": [
        "INITIAL",
        "RECOVER",
        "LATEST"
      ]
    },
    "nameLike": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlScheduleRelation"></a>
## EtlScheduleRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `nodeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `preNodeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `preOrgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `postNodeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `postOrgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `conditionType` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `conditionParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "scheduleJobId": {
      "type": "integer",
      "format": "int64"
    },
    "nodeType": {
      "type": "string"
    },
    "preNodeId": {
      "type": "integer",
      "format": "int64"
    },
    "preOrgId": {
      "type": "integer",
      "format": "int64"
    },
    "postNodeId": {
      "type": "integer",
      "format": "int64"
    },
    "postOrgId": {
      "type": "integer",
      "format": "int64"
    },
    "conditionType": {
      "type": "integer",
      "format": "int64"
    },
    "conditionParams": {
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
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-EtlScheduleTask"></a>
## EtlScheduleTask

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskType` | `{"type":"string","enum":["DF","SHELL","REMOTESHELL","SQL","DATAX","PROCEDURE","EnteringLake","MovingInventory","HTTP"]}` | 未列为必填 | 未声明 |
| `taskExecuteType` | `{"type":"string","enum":["BATCH","STREAM","EXECUTE_ONCE"]}` | 未列为必填 | 未声明 |
| `workCluster` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `isCache` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `taskPriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `failRetryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failRetryInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `timeoutFlag` | `{"type":"string","enum":["CLOSE","OPEN"]}` | 未列为必填 | 未声明 |
| `timeoutNotifyStrategy` | `{"type":"string","enum":["WARN","FAILED","WARNFAILED"]}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `delayTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `taskGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskGroupPriority` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `cpuQuota` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `memoryMax` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `extendParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `releaseFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `executeState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `offsetTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logMode` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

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
    "scheduleJobId": {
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
    "taskDetail": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "description": {
      "type": "string"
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
    "taskExecuteType": {
      "type": "string",
      "enum": [
        "BATCH",
        "STREAM",
        "EXECUTE_ONCE"
      ]
    },
    "workCluster": {
      "type": "integer",
      "format": "int64"
    },
    "taskParams": {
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
    "extendParams": {
      "type": "string"
    },
    "locations": {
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
    "releaseFlag": {
      "type": "integer",
      "format": "int32"
    },
    "executeState": {
      "type": "integer",
      "format": "int32"
    },
    "offsetTime": {
      "type": "string"
    },
    "logMode": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-EtlTask"></a>
## EtlTask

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
| `taskType` | `{"type":"string","enum":["DF","SHELL","REMOTESHELL","SQL","DATAX","PROCEDURE","EnteringLake","MovingInventory","HTTP"]}` | 未列为必填 | 未声明 |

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
    }
  }
}
```


<a id="schema-EtlTaskAttribute"></a>
## EtlTaskAttribute

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orderNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `attributeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `attributeValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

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
    "orderNo": {
      "type": "integer",
      "format": "int32"
    },
    "attributeCode": {
      "type": "string"
    },
    "attributeValue": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-EtlTaskColumn"></a>
## EtlTaskColumn

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnJdbcType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnPrecision` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnScale` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPrimarykey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `autoIncrement1` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `notNull` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `position` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnTypeFlink` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnMin` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnMax` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `formerName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisNode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `analysisNodeMap` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sortNumber` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `checked` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `defaultValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `compareResult` | `{"type":"string","enum":["COMPLETE_SAME","LENGTH_MISMATCH","TYPE_MISMATCH","COLUMN_NOT_EXIST","TABLE_NOT_EXIST","TABLE_EXIST","COLUMN_EXIST","DATABASE_TYPE_MISMATCH","CASE_MISMATCH"]}` | 未列为必填 | 未声明 |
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
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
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
    "columnName": {
      "type": "string"
    },
    "columnComment": {
      "type": "string"
    },
    "columnAlias": {
      "type": "string"
    },
    "columnType": {
      "type": "string"
    },
    "columnJdbcType": {
      "type": "integer",
      "format": "int32"
    },
    "columnPrecision": {
      "type": "integer",
      "format": "int32"
    },
    "columnScale": {
      "type": "integer",
      "format": "int32"
    },
    "isPrimarykey": {
      "type": "integer",
      "format": "int32"
    },
    "autoIncrement1": {
      "type": "integer",
      "format": "int32"
    },
    "notNull": {
      "type": "integer",
      "format": "int32"
    },
    "position": {
      "type": "integer",
      "format": "int32"
    },
    "columnTypeFlink": {
      "type": "string"
    },
    "columnMin": {
      "type": "string"
    },
    "columnMax": {
      "type": "string"
    },
    "formerName": {
      "type": "string"
    },
    "analysisNode": {
      "type": "string"
    },
    "analysisNodeMap": {
      "type": "string"
    },
    "sortNumber": {
      "type": "integer",
      "format": "int32"
    },
    "checked": {
      "type": "integer",
      "format": "int32"
    },
    "defaultValue": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "tableAlias": {
      "type": "string"
    },
    "compareResult": {
      "type": "string",
      "enum": [
        "COMPLETE_SAME",
        "LENGTH_MISMATCH",
        "TYPE_MISMATCH",
        "COLUMN_NOT_EXIST",
        "TABLE_NOT_EXIST",
        "TABLE_EXIST",
        "COLUMN_EXIST",
        "DATABASE_TYPE_MISMATCH",
        "CASE_MISMATCH"
      ]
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


<a id="schema-EtlTaskDatax"></a>
## EtlTaskDatax

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceDsSchema` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `limitSpeedByte` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `limitSpeedRecord` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `jvmXms` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `jvmXmx` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isCustomize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `customizeJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "sourceDsSchema": {
      "type": "string"
    },
    "limitSpeedByte": {
      "type": "integer",
      "format": "int32"
    },
    "limitSpeedRecord": {
      "type": "integer",
      "format": "int32"
    },
    "jvmXms": {
      "type": "integer",
      "format": "int32"
    },
    "jvmXmx": {
      "type": "integer",
      "format": "int32"
    },
    "isCustomize": {
      "type": "integer",
      "format": "int32"
    },
    "customizeJson": {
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


<a id="schema-EtlTaskShell"></a>
## EtlTaskShell

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `shellScript` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "shellScript": {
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


<a id="schema-EtlTaskSql"></a>
## EtlTaskSql

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `datasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sqlScript` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `displayRows` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "datasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "sqlScript": {
      "type": "string"
    },
    "sqlType": {
      "type": "integer",
      "format": "int32"
    },
    "displayRows": {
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
    }
  }
}
```


<a id="schema-EtlTaskStepAttribute"></a>
## EtlTaskStepAttribute

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `stepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orderNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `attributeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `attributeValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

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
    "orderNo": {
      "type": "integer",
      "format": "int32"
    },
    "attributeCode": {
      "type": "string"
    },
    "attributeValue": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-EtlTaskStepHop"></a>
## EtlTaskStepHop

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `fromStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `toStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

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
    "fromStepId": {
      "type": "integer",
      "format": "int64"
    },
    "toStepId": {
      "type": "integer",
      "format": "int64"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-EtlTaskStepJoin"></a>
## EtlTaskStepJoin

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `stepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `joinType` | `{"type":"string","enum":["\"\"","\"innerjoin\"","\"leftjoin\"","\"rightjoin\"","\"fulljoin\"","\"crossjoin\""]}` | 未列为必填 | 未声明 |
| `conditionType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `conditionRelation` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `leftStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `leftColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rightStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `joinStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `rightColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `conditionScript` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orderNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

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
    "joinType": {
      "type": "string",
      "enum": [
        "\"\"",
        "\"innerjoin\"",
        "\"leftjoin\"",
        "\"rightjoin\"",
        "\"fulljoin\"",
        "\"crossjoin\""
      ]
    },
    "conditionType": {
      "type": "string"
    },
    "conditionRelation": {
      "type": "string"
    },
    "leftStepId": {
      "type": "integer",
      "format": "int64"
    },
    "leftColumnName": {
      "type": "string"
    },
    "rightStepId": {
      "type": "integer",
      "format": "int64"
    },
    "joinStepId": {
      "type": "integer",
      "format": "int64"
    },
    "rightColumnName": {
      "type": "string"
    },
    "conditionScript": {
      "type": "string"
    },
    "orderNo": {
      "type": "integer",
      "format": "int32"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-EtlTaskTable"></a>
## EtlTaskTable

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `stepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableGroup` | `{"type":"string","enum":["TARGET","SOURCE"]}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string","enum":["TABLE","VIEW","UNKNOWN"]}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `schemaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `loadFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `datasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `modelSno` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendParam` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hasChild` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `whereString` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskColumn"}}`<br>模型：[EtlTaskColumn](../models/E.md#schema-EtlTaskColumn) | 未列为必填 | 未声明 |
| `compareResult` | `{"type":"string","enum":["COMPLETE_SAME","LENGTH_MISMATCH","TYPE_MISMATCH","COLUMN_NOT_EXIST","TABLE_NOT_EXIST","TABLE_EXIST","COLUMN_EXIST","DATABASE_TYPE_MISMATCH","CASE_MISMATCH"]}` | 未列为必填 | 未声明 |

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
    "stepId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "tableGroup": {
      "type": "string",
      "enum": [
        "TARGET",
        "SOURCE"
      ]
    },
    "tableType": {
      "type": "string",
      "enum": [
        "TABLE",
        "VIEW",
        "UNKNOWN"
      ]
    },
    "tableName": {
      "type": "string"
    },
    "tableAlias": {
      "type": "string"
    },
    "schemaName": {
      "type": "string"
    },
    "tableComment": {
      "type": "string"
    },
    "loadFlag": {
      "type": "integer",
      "format": "int32"
    },
    "datasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "modelSno": {
      "type": "string"
    },
    "extendParam": {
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
    "hasChild": {
      "type": "integer",
      "format": "int32"
    },
    "whereString": {
      "type": "string"
    },
    "columnList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskColumn"
      }
    },
    "compareResult": {
      "type": "string",
      "enum": [
        "COMPLETE_SAME",
        "LENGTH_MISMATCH",
        "TYPE_MISMATCH",
        "COLUMN_NOT_EXIST",
        "TABLE_NOT_EXIST",
        "TABLE_EXIST",
        "COLUMN_EXIST",
        "DATABASE_TYPE_MISMATCH",
        "CASE_MISMATCH"
      ]
    }
  }
}
```


<a id="schema-EtlTopic"></a>
## EtlTopic

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `topicCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPublished` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "topicCode": {
      "type": "string"
    },
    "topicName": {
      "type": "string"
    },
    "topicType": {
      "type": "string"
    },
    "isPublished": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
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


<a id="schema-EtlTopicDto"></a>
## EtlTopicDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `topicCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPublished` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `shareFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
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
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "topicCode": {
      "type": "string"
    },
    "topicName": {
      "type": "string"
    },
    "topicType": {
      "type": "string"
    },
    "isPublished": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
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
    "state": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "existFlag": {
      "type": "boolean"
    },
    "shareFlag": {
      "type": "integer",
      "format": "int32"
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


<a id="schema-EtlTopicTreeVo"></a>
## EtlTopicTreeVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `topicCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `childes` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTopicTreeVo"}}`<br>模型：[EtlTopicTreeVo](../models/E.md#schema-EtlTopicTreeVo) | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `leaf` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "topicCode": {
      "type": "string"
    },
    "topicName": {
      "type": "string"
    },
    "topicType": {
      "type": "string"
    },
    "childes": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTopicTreeVo"
      }
    },
    "remark": {
      "type": "string"
    },
    "leaf": {
      "type": "boolean"
    }
  }
}
```
