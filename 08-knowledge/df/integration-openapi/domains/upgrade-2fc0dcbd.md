# UPGRADE

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-8368e209284e"></a>
## POST /api/v1/upgrade/saveUpgradeJob

- operationId：`saveUpgradeJob`
- 摘要：未声明
- 描述：未声明
- 标签：["UPGRADE"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[UpgradeJobDto](../models/U.md#schema-UpgradeJobDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/UpgradeJobDto"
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


<a id="op-45b3eb92e374"></a>
## POST /api/v1/upgrade/preLoadExcels

- operationId：`preLoadExcels`
- 摘要：未声明
- 描述：未声明
- 标签：["UPGRADE"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| files | query | True | 未声明 | `{"name":"files","in":"query","required":true,"schema":{"type":"array","items":{"type":"string","format":"binary"}}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[WinMvcResponseUpgradeJobDto](../models/W.md#schema-WinMvcResponseUpgradeJobDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseUpgradeJobDto"
        }
      }
    }
  }
}
```


<a id="op-83b5e156445a"></a>
## POST /api/v1/upgrade/adaptMetadataCase

- operationId：`adaptMetadataCase`
- 摘要：未声明
- 描述：未声明
- 标签：["UPGRADE"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MetadataCaseAdaptRequest](../models/M.md#schema-MetadataCaseAdaptRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MetadataCaseAdaptRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[WinMvcResponseMetadataCaseAdaptResult](../models/W.md#schema-WinMvcResponseMetadataCaseAdaptResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/WinMvcResponseMetadataCaseAdaptResult"
        }
      }
    }
  }
}
```
