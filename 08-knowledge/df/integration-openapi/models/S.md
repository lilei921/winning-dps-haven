# Schema 模型：S

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-Schedule"></a>
## Schedule

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processDefinitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `projectName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `definitionDescription` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `timezoneId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `crontab` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"string","enum":["OFFLINE","ONLINE","GOINGOFFLINE"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `environmentName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "string"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "processDefinitionCode": {
      "type": "string"
    },
    "processDefinitionName": {
      "type": "string"
    },
    "projectName": {
      "type": "string"
    },
    "definitionDescription": {
      "type": "string"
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
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "userId": {
      "type": "integer",
      "format": "int64"
    },
    "userName": {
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
    "environmentName": {
      "type": "string"
    }
  }
}
```


<a id="schema-ScheduleCronConf"></a>
## ScheduleCronConf

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `second` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `minute` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hour` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `day` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `month` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `week` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `year` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "second": {
      "type": "string"
    },
    "minute": {
      "type": "string"
    },
    "hour": {
      "type": "string"
    },
    "day": {
      "type": "string"
    },
    "month": {
      "type": "string"
    },
    "week": {
      "type": "string"
    },
    "year": {
      "type": "string"
    }
  }
}
```


<a id="schema-ScheduleJobDto"></a>
## ScheduleJobDto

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
| `job` | `{"$ref":"#/components/schemas/JobDetail"}`<br>模型：[JobDetail](../models/J.md#schema-JobDetail) | 未列为必填 | 未声明 |
| `parentSchedule` | `{"$ref":"#/components/schemas/EtlScheduleJob"}`<br>模型：[EtlScheduleJob](../models/E.md#schema-EtlScheduleJob) | 未列为必填 | 未声明 |
| `scheduleTasks` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleTaskDto"}}`<br>模型：[ScheduleTaskDto](../models/S.md#schema-ScheduleTaskDto) | 未列为必填 | 未声明 |
| `relations` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlScheduleRelation"}}`<br>模型：[EtlScheduleRelation](../models/E.md#schema-EtlScheduleRelation) | 未列为必填 | 未声明 |
| `checkOnline` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `runType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `releaseCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `successCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `commandParam` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDependType` | `{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}` | 未列为必填 | 未声明 |
| `startJobNode` | `{"$ref":"#/components/schemas/ScheduleJobDto"}`<br>模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto) | 未列为必填 | 未声明 |
| `startTaskNode` | `{"$ref":"#/components/schemas/ScheduleTaskDto"}`<br>模型：[ScheduleTaskDto](../models/S.md#schema-ScheduleTaskDto) | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |
| `testLimit` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `shared` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `editable` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"type":"object"}}` | 未列为必填 | 未声明 |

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
    },
    "job": {
      "$ref": "#/components/schemas/JobDetail"
    },
    "parentSchedule": {
      "$ref": "#/components/schemas/EtlScheduleJob"
    },
    "scheduleTasks": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleTaskDto"
      }
    },
    "relations": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlScheduleRelation"
      }
    },
    "checkOnline": {
      "type": "integer",
      "format": "int32"
    },
    "runType": {
      "type": "integer",
      "format": "int32"
    },
    "total": {
      "type": "integer",
      "format": "int64"
    },
    "releaseCount": {
      "type": "integer",
      "format": "int64"
    },
    "successCount": {
      "type": "integer",
      "format": "int64"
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
    "startJobNode": {
      "$ref": "#/components/schemas/ScheduleJobDto"
    },
    "startTaskNode": {
      "$ref": "#/components/schemas/ScheduleTaskDto"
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
    "testLimit": {
      "type": "integer",
      "format": "int32"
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
    "shared": {
      "type": "boolean"
    },
    "editable": {
      "type": "boolean"
    },
    "children": {
      "type": "array",
      "items": {
        "type": "object"
      }
    }
  }
}
```


<a id="schema-ScheduleJobItemDto"></a>
## ScheduleJobItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `scheduleJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `businessSystems` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executionMode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `useCron` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `crontab` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `integrationExistFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "scheduleJobId": {
      "type": "integer",
      "format": "int64"
    },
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
    "name": {
      "type": "string"
    },
    "executionMode": {
      "type": "string"
    },
    "useCron": {
      "type": "integer",
      "format": "int32"
    },
    "crontab": {
      "type": "string"
    },
    "integrationExistFlag": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-ScheduleJobList"></a>
## ScheduleJobList

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `releaseFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scheduleJobs` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleJobDto"}}`<br>模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "releaseFlag": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "scheduleJobs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleJobDto"
      }
    }
  }
}
```


<a id="schema-ScheduleOverrideDto"></a>
## ScheduleOverrideDto

说明：作业 Cron 覆盖清单

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `scheduleJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `crontab` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "scheduleJobId": {
      "type": "integer",
      "format": "int64"
    },
    "crontab": {
      "type": "string"
    }
  },
  "description": "作业 Cron 覆盖清单"
}
```


<a id="schema-SchedulePreviewDto"></a>
## SchedulePreviewDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `schedules` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleJobItemDto"}}`<br>模型：[ScheduleJobItemDto](../models/S.md#schema-ScheduleJobItemDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "schedules": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleJobItemDto"
      }
    }
  }
}
```


<a id="schema-ScheduleTaskDto"></a>
## ScheduleTaskDto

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
| `topicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleJob` | `{"$ref":"#/components/schemas/EtlScheduleJob"}`<br>模型：[EtlScheduleJob](../models/E.md#schema-EtlScheduleJob) | 未列为必填 | 未声明 |
| `task` | `{"oneOf":[{"$ref":"#/components/schemas/TaskDetail"},{"$ref":"#/components/schemas/TaskDataxDto"},{"$ref":"#/components/schemas/TaskDfDto"},{"$ref":"#/components/schemas/TaskProcedureDto"},{"$ref":"#/components/schemas/TaskShellDto"},{"$ref":"#/components/schemas/TaskSqlDto"}]}`<br>模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto) | 未列为必填 | 未声明 |
| `jobRun` | `{"$ref":"#/components/schemas/DatatransferJobRun"}`<br>模型：[DatatransferJobRun](../models/D.md#schema-DatatransferJobRun) | 未列为必填 | 未声明 |
| `checkOnline` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `supportScn` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `checkInspection` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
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
    },
    "topicId": {
      "type": "integer",
      "format": "int64"
    },
    "scheduleJob": {
      "$ref": "#/components/schemas/EtlScheduleJob"
    },
    "task": {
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
    },
    "jobRun": {
      "$ref": "#/components/schemas/DatatransferJobRun"
    },
    "checkOnline": {
      "type": "integer",
      "format": "int32"
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "supportScn": {
      "type": "integer",
      "format": "int32"
    },
    "checkInspection": {
      "type": "integer",
      "format": "int32"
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


<a id="schema-SelfCheckProgressDto"></a>
## SelfCheckProgressDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `running` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `scopeChanged` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `cancelled` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pendingCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `jobs` | `{"type":"array","items":{"$ref":"#/components/schemas/JobCheckResultDto"}}`<br>模型：[JobCheckResultDto](../models/J.md#schema-JobCheckResultDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "running": {
      "type": "boolean"
    },
    "scopeChanged": {
      "type": "boolean"
    },
    "cancelled": {
      "type": "boolean"
    },
    "pendingCount": {
      "type": "integer",
      "format": "int32"
    },
    "jobs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/JobCheckResultDto"
      }
    }
  }
}
```


<a id="schema-SelfCheckTaskLogDto"></a>
## SelfCheckTaskLogDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `taskInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["TaskExecutionStatus{code=0, desc='submit success'}","TaskExecutionStatus{code=1, desc='running'}","TaskExecutionStatus{code=3, desc='pause'}","TaskExecutionStatus{code=5, desc='stop'}","TaskExecutionStatus{code=6, desc='failure'}","TaskExecutionStatus{code=7, desc='success'}","TaskExecutionStatus{code=8, desc='need fault tolerance'}","TaskExecutionStatus{code=9, desc='kill'}","TaskExecutionStatus{code=12, desc='delay execution'}","TaskExecutionStatus{code=13, desc='forced success'}","TaskExecutionStatus{code=17, desc='dispatch'}","TaskExecutionStatus{code=16, desc='dispatch failure'}"]}` | 未列为必填 | 未声明 |
| `lineNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "taskInstanceId": {
      "type": "integer",
      "format": "int64"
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


<a id="schema-Server"></a>
## Server

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `zkDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `resInfo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `lastHeartbeatTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int32"
    },
    "host": {
      "type": "string"
    },
    "port": {
      "type": "integer",
      "format": "int32"
    },
    "zkDirectory": {
      "type": "string"
    },
    "resInfo": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "lastHeartbeatTime": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-SliceExecutionCreateResponse"></a>
## SliceExecutionCreateResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `planId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["CREATED","WAITING_INSTANCE","RUNNING","SUCCESS","FAILED","UNKNOWN"]}` | 未列为必填 | 未声明 |
| `sliceCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `effectiveStartTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `effectiveEndTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sliceDays` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "planId": {
      "type": "string"
    },
    "status": {
      "type": "string",
      "enum": [
        "CREATED",
        "WAITING_INSTANCE",
        "RUNNING",
        "SUCCESS",
        "FAILED",
        "UNKNOWN"
      ]
    },
    "sliceCount": {
      "type": "integer",
      "format": "int32"
    },
    "effectiveStartTs": {
      "type": "integer",
      "format": "int64"
    },
    "effectiveEndTs": {
      "type": "integer",
      "format": "int64"
    },
    "sliceDays": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-SliceExecutionRequest"></a>
## SliceExecutionRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `scheduleJobId` | `{"type":"integer","format":"int64"}` | 是 | 未声明 |
| `scheduleTaskIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 是 | 未声明 |
| `taskDependType` | `{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}` | 是 | 未声明 |
| `startTs` | `{"type":"integer","format":"int64"}` | 是 | 未声明 |
| `endTs` | `{"type":"integer","format":"int64"}` | 是 | 未声明 |
| `sliceDays` | `{"maximum":7,"minimum":1,"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startParams` | `{"type":"object","additionalProperties":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "endTs",
    "scheduleJobId",
    "scheduleTaskIds",
    "startTs",
    "taskDependType"
  ],
  "type": "object",
  "properties": {
    "scheduleJobId": {
      "type": "integer",
      "format": "int64"
    },
    "scheduleTaskIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "taskDependType": {
      "type": "string",
      "enum": [
        "TASK_ONLY",
        "TASK_PRE",
        "TASK_POST"
      ]
    },
    "startTs": {
      "type": "integer",
      "format": "int64"
    },
    "endTs": {
      "type": "integer",
      "format": "int64"
    },
    "sliceDays": {
      "maximum": 7,
      "minimum": 1,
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
    "timeout": {
      "type": "integer",
      "format": "int32"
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
    "startParams": {
      "type": "object",
      "additionalProperties": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-SlicePlanResponse"></a>
## SlicePlanResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `planId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["CREATED","WAITING_INSTANCE","RUNNING","SUCCESS","FAILED","UNKNOWN"]}` | 未列为必填 | 未声明 |
| `totalSlices` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `completedSlices` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `currentSliceIndex` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `currentStartTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `currentEndTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `triggerCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `errorMessage` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `updatedAt` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "planId": {
      "type": "string"
    },
    "status": {
      "type": "string",
      "enum": [
        "CREATED",
        "WAITING_INSTANCE",
        "RUNNING",
        "SUCCESS",
        "FAILED",
        "UNKNOWN"
      ]
    },
    "totalSlices": {
      "type": "integer",
      "format": "int32"
    },
    "completedSlices": {
      "type": "integer",
      "format": "int32"
    },
    "currentSliceIndex": {
      "type": "integer",
      "format": "int32"
    },
    "currentStartTs": {
      "type": "integer",
      "format": "int64"
    },
    "currentEndTs": {
      "type": "integer",
      "format": "int64"
    },
    "triggerCode": {
      "type": "integer",
      "format": "int64"
    },
    "processInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "errorMessage": {
      "type": "string"
    },
    "createdAt": {
      "type": "integer",
      "format": "int64"
    },
    "updatedAt": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-StateDesc"></a>
## StateDesc

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `time` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["WorkflowExecutionStatus{code=0, desc='submit success'}","WorkflowExecutionStatus{code=1, desc='running'}","WorkflowExecutionStatus{code=2, desc='ready pause'}","WorkflowExecutionStatus{code=3, desc='pause'}","WorkflowExecutionStatus{code=4, desc='ready stop'}","WorkflowExecutionStatus{code=5, desc='stop'}","WorkflowExecutionStatus{code=6, desc='failure'}","WorkflowExecutionStatus{code=7, desc='success'}","WorkflowExecutionStatus{code=12, desc='delay execution'}","WorkflowExecutionStatus{code=14, desc='serial wait'}","WorkflowExecutionStatus{code=15, desc='ready block'}","WorkflowExecutionStatus{code=16, desc='block'}","WorkflowExecutionStatus{code=17, desc='wait to run'}"]}` | 未列为必填 | 未声明 |
| `desc` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "time": {
      "type": "string",
      "format": "date-time"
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
    "desc": {
      "type": "string"
    }
  }
}
```


<a id="schema-Summary"></a>
## Summary

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `totalPoolSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `totalThreadSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `totalActiveThreadSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deadlockPools` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `totalQueueSize` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `deadlockThreads` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `highestPressurePool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `problemPools` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `starvationPools` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "totalPoolSize": {
      "type": "integer",
      "format": "int32"
    },
    "totalThreadSize": {
      "type": "integer",
      "format": "int32"
    },
    "totalActiveThreadSize": {
      "type": "integer",
      "format": "int32"
    },
    "deadlockPools": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "totalQueueSize": {
      "type": "integer",
      "format": "int64"
    },
    "deadlockThreads": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "highestPressurePool": {
      "type": "string"
    },
    "problemPools": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "starvationPools": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-SwaggerActivateOutputDTO"></a>
## SwaggerActivateOutputDTO

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `duration` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `expireTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `identifier` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "duration": {
      "type": "integer",
      "format": "int32"
    },
    "expireTime": {
      "type": "integer",
      "format": "int64"
    },
    "message": {
      "type": "string"
    },
    "identifier": {
      "type": "string"
    }
  }
}
```


<a id="schema-SwaggerStatusOutputDTO"></a>
## SwaggerStatusOutputDTO

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `activated` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `expireTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `remainingSeconds` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `identifier` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `accessControlEnabled` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `remainingTimeDisplay` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "activated": {
      "type": "boolean"
    },
    "expireTime": {
      "type": "integer",
      "format": "int64"
    },
    "remainingSeconds": {
      "type": "integer",
      "format": "int64"
    },
    "identifier": {
      "type": "string"
    },
    "message": {
      "type": "string"
    },
    "accessControlEnabled": {
      "type": "boolean"
    },
    "remainingTimeDisplay": {
      "type": "string"
    }
  }
}
```


<a id="schema-SwitchParameters"></a>
## SwitchParameters

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `localParams` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `varPool` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `dependRelation` | `{"type":"string","enum":["AND","OR"]}` | 未列为必填 | 未声明 |
| `relation` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextNode` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `resultConditionLocation` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dependTaskList` | `{"type":"array","items":{"$ref":"#/components/schemas/SwitchResultVo"}}`<br>模型：[SwitchResultVo](../models/S.md#schema-SwitchResultVo) | 未列为必填 | 未声明 |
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
    "dependRelation": {
      "type": "string",
      "enum": [
        "AND",
        "OR"
      ]
    },
    "relation": {
      "type": "string"
    },
    "nextNode": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "resultConditionLocation": {
      "type": "integer",
      "format": "int32"
    },
    "dependTaskList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/SwitchResultVo"
      }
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


<a id="schema-SwitchResultVo"></a>
## SwitchResultVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextNode` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "nextNode": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-SysDictData"></a>
## SysDictData

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dictCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dictSort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dictLabel` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dictValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dictType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `cssClass` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `listClass` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDefault` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dictCode": {
      "type": "integer",
      "format": "int64"
    },
    "dictSort": {
      "type": "integer",
      "format": "int32"
    },
    "dictLabel": {
      "type": "string"
    },
    "dictValue": {
      "type": "string"
    },
    "dictType": {
      "type": "string"
    },
    "cssClass": {
      "type": "string"
    },
    "listClass": {
      "type": "string"
    },
    "isDefault": {
      "type": "string"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-SysOrg"></a>
## SysOrg

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sysOrgCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgLogo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentOrg` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `hospitalLevel` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `alias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `telphone` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fax` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `address` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `postcode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentOrgCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "sysOrgCode": {
      "type": "string"
    },
    "orgCode": {
      "type": "string"
    },
    "orgName": {
      "type": "string"
    },
    "orgType": {
      "type": "string"
    },
    "orgLogo": {
      "type": "string"
    },
    "parentOrg": {
      "type": "integer",
      "format": "int64"
    },
    "hospitalLevel": {
      "type": "string"
    },
    "alias": {
      "type": "string"
    },
    "telphone": {
      "type": "string"
    },
    "fax": {
      "type": "string"
    },
    "address": {
      "type": "string"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "postcode": {
      "type": "string"
    },
    "parentOrgCode": {
      "type": "string"
    }
  }
}
```
