# Schema 模型：B

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-BaseDataClusterSaveRequest"></a>
## BaseDataClusterSaveRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `lockVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `cluster` | `{"$ref":"#/components/schemas/DatatransferClusterManagerDto"}`<br>模型：[DatatransferClusterManagerDto](../models/D.md#schema-DatatransferClusterManagerDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "format": "int32"
    },
    "cluster": {
      "$ref": "#/components/schemas/DatatransferClusterManagerDto"
    }
  }
}
```


<a id="schema-BaseDataDatasourceSaveRequest"></a>
## BaseDataDatasourceSaveRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `lockVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `datasource` | `{"$ref":"#/components/schemas/DatatransferDatasourceDto"}`<br>模型：[DatatransferDatasourceDto](../models/D.md#schema-DatatransferDatasourceDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "format": "int32"
    },
    "datasource": {
      "$ref": "#/components/schemas/DatatransferDatasourceDto"
    }
  }
}
```


<a id="schema-BaseDataParameterSaveRequest"></a>
## BaseDataParameterSaveRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `lockVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parameter` | `{"$ref":"#/components/schemas/EtlParameterDto"}`<br>模型：[EtlParameterDto](../models/E.md#schema-EtlParameterDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "format": "int32"
    },
    "parameter": {
      "$ref": "#/components/schemas/EtlParameterDto"
    }
  }
}
```


<a id="schema-BaseDataPreviewDto"></a>
## BaseDataPreviewDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `scopeJobIds` | `{"uniqueItems":true,"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `datasources` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferDatasourceDto"}}`<br>模型：[DatatransferDatasourceDto](../models/D.md#schema-DatatransferDatasourceDto) | 未列为必填 | 未声明 |
| `parameters` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlParameterDto"}}`<br>模型：[EtlParameterDto](../models/E.md#schema-EtlParameterDto) | 未列为必填 | 未声明 |
| `clusters` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferClusterManagerDto"}}`<br>模型：[DatatransferClusterManagerDto](../models/D.md#schema-DatatransferClusterManagerDto) | 未列为必填 | 未声明 |
| `alertGroups` | `{"type":"array","items":{"$ref":"#/components/schemas/AlertGroupDto"}}`<br>模型：[AlertGroupDto](../models/A.md#schema-AlertGroupDto) | 未列为必填 | 未声明 |
| `workerGroups` | `{"type":"array","items":{"$ref":"#/components/schemas/WorkerGroupDto"}}`<br>模型：[WorkerGroupDto](../models/W.md#schema-WorkerGroupDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "scopeJobIds": {
      "uniqueItems": true,
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "datasources": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferDatasourceDto"
      }
    },
    "parameters": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlParameterDto"
      }
    },
    "clusters": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferClusterManagerDto"
      }
    },
    "alertGroups": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/AlertGroupDto"
      }
    },
    "workerGroups": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/WorkerGroupDto"
      }
    }
  }
}
```


<a id="schema-BaseDataSaveRequest"></a>
## BaseDataSaveRequest

说明：Step3 基础数据保存请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"当前初始化向导修订 ID","format":"int64"}` | 是 | 当前初始化向导修订 ID |
| `lockVersion` | `{"type":"integer","description":"修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT","format":"int32"}` | 是 | 修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT |
| `datasources` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferDatasourceDto"}}`<br>模型：[DatatransferDatasourceDto](../models/D.md#schema-DatatransferDatasourceDto) | 未列为必填 | 未声明 |
| `parameters` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlParameterDto"}}`<br>模型：[EtlParameterDto](../models/E.md#schema-EtlParameterDto) | 未列为必填 | 未声明 |
| `clusters` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferClusterManagerDto"}}`<br>模型：[DatatransferClusterManagerDto](../models/D.md#schema-DatatransferClusterManagerDto) | 未列为必填 | 未声明 |
| `alertGroups` | `{"type":"array","items":{"$ref":"#/components/schemas/AlertGroupDto"}}`<br>模型：[AlertGroupDto](../models/A.md#schema-AlertGroupDto) | 未列为必填 | 未声明 |
| `workerGroups` | `{"type":"array","items":{"$ref":"#/components/schemas/WorkerGroupDto"}}`<br>模型：[WorkerGroupDto](../models/W.md#schema-WorkerGroupDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "lockVersion",
    "revisionId"
  ],
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "description": "当前初始化向导修订 ID",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "description": "修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT",
      "format": "int32"
    },
    "datasources": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferDatasourceDto"
      }
    },
    "parameters": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlParameterDto"
      }
    },
    "clusters": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferClusterManagerDto"
      }
    },
    "alertGroups": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/AlertGroupDto"
      }
    },
    "workerGroups": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/WorkerGroupDto"
      }
    }
  },
  "description": "Step3 基础数据保存请求"
}
```
