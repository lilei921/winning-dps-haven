# Schema 模型：U

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-UdfFuncParameters"></a>
## UdfFuncParameters

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/AbstractResourceParameters"
    },
    {
      "type": "object",
      "properties": {
        "id": {
          "type": "integer",
          "format": "int64"
        },
        "userId": {
          "type": "integer",
          "format": "int64"
        },
        "funcName": {
          "type": "string"
        },
        "className": {
          "type": "string"
        },
        "argTypes": {
          "type": "string"
        },
        "database": {
          "type": "string"
        },
        "description": {
          "type": "string"
        },
        "resourceId": {
          "type": "integer",
          "format": "int64"
        },
        "resourceName": {
          "type": "string"
        },
        "type": {
          "type": "string",
          "enum": [
            "HIVE",
            "SPARK"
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
        "UDF": {
          "type": "string"
        }
      }
    }
  ]
}
```


<a id="schema-UpgradeJobDto"></a>
## UpgradeJobDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `mergedDatasourceList` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferDatasourceDto"}}`<br>模型：[DatatransferDatasourceDto](../models/D.md#schema-DatatransferDatasourceDto) | 未列为必填 | 未声明 |
| `datasourceList` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferDatasourceDto"}}`<br>模型：[DatatransferDatasourceDto](../models/D.md#schema-DatatransferDatasourceDto) | 未列为必填 | 未声明 |
| `topicList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTopicDto"}}`<br>模型：[EtlTopicDto](../models/E.md#schema-EtlTopicDto) | 未列为必填 | 未声明 |
| `parameterGroupList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlParameterGroupDto"}}`<br>模型：[EtlParameterGroupDto](../models/E.md#schema-EtlParameterGroupDto) | 未列为必填 | 未声明 |
| `productList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlProductDto"}}`<br>模型：[EtlProductDto](../models/E.md#schema-EtlProductDto) | 未列为必填 | 未声明 |
| `workerGroupList` | `{"type":"array","items":{"$ref":"#/components/schemas/WorkerGroupDto"}}`<br>模型：[WorkerGroupDto](../models/W.md#schema-WorkerGroupDto) | 未列为必填 | 未声明 |
| `tenantList` | `{"type":"array","items":{"$ref":"#/components/schemas/TenantDto"}}`<br>模型：[TenantDto](../models/T.md#schema-TenantDto) | 未列为必填 | 未声明 |
| `firmConfigList` | `{"type":"array","items":{"$ref":"#/components/schemas/DkFirmConfigDto"}}`<br>模型：[DkFirmConfigDto](../models/D.md#schema-DkFirmConfigDto) | 未列为必填 | 未声明 |
| `sysConfigList` | `{"type":"array","items":{"$ref":"#/components/schemas/DkSysConfigDto"}}`<br>模型：[DkSysConfigDto](../models/D.md#schema-DkSysConfigDto) | 未列为必填 | 未声明 |
| `clusterList` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferClusterManagerDto"}}`<br>模型：[DatatransferClusterManagerDto](../models/D.md#schema-DatatransferClusterManagerDto) | 未列为必填 | 未声明 |
| `etlConfigList` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlConfigDto"}}`<br>模型：[EtlConfigDto](../models/E.md#schema-EtlConfigDto) | 未列为必填 | 未声明 |
| `alertGroupList` | `{"type":"array","items":{"$ref":"#/components/schemas/AlertGroupDto"}}`<br>模型：[AlertGroupDto](../models/A.md#schema-AlertGroupDto) | 未列为必填 | 未声明 |
| `jobRunList` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferJobRunDto"}}`<br>模型：[DatatransferJobRunDto](../models/D.md#schema-DatatransferJobRunDto) | 未列为必填 | 未声明 |
| `jobList` | `{"type":"array","items":{"$ref":"#/components/schemas/JobDetail"}}`<br>模型：[JobDetail](../models/J.md#schema-JobDetail) | 未列为必填 | 未声明 |
| `scheduleJobList` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleJobDto"}}`<br>模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto) | 未列为必填 | 未声明 |
| `taskGroupList` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskGroupDto"}}`<br>模型：[TaskGroupDto](../models/T.md#schema-TaskGroupDto) | 未列为必填 | 未声明 |
| `refreshMeta` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "mergedDatasourceList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferDatasourceDto"
      }
    },
    "datasourceList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferDatasourceDto"
      }
    },
    "topicList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTopicDto"
      }
    },
    "parameterGroupList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlParameterGroupDto"
      }
    },
    "productList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlProductDto"
      }
    },
    "workerGroupList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/WorkerGroupDto"
      }
    },
    "tenantList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TenantDto"
      }
    },
    "firmConfigList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkFirmConfigDto"
      }
    },
    "sysConfigList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkSysConfigDto"
      }
    },
    "clusterList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferClusterManagerDto"
      }
    },
    "etlConfigList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlConfigDto"
      }
    },
    "alertGroupList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/AlertGroupDto"
      }
    },
    "jobRunList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferJobRunDto"
      }
    },
    "jobList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/JobDetail"
      }
    },
    "scheduleJobList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleJobDto"
      }
    },
    "taskGroupList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskGroupDto"
      }
    },
    "refreshMeta": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```
