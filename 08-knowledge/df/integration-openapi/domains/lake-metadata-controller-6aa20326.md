# lake-metadata-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-221ab99dc5fb"></a>
## POST /api/v1/job/lakeMetadata/tables

- operationId：`tables`
- 摘要：未声明
- 描述：未声明
- 标签：["lake-metadata-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[LakeMetadataRequest](../models/L.md#schema-LakeMetadataRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/LakeMetadataRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseLakeMetadataPageDto](../models/W.md#schema-WinMvcResponseLakeMetadataPageDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseLakeMetadataPageDto"
        }
      }
    }
  }
}
```


<a id="op-a5f5a554440f"></a>
## POST /api/v1/job/lakeMetadata/summary

- operationId：`summary`
- 摘要：未声明
- 描述：未声明
- 标签：["lake-metadata-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[LakeMetadataRequest](../models/L.md#schema-LakeMetadataRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/LakeMetadataRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseLakeMetadataSummaryDto](../models/W.md#schema-WinMvcResponseLakeMetadataSummaryDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseLakeMetadataSummaryDto"
        }
      }
    }
  }
}
```


<a id="op-05ef8b1b8b4a"></a>
## POST /api/v1/job/lakeMetadata/refresh

- operationId：`refresh`
- 摘要：未声明
- 描述：未声明
- 标签：["lake-metadata-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[LakeMetadataRequest](../models/L.md#schema-LakeMetadataRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/LakeMetadataRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseLakeMetadataRefreshResultDto](../models/W.md#schema-WinMvcResponseLakeMetadataRefreshResultDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseLakeMetadataRefreshResultDto"
        }
      }
    }
  }
}
```
