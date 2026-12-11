# Schema 模型：R

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-ReflectFixInputDTO"></a>
## ReflectFixInputDTO

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `aksoExtMap` | `{"type":"object","additionalProperties":{"type":"object"}}` | 未列为必填 | 未声明 |
| `service` | `{"type":"string"}` | 是 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `method` | `{"type":"string"}` | 是 | 未声明 |
| `field` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `params` | `{"type":"array","items":{"type":"string"}}` | 是 | 未声明 |
| `returnObjectMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `returnObjectField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `returnObjectInvokeParams` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "method",
    "params",
    "service"
  ],
  "type": "object",
  "properties": {
    "aksoExtMap": {
      "type": "object",
      "additionalProperties": {
        "type": "object"
      }
    },
    "service": {
      "type": "string"
    },
    "type": {
      "type": "string"
    },
    "method": {
      "type": "string"
    },
    "field": {
      "type": "string"
    },
    "params": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "returnObjectMethod": {
      "type": "string"
    },
    "returnObjectField": {
      "type": "string"
    },
    "returnObjectInvokeParams": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-RemarkDto"></a>
## RemarkDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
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
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-ResourceInfo"></a>
## ResourceInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64","deprecated":true}` | 未列为必填 | 未声明 |
| `resourceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `res` | `{"type":"string","deprecated":true}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64",
      "deprecated": true
    },
    "resourceName": {
      "type": "string"
    },
    "res": {
      "type": "string",
      "deprecated": true
    }
  }
}
```


<a id="schema-ResourceParametersHelper"></a>
## ResourceParametersHelper

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `resourceMap` | `{"type":"object","additionalProperties":{"type":"object","additionalProperties":{"oneOf":[{"$ref":"#/components/schemas/DataSourceParameters"},{"$ref":"#/components/schemas/UdfFuncParameters"}]}}}`<br>模型：[DataSourceParameters](../models/D.md#schema-DataSourceParameters)、[UdfFuncParameters](../models/U.md#schema-UdfFuncParameters) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "resourceMap": {
      "type": "object",
      "additionalProperties": {
        "type": "object",
        "additionalProperties": {
          "oneOf": [
            {
              "$ref": "#/components/schemas/DataSourceParameters"
            },
            {
              "$ref": "#/components/schemas/UdfFuncParameters"
            }
          ]
        }
      }
    }
  }
}
```


<a id="schema-ResponseTaskLog"></a>
## ResponseTaskLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `lineNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "lineNum": {
      "type": "integer",
      "format": "int32"
    },
    "message": {
      "type": "string"
    }
  }
}
```


<a id="schema-ResultBaseDataPreviewDto"></a>
## ResultBaseDataPreviewDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/BaseDataPreviewDto"}`<br>模型：[BaseDataPreviewDto](../models/B.md#schema-BaseDataPreviewDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/BaseDataPreviewDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultBoolean"></a>
## ResultBoolean

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "boolean"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultConfirmResult"></a>
## ResultConfirmResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/ConfirmResult"}`<br>模型：[ConfirmResult](../models/C.md#schema-ConfirmResult) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/ConfirmResult"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultDkAdapterOptionsDto"></a>
## ResultDkAdapterOptionsDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DkAdapterOptionsDto"}`<br>模型：[DkAdapterOptionsDto](../models/D.md#schema-DkAdapterOptionsDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/DkAdapterOptionsDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultDkClusterManager"></a>
## ResultDkClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DkClusterManager"}`<br>模型：[DkClusterManager](../models/D.md#schema-DkClusterManager) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/DkClusterManager"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultDkDatasource"></a>
## ResultDkDatasource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DkDatasource"}`<br>模型：[DkDatasource](../models/D.md#schema-DkDatasource) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/DkDatasource"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultDkImportResult"></a>
## ResultDkImportResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DkImportResult"}`<br>模型：[DkImportResult](../models/D.md#schema-DkImportResult) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/DkImportResult"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultDkJobAdapterDetailDto"></a>
## ResultDkJobAdapterDetailDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DkJobAdapterDetailDto"}`<br>模型：[DkJobAdapterDetailDto](../models/D.md#schema-DkJobAdapterDetailDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/DkJobAdapterDetailDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultEnvSystemParseResultDto"></a>
## ResultEnvSystemParseResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/EnvSystemParseResultDto"}`<br>模型：[EnvSystemParseResultDto](../models/E.md#schema-EnvSystemParseResultDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/EnvSystemParseResultDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultIPageDkClusterManager"></a>
## ResultIPageDkClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/IPageDkClusterManager"}`<br>模型：[IPageDkClusterManager](../models/I.md#schema-IPageDkClusterManager) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/IPageDkClusterManager"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultIPageDkDatasource"></a>
## ResultIPageDkDatasource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/IPageDkDatasource"}`<br>模型：[IPageDkDatasource](../models/I.md#schema-IPageDkDatasource) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/IPageDkDatasource"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultIPageDkJobListItemDto"></a>
## ResultIPageDkJobListItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/IPageDkJobListItemDto"}`<br>模型：[IPageDkJobListItemDto](../models/I.md#schema-IPageDkJobListItemDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/IPageDkJobListItemDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInitRevisionDto"></a>
## ResultInitRevisionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/InitRevisionDto"}`<br>模型：[InitRevisionDto](../models/I.md#schema-InitRevisionDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/InitRevisionDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInitRevisionStatusDto"></a>
## ResultInitRevisionStatusDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/InitRevisionStatusDto"}`<br>模型：[InitRevisionStatusDto](../models/I.md#schema-InitRevisionStatusDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/InitRevisionStatusDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInitSaveProgressDto"></a>
## ResultInitSaveProgressDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/InitSaveProgressDto"}`<br>模型：[InitSaveProgressDto](../models/I.md#schema-InitSaveProgressDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/InitSaveProgressDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInitSaveStartResult"></a>
## ResultInitSaveStartResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/InitSaveStartResult"}`<br>模型：[InitSaveStartResult](../models/I.md#schema-InitSaveStartResult) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/InitSaveStartResult"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInitWizardEnvDto"></a>
## ResultInitWizardEnvDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/InitWizardEnvDto"}`<br>模型：[InitWizardEnvDto](../models/I.md#schema-InitWizardEnvDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/InitWizardEnvDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInitWizardEnvSaveResultDto"></a>
## ResultInitWizardEnvSaveResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/InitWizardEnvSaveResultDto"}`<br>模型：[InitWizardEnvSaveResultDto](../models/I.md#schema-InitWizardEnvSaveResultDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/InitWizardEnvSaveResultDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultInteger"></a>
## ResultInteger

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "integer",
      "format": "int32"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultListDkFirmConfig"></a>
## ResultListDkFirmConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DkFirmConfig"}}`<br>模型：[DkFirmConfig](../models/D.md#schema-DkFirmConfig) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkFirmConfig"
      }
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultListDkSysConfig"></a>
## ResultListDkSysConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DkSysConfig"}}`<br>模型：[DkSysConfig](../models/D.md#schema-DkSysConfig) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkSysConfig"
      }
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultListInitRuleInfoItemDto"></a>
## ResultListInitRuleInfoItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/InitRuleInfoItemDto"}}`<br>模型：[InitRuleInfoItemDto](../models/I.md#schema-InitRuleInfoItemDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/InitRuleInfoItemDto"
      }
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultListScheduleOverrideDto"></a>
## ResultListScheduleOverrideDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleOverrideDto"}}`<br>模型：[ScheduleOverrideDto](../models/S.md#schema-ScheduleOverrideDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleOverrideDto"
      }
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultListTaskLoadItemDto"></a>
## ResultListTaskLoadItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskLoadItemDto"}}`<br>模型：[TaskLoadItemDto](../models/T.md#schema-TaskLoadItemDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskLoadItemDto"
      }
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultLong"></a>
## ResultLong

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "integer",
      "format": "int64"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultObject"></a>
## ResultObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "object"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultPreviewComputeResultDto"></a>
## ResultPreviewComputeResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/PreviewComputeResultDto"}`<br>模型：[PreviewComputeResultDto](../models/P.md#schema-PreviewComputeResultDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/PreviewComputeResultDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultPreviewJobsPage"></a>
## ResultPreviewJobsPage

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/PreviewJobsPage"}`<br>模型：[PreviewJobsPage](../models/P.md#schema-PreviewJobsPage) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/PreviewJobsPage"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultQualityRulesDto"></a>
## ResultQualityRulesDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/QualityRulesDto"}`<br>模型：[QualityRulesDto](../models/Q.md#schema-QualityRulesDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/QualityRulesDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultSchedulePreviewDto"></a>
## ResultSchedulePreviewDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SchedulePreviewDto"}`<br>模型：[SchedulePreviewDto](../models/S.md#schema-SchedulePreviewDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/SchedulePreviewDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultSelfCheckProgressDto"></a>
## ResultSelfCheckProgressDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SelfCheckProgressDto"}`<br>模型：[SelfCheckProgressDto](../models/S.md#schema-SelfCheckProgressDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/SelfCheckProgressDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultSelfCheckTaskLogDto"></a>
## ResultSelfCheckTaskLogDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SelfCheckTaskLogDto"}`<br>模型：[SelfCheckTaskLogDto](../models/S.md#schema-SelfCheckTaskLogDto) | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/SelfCheckTaskLogDto"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultString"></a>
## ResultString

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "string"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ResultVoid"></a>
## ResultVoid

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `msg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `failed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "msg": {
      "type": "string"
    },
    "data": {
      "type": "object"
    },
    "failed": {
      "type": "boolean"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```
