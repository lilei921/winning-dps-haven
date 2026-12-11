# Schema 模型：P

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-PageResult"></a>
## PageResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `totalElements` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `content` | `{"type":"object"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "totalElements": {
      "type": "integer",
      "format": "int64"
    },
    "content": {
      "type": "object"
    }
  }
}
```


<a id="schema-PageSet"></a>
## PageSet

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
| `content` | `{"type":"array","items":{"type":"object"}}` | 未列为必填 | 未声明 |
| `totalElements` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `totalPages` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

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
        "type": "object"
      }
    },
    "totalElements": {
      "type": "integer",
      "format": "int64"
    },
    "totalPages": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-ParameterDto"></a>
## ParameterDto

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
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `task` | `{"$ref":"#/components/schemas/EtlTask"}`<br>模型：[EtlTask](../models/E.md#schema-EtlTask) | 未列为必填 | 未声明 |
| `job` | `{"$ref":"#/components/schemas/EtlJob"}`<br>模型：[EtlJob](../models/E.md#schema-EtlJob) | 未列为必填 | 未声明 |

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
    "orgName": {
      "type": "string"
    },
    "task": {
      "$ref": "#/components/schemas/EtlTask"
    },
    "job": {
      "$ref": "#/components/schemas/EtlJob"
    }
  }
}
```


<a id="schema-PlatformVo"></a>
## PlatformVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `sysId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "sysId": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "code": {
      "type": "string"
    }
  }
}
```


<a id="schema-PreviewComputeResultDto"></a>
## PreviewComputeResultDto

说明：Step2 完整预览计算结果

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `previewToken` | `{"type":"string","description":"分页与确认使用的短期预览凭据"}` | 是 | 分页与确认使用的短期预览凭据 |
| `resultHash` | `{"type":"string","description":"完整预览结果哈希；分页和确认必须原样回传"}` | 是 | 完整预览结果哈希；分页和确认必须原样回传 |
| `previewVersion` | `{"type":"integer","description":"计算时的修订预览版本；输入变化后旧结果失效","format":"int32"}` | 是 | 计算时的修订预览版本；输入变化后旧结果失效 |
| `statistics` | `{"$ref":"#/components/schemas/PreviewStatisticsDto"}`<br>模型：[PreviewStatisticsDto](../models/P.md#schema-PreviewStatisticsDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "previewToken",
    "previewVersion",
    "resultHash"
  ],
  "type": "object",
  "properties": {
    "previewToken": {
      "type": "string",
      "description": "分页与确认使用的短期预览凭据"
    },
    "resultHash": {
      "type": "string",
      "description": "完整预览结果哈希；分页和确认必须原样回传"
    },
    "previewVersion": {
      "type": "integer",
      "description": "计算时的修订预览版本；输入变化后旧结果失效",
      "format": "int32"
    },
    "statistics": {
      "$ref": "#/components/schemas/PreviewStatisticsDto"
    }
  },
  "description": "Step2 完整预览计算结果"
}
```


<a id="schema-PreviewDto"></a>
## PreviewDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobSubmitState` | `{"type":"string","enum":["SUBMITTING","SUBMITTED","JOB_EXISTS","FAILED"]}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `error` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"type":"object","additionalProperties":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `doneState` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `doneWithNoSuccess` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "key": {
      "type": "string"
    },
    "jobSubmitState": {
      "type": "string",
      "enum": [
        "SUBMITTING",
        "SUBMITTED",
        "JOB_EXISTS",
        "FAILED"
      ]
    },
    "jobId": {
      "type": "string"
    },
    "error": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "type": "object",
        "additionalProperties": {
          "type": "object"
        }
      }
    },
    "doneState": {
      "type": "boolean"
    },
    "doneWithNoSuccess": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-PreviewFunctionDto"></a>
## PreviewFunctionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `menuId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetTables` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `noJobReason` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "menuId": {
      "type": "string"
    },
    "menuName": {
      "type": "string"
    },
    "targetTables": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "noJobReason": {
      "type": "string"
    }
  }
}
```


<a id="schema-PreviewJobDto"></a>
## PreviewJobDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `category` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `integrationDeployed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `scheduleTaskStates` | `{"type":"object","additionalProperties":{"type":"string","enum":["ENABLED","PENDING_ENABLE","MISSING_SCHEDULE"]}}` | 未列为必填 | 未声明 |
| `blockReason` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectedTaskIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `executionScopeHash` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "string"
    },
    "jobName": {
      "type": "string"
    },
    "category": {
      "type": "string"
    },
    "integrationDeployed": {
      "type": "boolean"
    },
    "scheduleTaskStates": {
      "type": "object",
      "additionalProperties": {
        "type": "string",
        "enum": [
          "ENABLED",
          "PENDING_ENABLE",
          "MISSING_SCHEDULE"
        ]
      }
    },
    "blockReason": {
      "type": "string"
    },
    "selectedTaskIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "executionScopeHash": {
      "type": "string"
    }
  }
}
```


<a id="schema-PreviewJobsPage"></a>
## PreviewJobsPage

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `total` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `jobs` | `{"type":"array","items":{"$ref":"#/components/schemas/PreviewJobDto"}}`<br>模型：[PreviewJobDto](../models/P.md#schema-PreviewJobDto) | 未列为必填 | 未声明 |
| `functions` | `{"type":"array","items":{"$ref":"#/components/schemas/PreviewFunctionDto"}}`<br>模型：[PreviewFunctionDto](../models/P.md#schema-PreviewFunctionDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "total": {
      "type": "integer",
      "format": "int32"
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "jobs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/PreviewJobDto"
      }
    },
    "functions": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/PreviewFunctionDto"
      }
    }
  }
}
```


<a id="schema-PreviewStatisticsDto"></a>
## PreviewStatisticsDto

说明：PENDING_DEPLOY、ALREADY_DEPLOYED、BLOCKED_JOB 分类统计

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pendingDeploy` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pendingEnableJobs` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pendingEnableTasks` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `alreadyDeployed` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `blocked` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `noJobRequired` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pendingDeploy": {
      "type": "integer",
      "format": "int32"
    },
    "pendingEnableJobs": {
      "type": "integer",
      "format": "int32"
    },
    "pendingEnableTasks": {
      "type": "integer",
      "format": "int32"
    },
    "alreadyDeployed": {
      "type": "integer",
      "format": "int32"
    },
    "blocked": {
      "type": "integer",
      "format": "int32"
    },
    "noJobRequired": {
      "type": "integer",
      "format": "int32"
    }
  },
  "description": "PENDING_DEPLOY、ALREADY_DEPLOYED、BLOCKED_JOB 分类统计"
}
```


<a id="schema-ProcessDefinition"></a>
## ProcessDefinition

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `version` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `globalParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `globalParamList` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `globalParamMap` | `{"type":"object","additionalProperties":{"type":"string"}}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scheduleReleaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `schedule` | `{"$ref":"#/components/schemas/Schedule"}`<br>模型：[Schedule](../models/S.md#schema-Schedule) | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `modifyBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executionType` | `{"type":"string","enum":["PARALLEL","SERIAL_WAIT","SERIAL_DISCARD","SERIAL_PRIORITY"]}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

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
    "releaseState": {
      "type": "string",
      "enum": [
        "OFFLINE",
        "ONLINE",
        "GOINGOFFLINE"
      ]
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "description": {
      "type": "string"
    },
    "globalParams": {
      "type": "string"
    },
    "globalParamList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "globalParamMap": {
      "type": "object",
      "additionalProperties": {
        "type": "string"
      }
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "flag": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "userId": {
      "type": "integer",
      "format": "int64"
    },
    "userName": {
      "type": "string"
    },
    "projectName": {
      "type": "string"
    },
    "locations": {
      "type": "string"
    },
    "scheduleReleaseState": {
      "type": "string",
      "enum": [
        "OFFLINE",
        "ONLINE",
        "GOINGOFFLINE"
      ]
    },
    "schedule": {
      "$ref": "#/components/schemas/Schedule"
    },
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "modifyBy": {
      "type": "string"
    },
    "warningGroupId": {
      "type": "integer",
      "format": "int64"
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
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-ProcessInstance"></a>
## ProcessInstance

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processDefinitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["WorkflowExecutionStatus{code=0, desc='submit success'}","WorkflowExecutionStatus{code=1, desc='running'}","WorkflowExecutionStatus{code=2, desc='ready pause'}","WorkflowExecutionStatus{code=3, desc='pause'}","WorkflowExecutionStatus{code=4, desc='ready stop'}","WorkflowExecutionStatus{code=5, desc='stop'}","WorkflowExecutionStatus{code=6, desc='failure'}","WorkflowExecutionStatus{code=7, desc='success'}","WorkflowExecutionStatus{code=12, desc='delay execution'}","WorkflowExecutionStatus{code=14, desc='serial wait'}","WorkflowExecutionStatus{code=15, desc='ready block'}","WorkflowExecutionStatus{code=16, desc='block'}","WorkflowExecutionStatus{code=17, desc='wait to run'}"]}` | 未列为必填 | 未声明 |
| `stateHistory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stateDescList` | `{"type":"array","items":{"$ref":"#/components/schemas/StateDesc"}}`<br>模型：[StateDesc](../models/S.md#schema-StateDesc) | 未列为必填 | 未声明 |
| `recovery` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `runTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinition` | `{"$ref":"#/components/schemas/ProcessDefinition"}`<br>模型：[ProcessDefinition](../models/P.md#schema-ProcessDefinition) | 未列为必填 | 未声明 |
| `commandType` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |
| `commandParam` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDependType` | `{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}` | 未列为必填 | 未声明 |
| `maxTryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `commandStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `globalParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dagData` | `{"$ref":"#/components/schemas/DagData"}`<br>模型：[DagData](../models/D.md#schema-DagData) | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isSubProcess` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `historyCmd` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependenceScheduleTimes` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextProcessInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `restartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `testFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `blocked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `complementData` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `cmdTypeIfComplement` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "processDefinitionCode": {
      "type": "string"
    },
    "processDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "state": {
      "type": "string",
      "enum": [
        "WorkflowExecutionStatus{code=0, desc='submit success'}",
        "WorkflowExecutionStatus{code=1, desc='running'}",
        "WorkflowExecutionStatus{code=2, desc='ready pause'}",
        "WorkflowExecutionStatus{code=3, desc='pause'}",
        "WorkflowExecutionStatus{code=4, desc='ready stop'}",
        "WorkflowExecutionStatus{code=5, desc='stop'}",
        "WorkflowExecutionStatus{code=6, desc='failure'}",
        "WorkflowExecutionStatus{code=7, desc='success'}",
        "WorkflowExecutionStatus{code=12, desc='delay execution'}",
        "WorkflowExecutionStatus{code=14, desc='serial wait'}",
        "WorkflowExecutionStatus{code=15, desc='ready block'}",
        "WorkflowExecutionStatus{code=16, desc='block'}",
        "WorkflowExecutionStatus{code=17, desc='wait to run'}"
      ]
    },
    "stateHistory": {
      "type": "string"
    },
    "stateDescList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/StateDesc"
      }
    },
    "recovery": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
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
    "runTimes": {
      "type": "integer",
      "format": "int32"
    },
    "name": {
      "type": "string"
    },
    "host": {
      "type": "string"
    },
    "processDefinition": {
      "$ref": "#/components/schemas/ProcessDefinition"
    },
    "commandType": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    },
    "commandParam": {
      "type": "string"
    },
    "taskDependType": {
      "type": "string",
      "enum": [
        "TASK_ONLY",
        "TASK_PRE",
        "TASK_POST"
      ]
    },
    "maxTryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "failureStrategy": {
      "type": "string",
      "enum": [
        "END",
        "CONTINUE"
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
    "scheduleTime": {
      "type": "string",
      "format": "date-time"
    },
    "commandStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "globalParams": {
      "type": "string"
    },
    "dagData": {
      "$ref": "#/components/schemas/DagData"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "executorName": {
      "type": "string"
    },
    "tenantCode": {
      "type": "string"
    },
    "queue": {
      "type": "string"
    },
    "isSubProcess": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "locations": {
      "type": "string"
    },
    "historyCmd": {
      "type": "string"
    },
    "dependenceScheduleTimes": {
      "type": "string"
    },
    "duration": {
      "type": "string"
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
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "varPool": {
      "type": "string"
    },
    "nextProcessInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "restartTime": {
      "type": "string",
      "format": "date-time"
    },
    "testFlag": {
      "type": "integer",
      "format": "int32"
    },
    "etlJobId": {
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
    "shareOrgNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "blocked": {
      "type": "boolean"
    },
    "complementData": {
      "type": "boolean"
    },
    "cmdTypeIfComplement": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    }
  }
}
```


<a id="schema-ProcessInstanceVo"></a>
## ProcessInstanceVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processDefinitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["WorkflowExecutionStatus{code=0, desc='submit success'}","WorkflowExecutionStatus{code=1, desc='running'}","WorkflowExecutionStatus{code=2, desc='ready pause'}","WorkflowExecutionStatus{code=3, desc='pause'}","WorkflowExecutionStatus{code=4, desc='ready stop'}","WorkflowExecutionStatus{code=5, desc='stop'}","WorkflowExecutionStatus{code=6, desc='failure'}","WorkflowExecutionStatus{code=7, desc='success'}","WorkflowExecutionStatus{code=12, desc='delay execution'}","WorkflowExecutionStatus{code=14, desc='serial wait'}","WorkflowExecutionStatus{code=15, desc='ready block'}","WorkflowExecutionStatus{code=16, desc='block'}","WorkflowExecutionStatus{code=17, desc='wait to run'}"]}` | 未列为必填 | 未声明 |
| `stateHistory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stateDescList` | `{"type":"array","items":{"$ref":"#/components/schemas/StateDesc"}}`<br>模型：[StateDesc](../models/S.md#schema-StateDesc) | 未列为必填 | 未声明 |
| `recovery` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `runTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinition` | `{"$ref":"#/components/schemas/ProcessDefinition"}`<br>模型：[ProcessDefinition](../models/P.md#schema-ProcessDefinition) | 未列为必填 | 未声明 |
| `commandType` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |
| `commandParam` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDependType` | `{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}` | 未列为必填 | 未声明 |
| `maxTryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `commandStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `globalParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dagData` | `{"$ref":"#/components/schemas/DagData"}`<br>模型：[DagData](../models/D.md#schema-DagData) | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isSubProcess` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `historyCmd` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependenceScheduleTimes` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextProcessInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `restartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `testFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `childs` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskInstanceVo"}}`<br>模型：[TaskInstanceVo](../models/T.md#schema-TaskInstanceVo) | 未列为必填 | 未声明 |
| `blocked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `complementData` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `cmdTypeIfComplement` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "processDefinitionCode": {
      "type": "string"
    },
    "processDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "state": {
      "type": "string",
      "enum": [
        "WorkflowExecutionStatus{code=0, desc='submit success'}",
        "WorkflowExecutionStatus{code=1, desc='running'}",
        "WorkflowExecutionStatus{code=2, desc='ready pause'}",
        "WorkflowExecutionStatus{code=3, desc='pause'}",
        "WorkflowExecutionStatus{code=4, desc='ready stop'}",
        "WorkflowExecutionStatus{code=5, desc='stop'}",
        "WorkflowExecutionStatus{code=6, desc='failure'}",
        "WorkflowExecutionStatus{code=7, desc='success'}",
        "WorkflowExecutionStatus{code=12, desc='delay execution'}",
        "WorkflowExecutionStatus{code=14, desc='serial wait'}",
        "WorkflowExecutionStatus{code=15, desc='ready block'}",
        "WorkflowExecutionStatus{code=16, desc='block'}",
        "WorkflowExecutionStatus{code=17, desc='wait to run'}"
      ]
    },
    "stateHistory": {
      "type": "string"
    },
    "stateDescList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/StateDesc"
      }
    },
    "recovery": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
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
    "runTimes": {
      "type": "integer",
      "format": "int32"
    },
    "name": {
      "type": "string"
    },
    "host": {
      "type": "string"
    },
    "processDefinition": {
      "$ref": "#/components/schemas/ProcessDefinition"
    },
    "commandType": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    },
    "commandParam": {
      "type": "string"
    },
    "taskDependType": {
      "type": "string",
      "enum": [
        "TASK_ONLY",
        "TASK_PRE",
        "TASK_POST"
      ]
    },
    "maxTryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "failureStrategy": {
      "type": "string",
      "enum": [
        "END",
        "CONTINUE"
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
    "scheduleTime": {
      "type": "string",
      "format": "date-time"
    },
    "commandStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "globalParams": {
      "type": "string"
    },
    "dagData": {
      "$ref": "#/components/schemas/DagData"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "executorName": {
      "type": "string"
    },
    "tenantCode": {
      "type": "string"
    },
    "queue": {
      "type": "string"
    },
    "isSubProcess": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "locations": {
      "type": "string"
    },
    "historyCmd": {
      "type": "string"
    },
    "dependenceScheduleTimes": {
      "type": "string"
    },
    "duration": {
      "type": "string"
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
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "varPool": {
      "type": "string"
    },
    "nextProcessInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "restartTime": {
      "type": "string",
      "format": "date-time"
    },
    "testFlag": {
      "type": "integer",
      "format": "int32"
    },
    "etlJobId": {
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
    "shareOrgNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "childs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskInstanceVo"
      }
    },
    "blocked": {
      "type": "boolean"
    },
    "complementData": {
      "type": "boolean"
    },
    "cmdTypeIfComplement": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    }
  }
}
```


<a id="schema-ProcessTaskRelation"></a>
## ProcessTaskRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processDefinitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `preTaskCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `preTaskVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `postTaskCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `postTaskVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `conditionType` | `{"type":"string","enum":["NONE","JUDGE","DELAY"]}` | 未列为必填 | 未声明 |
| `conditionParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "processDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "processDefinitionCode": {
      "type": "string"
    },
    "preTaskCode": {
      "type": "string"
    },
    "preTaskVersion": {
      "type": "integer",
      "format": "int32"
    },
    "postTaskCode": {
      "type": "string"
    },
    "postTaskVersion": {
      "type": "integer",
      "format": "int32"
    },
    "conditionType": {
      "type": "string",
      "enum": [
        "NONE",
        "JUDGE",
        "DELAY"
      ]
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
    }
  }
}
```


<a id="schema-ProfileResponseDruidPoolHealthResponse"></a>
## ProfileResponseDruidPoolHealthResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DruidPoolHealthResponse"}`<br>模型：[DruidPoolHealthResponse](../models/D.md#schema-DruidPoolHealthResponse) | 未列为必填 | 未声明 |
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
    "message": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/DruidPoolHealthResponse"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ProfileResponseJvmStatus"></a>
## ProfileResponseJvmStatus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/JvmStatus"}`<br>模型：[JvmStatus](../models/J.md#schema-JvmStatus) | 未列为必填 | 未声明 |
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
    "message": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/JvmStatus"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ProfileResponseListDruidActiveConnectionStatus"></a>
## ProfileResponseListDruidActiveConnectionStatus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DruidActiveConnectionStatus"}}`<br>模型：[DruidActiveConnectionStatus](../models/D.md#schema-DruidActiveConnectionStatus) | 未列为必填 | 未声明 |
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
    "message": {
      "type": "string"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DruidActiveConnectionStatus"
      }
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ProfileResponseMapStringObject"></a>
## ProfileResponseMapStringObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object","additionalProperties":{"type":"object"}}` | 未列为必填 | 未声明 |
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
    "message": {
      "type": "string"
    },
    "data": {
      "type": "object",
      "additionalProperties": {
        "type": "object"
      }
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ProfileResponseString"></a>
## ProfileResponseString

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "message": {
      "type": "string"
    },
    "data": {
      "type": "string"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ProfileResponseThreadPoolHealthResponse"></a>
## ProfileResponseThreadPoolHealthResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/ThreadPoolHealthResponse"}`<br>模型：[ThreadPoolHealthResponse](../models/T.md#schema-ThreadPoolHealthResponse) | 未列为必填 | 未声明 |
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
    "message": {
      "type": "string"
    },
    "data": {
      "$ref": "#/components/schemas/ThreadPoolHealthResponse"
    },
    "success": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-Property"></a>
## Property

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `prop` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `direct` | `{"type":"string","enum":["IN","OUT"]}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string","enum":["VARCHAR","INTEGER","LONG","FLOAT","DOUBLE","DATE","TIME","TIMESTAMP","BOOLEAN","LIST","FILE"]}` | 未列为必填 | 未声明 |
| `value` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "prop": {
      "type": "string"
    },
    "direct": {
      "type": "string",
      "enum": [
        "IN",
        "OUT"
      ]
    },
    "type": {
      "type": "string",
      "enum": [
        "VARCHAR",
        "INTEGER",
        "LONG",
        "FLOAT",
        "DOUBLE",
        "DATE",
        "TIME",
        "TIMESTAMP",
        "BOOLEAN",
        "LIST",
        "FILE"
      ]
    },
    "value": {
      "type": "string"
    }
  }
}
```
