# INIT_WIZARD_REVISION

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-0837c19318bc"></a>
## POST /api/v1/init-wizard/revision/draft

- operationId：`draft`
- 摘要：创建或恢复活动草稿
- 描述：同机构环境存在活动草稿时幂等返回；否则按 MAX(revision_no) + 1 创建
- 标签：["INIT_WIZARD_REVISION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| X-User-Name | header | False | 未声明 | `{"name":"X-User-Name","in":"header","required":false,"schema":{"type":"string","default":"system"}}` |

### 请求体

引用模型：[InitRevisionDraftRequest](../models/I.md#schema-InitRevisionDraftRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitRevisionDraftRequest"
      }
    }
  }
}
```


### 响应

引用模型：[ResultInitRevisionDto](../models/R.md#schema-ResultInitRevisionDto)

```json
{
  "409": {
    "description": "REVISION_STATE_CONFLICT",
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


<a id="op-94840e871164"></a>
## POST /api/v1/init-wizard/revision/close-incomplete

- operationId：`closeIncomplete`
- 摘要：显式关闭未完整修订
- 描述：携带 revisionId 与 lockVersion；CLOSED_INCOMPLETE 可作为后续补偿基线
- 标签：["INIT_WIZARD_REVISION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[InitRevisionCloseRequest](../models/I.md#schema-InitRevisionCloseRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitRevisionCloseRequest"
      }
    }
  },
  "required": true
}
```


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


<a id="op-5244128dbde6"></a>
## GET /api/v1/init-wizard/revision/target-platform/version

- operationId：`knowledgeVersion`
- 摘要：未声明
- 描述：未声明
- 标签：["INIT_WIZARD_REVISION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| targetPlatform | query | True | 未声明 | `{"name":"targetPlatform","in":"query","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultString](../models/R.md#schema-ResultString)

```json
{
  "200": {
    "description": "OK",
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


<a id="op-028d7fd6ac47"></a>
## GET /api/v1/init-wizard/revision/status

- operationId：`status`
- 摘要：查询当前修订状态
- 描述：返回最近基线、活动修订、模式、知识库基线与是否允许创建下一修订
- 标签：["INIT_WIZARD_REVISION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultInitRevisionStatusDto](../models/R.md#schema-ResultInitRevisionStatusDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInitRevisionStatusDto"
        }
      }
    }
  }
}
```
