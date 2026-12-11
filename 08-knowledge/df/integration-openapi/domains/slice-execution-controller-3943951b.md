# slice-execution-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-e805f049c8aa"></a>
## POST /api/v1/schedule/executeOnceBySlices

- operationId：`executeOnceBySlices`
- 摘要：未声明
- 描述：未声明
- 标签：["slice-execution-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[SliceExecutionRequest](../models/S.md#schema-SliceExecutionRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/SliceExecutionRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseSliceExecutionCreateResponse](../models/W.md#schema-WinMvcResponseSliceExecutionCreateResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSliceExecutionCreateResponse"
        }
      }
    }
  }
}
```


<a id="op-acf2012ad59d"></a>
## GET /api/v1/schedule/slicePlans/{planId}

- operationId：`getSlicePlan`
- 摘要：未声明
- 描述：未声明
- 标签：["slice-execution-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| planId | path | True | 未声明 | `{"name":"planId","in":"path","required":true,"schema":{"type":"string"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseSlicePlanResponse](../models/W.md#schema-WinMvcResponseSlicePlanResponse)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseSlicePlanResponse"
        }
      }
    }
  }
}
```
