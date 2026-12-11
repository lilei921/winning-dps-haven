# Schema 模型：I

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-IPageDkClusterManager"></a>
## IPageDkClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pages` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `current` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `records` | `{"type":"array","items":{"$ref":"#/components/schemas/DkClusterManager"}}`<br>模型：[DkClusterManager](../models/D.md#schema-DkClusterManager) | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `size` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pages": {
      "type": "integer",
      "format": "int64"
    },
    "current": {
      "type": "integer",
      "format": "int64"
    },
    "records": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkClusterManager"
      }
    },
    "total": {
      "type": "integer",
      "format": "int64"
    },
    "size": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-IPageDkDatasource"></a>
## IPageDkDatasource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pages` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `current` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `records` | `{"type":"array","items":{"$ref":"#/components/schemas/DkDatasource"}}`<br>模型：[DkDatasource](../models/D.md#schema-DkDatasource) | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `size` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pages": {
      "type": "integer",
      "format": "int64"
    },
    "current": {
      "type": "integer",
      "format": "int64"
    },
    "records": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkDatasource"
      }
    },
    "total": {
      "type": "integer",
      "format": "int64"
    },
    "size": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-IPageDkJobListItemDto"></a>
## IPageDkJobListItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pages` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `current` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `records` | `{"type":"array","items":{"$ref":"#/components/schemas/DkJobListItemDto"}}`<br>模型：[DkJobListItemDto](../models/D.md#schema-DkJobListItemDto) | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `size` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pages": {
      "type": "integer",
      "format": "int64"
    },
    "current": {
      "type": "integer",
      "format": "int64"
    },
    "records": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkJobListItemDto"
      }
    },
    "total": {
      "type": "integer",
      "format": "int64"
    },
    "size": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-InitRevisionCloseRequest"></a>
## InitRevisionCloseRequest

说明：显式关闭未完整修订请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"待关闭的修订 ID","format":"int64"}` | 是 | 待关闭的修订 ID |
| `lockVersion` | `{"type":"integer","description":"修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT","format":"int32"}` | 是 | 修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT |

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
      "description": "待关闭的修订 ID",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "description": "修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT",
      "format": "int32"
    }
  },
  "description": "显式关闭未完整修订请求"
}
```


<a id="schema-InitRevisionDraftRequest"></a>
## InitRevisionDraftRequest

说明：创建或恢复初始化向导草稿请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `targetPlatform` | `{"type":"string","description":"首次部署的主目标平台，例如 GP、SQLSERVER"}` | 未列为必填 | 首次部署的主目标平台，例如 GP、SQLSERVER |
| `envCode` | `{"type":"string","description":"部署环境编码；当前单点部署可为空"}` | 未列为必填 | 部署环境编码；当前单点部署可为空 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "targetPlatform": {
      "type": "string",
      "description": "首次部署的主目标平台，例如 GP、SQLSERVER"
    },
    "envCode": {
      "type": "string",
      "description": "部署环境编码；当前单点部署可为空"
    }
  },
  "description": "创建或恢复初始化向导草稿请求"
}
```


<a id="schema-InitRevisionDto"></a>
## InitRevisionDto

说明：初始化向导修订

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"修订 ID","format":"int64"}` | 未列为必填 | 修订 ID |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `envCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `revisionNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentRevisionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `mode` | `{"type":"string","enum":["INITIAL","COMPENSATION"]}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["DRAFT","ABANDONING","ABANDONED","RUNNING","PARTIAL","DEPLOYED","COMPLETED_NO_CHANGE","COMPLETED_WITH_WARNING","CLOSED_INCOMPLETE"]}` | 未列为必填 | 未声明 |
| `lockVersion` | `{"type":"integer","description":"当前乐观锁版本；后续写请求必须回传","format":"int32"}` | 未列为必填 | 当前乐观锁版本；后续写请求必须回传 |
| `previewVersion` | `{"type":"integer","description":"当前预览版本；筛选输入变化时递增","format":"int32"}` | 未列为必填 | 当前预览版本；筛选输入变化时递增 |
| `targetPlatform` | `{"type":"string","description":"本次部署选择的主目标平台"}` | 未列为必填 | 本次部署选择的主目标平台 |
| `knowledgeBaseline` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `runId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobTotal` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sealTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `hasConfirmedSnapshot` | `{"type":"boolean","description":"是否存在与当前 previewVersion 匹配的确认快照"}` | 未列为必填 | 是否存在与当前 previewVersion 匹配的确认快照 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "description": "修订 ID",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "envCode": {
      "type": "string"
    },
    "revisionNo": {
      "type": "integer",
      "format": "int32"
    },
    "parentRevisionId": {
      "type": "integer",
      "format": "int64"
    },
    "mode": {
      "type": "string",
      "enum": [
        "INITIAL",
        "COMPENSATION"
      ]
    },
    "status": {
      "type": "string",
      "enum": [
        "DRAFT",
        "ABANDONING",
        "ABANDONED",
        "RUNNING",
        "PARTIAL",
        "DEPLOYED",
        "COMPLETED_NO_CHANGE",
        "COMPLETED_WITH_WARNING",
        "CLOSED_INCOMPLETE"
      ]
    },
    "lockVersion": {
      "type": "integer",
      "description": "当前乐观锁版本；后续写请求必须回传",
      "format": "int32"
    },
    "previewVersion": {
      "type": "integer",
      "description": "当前预览版本；筛选输入变化时递增",
      "format": "int32"
    },
    "targetPlatform": {
      "type": "string",
      "description": "本次部署选择的主目标平台"
    },
    "knowledgeBaseline": {
      "type": "string"
    },
    "runId": {
      "type": "string"
    },
    "jobTotal": {
      "type": "integer",
      "format": "int32"
    },
    "sealTime": {
      "type": "string",
      "format": "date-time"
    },
    "hasConfirmedSnapshot": {
      "type": "boolean",
      "description": "是否存在与当前 previewVersion 匹配的确认快照"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    }
  },
  "description": "初始化向导修订"
}
```


<a id="schema-InitRevisionStatusDto"></a>
## InitRevisionStatusDto

说明：初始化向导入口状态

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `mode` | `{"type":"string","enum":["INITIAL","COMPENSATION"]}` | 未列为必填 | 未声明 |
| `baseline` | `{"$ref":"#/components/schemas/InitRevisionDto"}`<br>模型：[InitRevisionDto](../models/I.md#schema-InitRevisionDto) | 未列为必填 | 未声明 |
| `activeRevision` | `{"$ref":"#/components/schemas/InitRevisionDto"}`<br>模型：[InitRevisionDto](../models/I.md#schema-InitRevisionDto) | 未列为必填 | 未声明 |
| `canCreateNext` | `{"type":"boolean","description":"是否允许创建下一轮修订"}` | 未列为必填 | 是否允许创建下一轮修订 |
| `knowledgeBaseline` | `{"type":"string","description":"院端单版本知识库基线标识；当前固定为 SINGLETON"}` | 未列为必填 | 院端单版本知识库基线标识；当前固定为 SINGLETON |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "mode": {
      "type": "string",
      "enum": [
        "INITIAL",
        "COMPENSATION"
      ]
    },
    "baseline": {
      "$ref": "#/components/schemas/InitRevisionDto"
    },
    "activeRevision": {
      "$ref": "#/components/schemas/InitRevisionDto"
    },
    "canCreateNext": {
      "type": "boolean",
      "description": "是否允许创建下一轮修订"
    },
    "knowledgeBaseline": {
      "type": "string",
      "description": "院端单版本知识库基线标识；当前固定为 SINGLETON"
    }
  },
  "description": "初始化向导入口状态"
}
```


<a id="schema-InitRiskConfirmRequest"></a>
## InitRiskConfirmRequest

说明：Step4 作业级自检风险确认请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"当前修订 ID","format":"int64"}` | 是 | 当前修订 ID |
| `jobIds` | `{"type":"array","description":"确认承担风险的作业 ID 集合","items":{"type":"integer","description":"确认承担风险的作业 ID 集合","format":"int64"}}` | 是 | 确认承担风险的作业 ID 集合 |

完整 Schema：

```json
{
  "required": [
    "jobIds",
    "revisionId"
  ],
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "description": "当前修订 ID",
      "format": "int64"
    },
    "jobIds": {
      "type": "array",
      "description": "确认承担风险的作业 ID 集合",
      "items": {
        "type": "integer",
        "description": "确认承担风险的作业 ID 集合",
        "format": "int64"
      }
    }
  },
  "description": "Step4 作业级自检风险确认请求"
}
```


<a id="schema-InitRuleInfoItemDto"></a>
## InitRuleInfoItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `ruleType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `ruleName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `version` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srcDatabase` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tgtDatabase` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srcTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tgtTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorSystemCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `riskLevel` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `period` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `category` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "ruleType": {
      "type": "string"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "ruleName": {
      "type": "string"
    },
    "version": {
      "type": "string"
    },
    "srcDatabase": {
      "type": "string"
    },
    "tgtDatabase": {
      "type": "string"
    },
    "srcTable": {
      "type": "string"
    },
    "tgtTable": {
      "type": "string"
    },
    "fieldCode": {
      "type": "string"
    },
    "indicatorSystemCode": {
      "type": "string"
    },
    "groupName": {
      "type": "string"
    },
    "riskLevel": {
      "type": "string"
    },
    "targetId": {
      "type": "string"
    },
    "period": {
      "type": "string"
    },
    "category": {
      "type": "string"
    }
  }
}
```


<a id="schema-InitRuleInfoQueryDto"></a>
## InitRuleInfoQueryDto

说明：Step6 规则初始化信息查询请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"当前初始化向导修订 ID","format":"int64"}` | 是 | 当前初始化向导修订 ID |
| `ruleType` | `{"type":"string","description":"规则类型：1=数据量，2=内涵，3=指标"}` | 是 | 规则类型：1=数据量，2=内涵，3=指标 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskIds` | `{"type":"array","description":"可选任务 ID；仅用于缩小当前修订冻结的待部署 task 范围","items":{"type":"integer","description":"可选任务 ID；仅用于缩小当前修订冻结的待部署 task 范围","format":"int64"}}` | 未列为必填 | 可选任务 ID；仅用于缩小当前修订冻结的待部署 task 范围 |

完整 Schema：

```json
{
  "required": [
    "revisionId",
    "ruleType"
  ],
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "description": "当前初始化向导修订 ID",
      "format": "int64"
    },
    "ruleType": {
      "type": "string",
      "description": "规则类型：1=数据量，2=内涵，3=指标"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "taskIds": {
      "type": "array",
      "description": "可选任务 ID；仅用于缩小当前修订冻结的待部署 task 范围",
      "items": {
        "type": "integer",
        "description": "可选任务 ID；仅用于缩小当前修订冻结的待部署 task 范围",
        "format": "int64"
      }
    }
  },
  "description": "Step6 规则初始化信息查询请求"
}
```


<a id="schema-InitSaveJobProgressDto"></a>
## InitSaveJobProgressDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `category` | `{"type":"string","enum":["PENDING_DEPLOY","ALREADY_DEPLOYED","BLOCKED_JOB"]}` | 未列为必填 | 未声明 |
| `integrationDeployed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `execStatus` | `{"type":"string","enum":["NOT_EXECUTED","SUCCESS","ALREADY_DEPLOYED","JOB_SAVE_FAILED","QC_PENDING","ADAPTER_TOPIC_INVALID"]}` | 未列为必填 | 未声明 |
| `integrationStatus` | `{"type":"string","enum":["WRITTEN","NOT_WRITTEN","EXISTING"]}` | 未列为必填 | 未声明 |
| `scheduleStatus` | `{"type":"string","enum":["PENDING","SUCCESS","FAILED","SKIPPED"]}` | 未列为必填 | 未声明 |
| `blockReason` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `errorMessage` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `qcIndicatorStatus` | `{"type":"string","enum":["PENDING","SUCCESS","FAILED","SKIPPED"]}` | 未列为必填 | 未声明 |
| `qcDataVolumeStatus` | `{"type":"string","enum":["PENDING","SUCCESS","FAILED","SKIPPED"]}` | 未列为必填 | 未声明 |
| `qcConnotationStatus` | `{"type":"string","enum":["PENDING","SUCCESS","FAILED","SKIPPED"]}` | 未列为必填 | 未声明 |
| `qcErrorMessage` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "category": {
      "type": "string",
      "enum": [
        "PENDING_DEPLOY",
        "ALREADY_DEPLOYED",
        "BLOCKED_JOB"
      ]
    },
    "integrationDeployed": {
      "type": "boolean"
    },
    "execStatus": {
      "type": "string",
      "enum": [
        "NOT_EXECUTED",
        "SUCCESS",
        "ALREADY_DEPLOYED",
        "JOB_SAVE_FAILED",
        "QC_PENDING",
        "ADAPTER_TOPIC_INVALID"
      ]
    },
    "integrationStatus": {
      "type": "string",
      "enum": [
        "WRITTEN",
        "NOT_WRITTEN",
        "EXISTING"
      ]
    },
    "scheduleStatus": {
      "type": "string",
      "enum": [
        "PENDING",
        "SUCCESS",
        "FAILED",
        "SKIPPED"
      ]
    },
    "blockReason": {
      "type": "string"
    },
    "errorMessage": {
      "type": "string"
    },
    "qcIndicatorStatus": {
      "type": "string",
      "enum": [
        "PENDING",
        "SUCCESS",
        "FAILED",
        "SKIPPED"
      ]
    },
    "qcDataVolumeStatus": {
      "type": "string",
      "enum": [
        "PENDING",
        "SUCCESS",
        "FAILED",
        "SKIPPED"
      ]
    },
    "qcConnotationStatus": {
      "type": "string",
      "enum": [
        "PENDING",
        "SUCCESS",
        "FAILED",
        "SKIPPED"
      ]
    },
    "qcErrorMessage": {
      "type": "string"
    }
  }
}
```


<a id="schema-InitSaveProgressDto"></a>
## InitSaveProgressDto

说明：Step7 最终保存持久化进度；服务重启后仍可查询

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobs` | `{"type":"array","items":{"$ref":"#/components/schemas/InitSaveJobProgressDto"}}`<br>模型：[InitSaveJobProgressDto](../models/I.md#schema-InitSaveJobProgressDto) | 未列为必填 | 未声明 |
| `runId` | `{"type":"string","description":"本修订唯一运行标识"}` | 未列为必填 | 本修订唯一运行标识 |
| `revisionStatus` | `{"type":"string","description":"当前修订状态"}` | 未列为必填 | 当前修订状态 |
| `jobTotal` | `{"type":"integer","description":"确认快照内作业总数","format":"int32"}` | 未列为必填 | 确认快照内作业总数 |
| `success` | `{"type":"integer","description":"本次新写入现场 etl_job 的作业数","format":"int32"}` | 未列为必填 | 本次新写入现场 etl_job 的作业数 |
| `failed` | `{"type":"integer","description":"未写入且执行失败的作业数","format":"int32"}` | 未列为必填 | 未写入且执行失败的作业数 |
| `skipped` | `{"type":"integer","description":"现场已存在或本次跳过的作业数","format":"int32"}` | 未列为必填 | 现场已存在或本次跳过的作业数 |
| `notExecuted` | `{"type":"integer","description":"尚未写入且未发生保存失败的作业数（含阻断）","format":"int32"}` | 未列为必填 | 尚未写入且未发生保存失败的作业数（含阻断） |
| `qcPending` | `{"type":"integer","description":"业务保存成功但质控仍待处理的作业数","format":"int32"}` | 未列为必填 | 业务保存成功但质控仍待处理的作业数 |
| `remainingCount` | `{"type":"integer","description":"未写入作业数，等于 failed + notExecuted","format":"int32"}` | 未列为必填 | 未写入作业数，等于 failed + notExecuted |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/InitSaveJobProgressDto"
      }
    },
    "runId": {
      "type": "string",
      "description": "本修订唯一运行标识"
    },
    "revisionStatus": {
      "type": "string",
      "description": "当前修订状态"
    },
    "jobTotal": {
      "type": "integer",
      "description": "确认快照内作业总数",
      "format": "int32"
    },
    "success": {
      "type": "integer",
      "description": "本次新写入现场 etl_job 的作业数",
      "format": "int32"
    },
    "failed": {
      "type": "integer",
      "description": "未写入且执行失败的作业数",
      "format": "int32"
    },
    "skipped": {
      "type": "integer",
      "description": "现场已存在或本次跳过的作业数",
      "format": "int32"
    },
    "notExecuted": {
      "type": "integer",
      "description": "尚未写入且未发生保存失败的作业数（含阻断）",
      "format": "int32"
    },
    "qcPending": {
      "type": "integer",
      "description": "业务保存成功但质控仍待处理的作业数",
      "format": "int32"
    },
    "remainingCount": {
      "type": "integer",
      "description": "未写入作业数，等于 failed + notExecuted",
      "format": "int32"
    }
  },
  "description": "Step7 最终保存持久化进度；服务重启后仍可查询"
}
```


<a id="schema-InitSaveRetryRequest"></a>
## InitSaveRetryRequest

说明：Step7 失败作业或质控子项重试请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"当前修订 ID","format":"int64"}` | 是 | 当前修订 ID |
| `qcOnly` | `{"type":"boolean","description":"true 时只重试 FAILED 的质控子项"}` | 未列为必填 | true 时只重试 FAILED 的质控子项 |
| `jobIds` | `{"type":"array","description":"限定重试的作业 ID；为空表示全部当前可重试项","items":{"type":"integer","description":"限定重试的作业 ID；为空表示全部当前可重试项","format":"int64"}}` | 未列为必填 | 限定重试的作业 ID；为空表示全部当前可重试项 |

完整 Schema：

```json
{
  "required": [
    "revisionId"
  ],
  "type": "object",
  "properties": {
    "revisionId": {
      "type": "integer",
      "description": "当前修订 ID",
      "format": "int64"
    },
    "qcOnly": {
      "type": "boolean",
      "description": "true 时只重试 FAILED 的质控子项"
    },
    "jobIds": {
      "type": "array",
      "description": "限定重试的作业 ID；为空表示全部当前可重试项",
      "items": {
        "type": "integer",
        "description": "限定重试的作业 ID；为空表示全部当前可重试项",
        "format": "int64"
      }
    }
  },
  "description": "Step7 失败作业或质控子项重试请求"
}
```


<a id="schema-InitSaveStartRequest"></a>
## InitSaveStartRequest

说明：Step7 幂等最终保存请求；执行范围只读取已确认快照

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"待保存的修订 ID","format":"int64"}` | 是 | 待保存的修订 ID |
| `lockVersion` | `{"type":"integer","description":"修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT","format":"int32"}` | 是 | 修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT |
| `jobs` | `{"type":"array","description":"已废弃；必须为空，保存范围由确认快照决定","deprecated":true,"items":{"type":"object","description":"已废弃；必须为空，保存范围由确认快照决定","deprecated":true}}` | 未列为必填 | 已废弃；必须为空，保存范围由确认快照决定 |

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
      "description": "待保存的修订 ID",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "description": "修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT",
      "format": "int32"
    },
    "jobs": {
      "type": "array",
      "description": "已废弃；必须为空，保存范围由确认快照决定",
      "deprecated": true,
      "items": {
        "type": "object",
        "description": "已废弃；必须为空，保存范围由确认快照决定",
        "deprecated": true
      }
    }
  },
  "description": "Step7 幂等最终保存请求；执行范围只读取已确认快照"
}
```


<a id="schema-InitSaveStartResult"></a>
## InitSaveStartResult

说明：Step7 最终保存幂等启动结果

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `runId` | `{"type":"string","description":"本修订唯一运行标识；无新增完成时可为空"}` | 未列为必填 | 本修订唯一运行标识；无新增完成时可为空 |
| `revisionStatus` | `{"type":"string","description":"当前修订状态"}` | 未列为必填 | 当前修订状态 |
| `alreadyRunning` | `{"type":"boolean","description":"是否命中已存在的运行实例"}` | 未列为必填 | 是否命中已存在的运行实例 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "runId": {
      "type": "string",
      "description": "本修订唯一运行标识；无新增完成时可为空"
    },
    "revisionStatus": {
      "type": "string",
      "description": "当前修订状态"
    },
    "alreadyRunning": {
      "type": "boolean",
      "description": "是否命中已存在的运行实例"
    }
  },
  "description": "Step7 最终保存幂等启动结果"
}
```


<a id="schema-InitScheduleOverrideSaveRequest"></a>
## InitScheduleOverrideSaveRequest

说明：Step5 Cron 覆盖值保存请求；不递增 previewVersion

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"当前修订 ID","format":"int64"}` | 是 | 当前修订 ID |
| `lockVersion` | `{"type":"integer","description":"修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT","format":"int32"}` | 是 | 修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT |
| `overrides` | `{"type":"array","description":"作业 Cron 覆盖清单","items":{"$ref":"#/components/schemas/ScheduleOverrideDto"}}`<br>模型：[ScheduleOverrideDto](../models/S.md#schema-ScheduleOverrideDto) | 未列为必填 | 作业 Cron 覆盖清单 |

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
      "description": "当前修订 ID",
      "format": "int64"
    },
    "lockVersion": {
      "type": "integer",
      "description": "修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT",
      "format": "int32"
    },
    "overrides": {
      "type": "array",
      "description": "作业 Cron 覆盖清单",
      "items": {
        "$ref": "#/components/schemas/ScheduleOverrideDto"
      }
    }
  },
  "description": "Step5 Cron 覆盖值保存请求；不递增 previewVersion"
}
```


<a id="schema-InitSnapshotConfirmRequest"></a>
## InitSnapshotConfirmRequest

说明：Step2 预览确认请求；确认的必须是用户最后一次看到的完整预览结果

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `previewToken` | `{"type":"string","description":"预览计算返回的短期凭据；缓存丢失后必须重新预览"}` | 是 | 预览计算返回的短期凭据；缓存丢失后必须重新预览 |
| `resultHash` | `{"type":"string","description":"预览完整结果哈希；与 previewToken 成对校验"}` | 是 | 预览完整结果哈希；与 previewToken 成对校验 |
| `lockVersion` | `{"type":"integer","description":"修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT","format":"int32"}` | 是 | 修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT |
| `excludedPendingJobIds` | `{"type":"array","description":"用户在 Step2 取消选择的待部署 jobId；空集合表示默认全选","items":{"type":"integer","description":"用户在 Step2 取消选择的待部署 jobId；空集合表示默认全选","format":"int64"}}` | 未列为必填 | 用户在 Step2 取消选择的待部署 jobId；空集合表示默认全选 |

完整 Schema：

```json
{
  "required": [
    "lockVersion",
    "previewToken",
    "resultHash"
  ],
  "type": "object",
  "properties": {
    "previewToken": {
      "type": "string",
      "description": "预览计算返回的短期凭据；缓存丢失后必须重新预览"
    },
    "resultHash": {
      "type": "string",
      "description": "预览完整结果哈希；与 previewToken 成对校验"
    },
    "lockVersion": {
      "type": "integer",
      "description": "修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT",
      "format": "int32"
    },
    "excludedPendingJobIds": {
      "type": "array",
      "description": "用户在 Step2 取消选择的待部署 jobId；空集合表示默认全选",
      "items": {
        "type": "integer",
        "description": "用户在 Step2 取消选择的待部署 jobId；空集合表示默认全选",
        "format": "int64"
      }
    }
  },
  "description": "Step2 预览确认请求；确认的必须是用户最后一次看到的完整预览结果"
}
```


<a id="schema-InitWizardEnvDto"></a>
## InitWizardEnvDto

说明：Step1 环境登记草稿；保存时携带修订 ID 与乐观锁版本

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `revisionId` | `{"type":"integer","description":"当前初始化向导修订 ID","format":"int64"}` | 是 | 当前初始化向导修订 ID |
| `lockVersion` | `{"type":"integer","description":"当前修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT","format":"int32"}` | 是 | 当前修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT |
| `conditions` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvConditionItemDto"}}`<br>模型：[EnvConditionItemDto](../models/E.md#schema-EnvConditionItemDto) | 未列为必填 | 未声明 |
| `excludedSystemCodes` | `{"type":"array","readOnly":true,"items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `systems` | `{"type":"array","items":{"$ref":"#/components/schemas/EnvSystemItemDto"}}`<br>模型：[EnvSystemItemDto](../models/E.md#schema-EnvSystemItemDto) | 未列为必填 | 未声明 |
| `menuMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/MinimumDeliveryMenuVo"}}`<br>模型：[MinimumDeliveryMenuVo](../models/M.md#schema-MinimumDeliveryMenuVo) | 未列为必填 | 未声明 |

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
      "description": "当前修订乐观锁版本；冲突返回 LOCK_VERSION_CONFLICT",
      "format": "int32"
    },
    "conditions": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvConditionItemDto"
      }
    },
    "excludedSystemCodes": {
      "type": "array",
      "readOnly": true,
      "items": {
        "type": "string"
      }
    },
    "systems": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EnvSystemItemDto"
      }
    },
    "menuMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/MinimumDeliveryMenuVo"
      }
    }
  },
  "description": "Step1 环境登记草稿；保存时携带修订 ID 与乐观锁版本"
}
```


<a id="schema-InitWizardEnvSaveResultDto"></a>
## InitWizardEnvSaveResultDto

说明：Step1 环境登记保存后的修订版本

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `lockVersion` | `{"type":"integer","description":"保存后的乐观锁版本","format":"int32"}` | 未列为必填 | 保存后的乐观锁版本 |
| `previewVersion` | `{"type":"integer","description":"保存后的预览版本；筛选输入变化时递增","format":"int32"}` | 未列为必填 | 保存后的预览版本；筛选输入变化时递增 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "lockVersion": {
      "type": "integer",
      "description": "保存后的乐观锁版本",
      "format": "int32"
    },
    "previewVersion": {
      "type": "integer",
      "description": "保存后的预览版本；筛选输入变化时递增",
      "format": "int32"
    }
  },
  "description": "Step1 环境登记保存后的修订版本"
}
```
