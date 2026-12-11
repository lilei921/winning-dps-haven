# MIGRATION

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-2d86bf780739"></a>
## POST /api/v1/migrate/trigger

- operationId：`migrate`
- 摘要：未声明
- 描述：未声明
- 标签：["MIGRATION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MigrateDto](../models/M.md#schema-MigrateDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MigrateDto"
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


<a id="op-dc12429362c5"></a>
## POST /api/v1/migrate/odrJobs

- operationId：`getOdrJobs`
- 摘要：未声明
- 描述：未声明
- 标签：["MIGRATION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

引用模型：[MigrateDto](../models/M.md#schema-MigrateDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MigrateDto"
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


<a id="op-6afbd59192d9"></a>
## POST /api/v1/migrate/log

- operationId：`migrate_1`
- 摘要：未声明
- 描述：未声明
- 标签：["MIGRATION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| migrateId | query | True | 未声明 | `{"name":"migrateId","in":"query","required":true,"schema":{"type":"string"}}` |
| skipLineNum | query | True | 未声明 | `{"name":"skipLineNum","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |
| limit | query | True | 未声明 | `{"name":"limit","in":"query","required":true,"schema":{"type":"integer","format":"int32"}}` |

### 请求体

OpenAPI 未声明。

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


<a id="op-1065be31f507"></a>
## POST /api/v1/migrate/dfJobs

- operationId：`getDfJobs`
- 摘要：未声明
- 描述：未声明
- 标签：["MIGRATION"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[MigrateDto](../models/M.md#schema-MigrateDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/MigrateDto"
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
