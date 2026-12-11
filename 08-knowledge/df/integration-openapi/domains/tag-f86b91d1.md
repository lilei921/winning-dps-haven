# 作业共享管理

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-3b497656ab8d"></a>
## POST /api/v1/job/saveJobShares

- operationId：`saveJobShares`
- 摘要：未声明
- 描述：未声明
- 标签：["作业共享管理"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[JobShareRequest](../models/J.md#schema-JobShareRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "request": {
            "$ref": "#/components/schemas/JobShareRequest"
          },
          "userName": {
            "type": "string"
          }
        }
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponse](../models/W.md#schema-WinMvcResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponse"
        }
      }
    }
  }
}
```


<a id="op-453468384666"></a>
## GET /api/v1/job/getJobShares

- operationId：`getJobShares`
- 摘要：未声明
- 描述：未声明
- 标签：["作业共享管理"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| jobId | query | True | 未声明 | `{"name":"jobId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseListEtlJobShare](../models/W.md#schema-WinMvcResponseListEtlJobShare)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseListEtlJobShare"
        }
      }
    }
  }
}
```
