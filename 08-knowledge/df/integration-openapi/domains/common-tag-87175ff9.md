# COMMON_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-208ce78e9559"></a>
## POST /api/v1/common/getWorkflowExecutionStatus

- operationId：`getWorkflowExecutionStatus`
- 摘要：未声明
- 描述：未声明
- 标签：["COMMON_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```


<a id="op-6ab98a247c7d"></a>
## POST /api/v1/common/getTaskExecutionStatus

- operationId：`getTaskExecutionStatus`
- 摘要：未声明
- 描述：未声明
- 标签：["COMMON_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```


<a id="op-acd36d737e93"></a>
## POST /api/v1/common/getStreamTaskExecutionStatus

- operationId：`getStreamTaskExecutionStatus`
- 摘要：未声明
- 描述：未声明
- 标签：["COMMON_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```


<a id="op-9943579ec2ad"></a>
## GET /api/v1/common/getEngineJobJson/{appLink}

- operationId：`getEngineJobJson`
- 摘要：未声明
- 描述：未声明
- 标签：["COMMON_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| appLink | path | True | 未声明 | `{"name":"appLink","in":"path","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponsePageResult](../models/W.md#schema-WinMvcResponsePageResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponsePageResult"
        }
      }
    }
  }
}
```
