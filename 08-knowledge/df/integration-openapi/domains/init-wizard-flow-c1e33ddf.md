# INIT_WIZARD_FLOW

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-b21a2888bb5e"></a>
## POST /api/v1/init-wizard/self-check/risk-confirm

- operationId：`confirmSelfCheckRisk`
- 摘要：Step4 确认作业级自检风险
- 描述：风险确认绑定当前 selfCheckRunId、previewVersion 与 executionScopeHash
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| X-User-Name | header | False | 未声明 | `{"name":"X-User-Name","in":"header","required":false,"schema":{"type":"string","default":"system"}}` |

### 请求体

引用模型：[InitRiskConfirmRequest](../models/I.md#schema-InitRiskConfirmRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitRiskConfirmRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInteger](../models/R.md#schema-ResultInteger)

```json
{
  "409": {
    "description": "REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInteger"
        }
      }
    }
  }
}
```


<a id="op-82450f00caa4"></a>
## POST /api/v1/init-wizard/schedule/overrides/save

- operationId：`saveScheduleOverrides`
- 摘要：Step5 保存 Cron 覆盖值
- 描述：携带 revisionId 与 lockVersion；只递增 lockVersion，不递增 previewVersion
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[InitScheduleOverrideSaveRequest](../models/I.md#schema-InitScheduleOverrideSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitScheduleOverrideSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInteger](../models/R.md#schema-ResultInteger)

```json
{
  "409": {
    "description": "LOCK_VERSION_CONFLICT / REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInteger"
        }
      }
    }
  }
}
```


<a id="op-e5a26c317dd8"></a>
## POST /api/v1/init-wizard/save/start

- operationId：`startSave`
- 摘要：Step7 幂等启动最终保存
- 描述：请求只携带 revisionId 与 lockVersion；作业范围读取已确认快照，禁止提交 jobs
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |
| X-User-Name | header | False | 未声明 | `{"name":"X-User-Name","in":"header","required":false,"schema":{"type":"string","default":"system"}}` |

### 请求体

引用模型：[InitSaveStartRequest](../models/I.md#schema-InitSaveStartRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitSaveStartRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInitSaveStartResult](../models/R.md#schema-ResultInitSaveStartResult)

```json
{
  "409": {
    "description": "LOCK_VERSION_CONFLICT / SNAPSHOT_NOT_CONFIRMED / REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInitSaveStartResult"
        }
      }
    }
  }
}
```


<a id="op-2b5ef458e16d"></a>
## POST /api/v1/init-wizard/save/retry

- operationId：`retrySave`
- 摘要：Step7 重试失败作业或质控子项
- 描述：qcOnly=true 时只重试 FAILED 的质控子项
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[InitSaveRetryRequest](../models/I.md#schema-InitSaveRetryRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitSaveRetryRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultString](../models/R.md#schema-ResultString)

```json
{
  "409": {
    "description": "REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultString"
        }
      }
    }
  }
}
```


<a id="op-272d212bf784"></a>
## POST /api/v1/init-wizard/revision/abandon

- operationId：`abandonDraft`
- 摘要：放弃当前草稿
- 描述：携带 revisionId 与 lockVersion；停止待派发自检并清理修订输入与快照
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| X-User-Name | header | False | 未声明 | `{"name":"X-User-Name","in":"header","required":false,"schema":{"type":"string","default":"system"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| lockVersion | query | True | 未声明 | `{"name":"lockVersion","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultInitRevisionDto](../models/R.md#schema-ResultInitRevisionDto)

```json
{
  "409": {
    "description": "LOCK_VERSION_CONFLICT / REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInitRevisionDto"
        }
      }
    }
  }
}
```


<a id="op-edc15af5a9f9"></a>
## POST /api/v1/init-wizard/preview/jobs/query

- operationId：`queryPreviewJobs`
- 摘要：Step2 分页查询预览作业
- 描述：previewToken 与 resultHash 必须使用同一次预览计算返回的凭据对
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| previewToken | query | True | 未声明 | `{"name":"previewToken","in":"query","required":true,"schema":{"type":"string"}}` |
| resultHash | query | True | 未声明 | `{"name":"resultHash","in":"query","required":true,"schema":{"type":"string"}}` |
| category | query | False | 未声明 | `{"name":"category","in":"query","required":false,"schema":{"type":"string"}}` |
| pageNo | query | False | 未声明 | `{"name":"pageNo","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":1}}` |
| pageSize | query | False | 未声明 | `{"name":"pageSize","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":500}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultPreviewJobsPage](../models/R.md#schema-ResultPreviewJobsPage)

```json
{
  "409": {
    "description": "PREVIEW_VERSION_STALE / PREVIEW_RESULT_EXPIRED",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultPreviewJobsPage"
        }
      }
    }
  }
}
```


<a id="op-1e5845eb5c0e"></a>
## POST /api/v1/init-wizard/preview/confirm

- operationId：`confirmPreview`
- 摘要：Step2 确认预览
- 描述：revisionId 由查询参数提供；请求体携带 lockVersion、previewToken、resultHash 及用户取消选择的待部署 jobId
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| X-User-Name | header | False | 未声明 | `{"name":"X-User-Name","in":"header","required":false,"schema":{"type":"string","default":"system"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[InitSnapshotConfirmRequest](../models/I.md#schema-InitSnapshotConfirmRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitSnapshotConfirmRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultConfirmResult](../models/R.md#schema-ResultConfirmResult)

```json
{
  "409": {
    "description": "LOCK_VERSION_CONFLICT / PREVIEW_VERSION_STALE / PREVIEW_RESULT_EXPIRED / REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultConfirmResult"
        }
      }
    }
  }
}
```


<a id="op-d713853d7fc8"></a>
## POST /api/v1/init-wizard/preview/compute

- operationId：`computePreview`
- 摘要：Step2 完整预览计算
- 描述：返回 previewToken、resultHash、previewVersion 与分类统计
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | False | 未声明 | `{"name":"Authorization","in":"header","required":false,"schema":{"type":"string"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultPreviewComputeResultDto](../models/R.md#schema-ResultPreviewComputeResultDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultPreviewComputeResultDto"
        }
      }
    }
  }
}
```


<a id="op-337dcd955a15"></a>
## GET /api/v1/init-wizard/schedule/overrides

- operationId：`restoreScheduleOverrides`
- 摘要：Step5 查询 Cron 覆盖值
- 描述：未声明
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultListScheduleOverrideDto](../models/R.md#schema-ResultListScheduleOverrideDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultListScheduleOverrideDto"
        }
      }
    }
  }
}
```


<a id="op-fea979984bff"></a>
## GET /api/v1/init-wizard/save/progress

- operationId：`saveProgress`
- 摘要：Step7 查询最终保存进度
- 描述：按 revisionId 从数据库聚合，服务重启后仍可查询
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultInitSaveProgressDto](../models/R.md#schema-ResultInitSaveProgressDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInitSaveProgressDto"
        }
      }
    }
  }
}
```


<a id="op-3ea18b6ea9e4"></a>
## GET /api/v1/init-wizard/preview/jobs/{jobId}/tasks

- operationId：`taskDetails`
- 摘要：Step2 懒加载作业 task 详情
- 描述：按本次预览凭据展示 task 参与状态，不读取旧的已确认快照
- 标签：["INIT_WIZARD_FLOW"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| previewToken | query | True | 未声明 | `{"name":"previewToken","in":"query","required":true,"schema":{"type":"string"}}` |
| resultHash | query | True | 未声明 | `{"name":"resultHash","in":"query","required":true,"schema":{"type":"string"}}` |
| jobId | path | True | 未声明 | `{"name":"jobId","in":"path","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultListTaskLoadItemDto](../models/R.md#schema-ResultListTaskLoadItemDto)

```json
{
  "409": {
    "description": "PREVIEW_RESULT_EXPIRED",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultListTaskLoadItemDto"
        }
      }
    }
  }
}
```
