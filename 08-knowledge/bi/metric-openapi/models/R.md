# Schema 模型：R

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-59c6e29d4dc3"></a>
## ResultObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `repData` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `repMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statuscode` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "integer",
      "format": "int32"
    },
    "message": {
      "type": "string"
    },
    "repData": {
      "type": "object"
    },
    "repMsg": {
      "type": "string"
    },
    "statuscode": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "ResultObject"
}
```

<a id="schema-562681071c0c"></a>
## RoleIndicatorAddReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `roleName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCodes": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorId": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "roleId": {
      "type": "string"
    },
    "roleName": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "RoleIndicatorAddReq"
}
```

<a id="schema-c6ea2ca7b08c"></a>
## RoleIndicatorBatchSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `roleName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCodes": {
      "type": "string"
    },
    "roleId": {
      "type": "string"
    },
    "roleName": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "RoleIndicatorBatchSaveReq"
}
```

<a id="schema-8889d1ce8332"></a>
## RoleIndicatorQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorName": {
      "type": "string"
    },
    "roleId": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "RoleIndicatorQueryReq"
}
```

<a id="schema-d5759fc17bb8"></a>
## RoleIndicatorUpdateReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `filterDeptFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "filterDeptFlag": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorId": {
      "type": "string"
    },
    "roleId": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "RoleIndicatorUpdateReq"
}
```

<a id="schema-ad9c0a276860"></a>
## RoleSwitchReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `sourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "sourceId": {
      "type": "integer",
      "format": "int64"
    },
    "targetId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "RoleSwitchReq"
}
```

<a id="schema-d95c866a3a05"></a>
## RsCndExp

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rules` | `{"type":"array","items":{"originalRef":"Rules","$ref":"#/definitions/Rules"}}`<br>模型：[Rules](../models/R.md#schema-bb11a8e3f871) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "rules": {
      "type": "array",
      "items": {
        "originalRef": "Rules",
        "$ref": "#/definitions/Rules"
      }
    }
  },
  "title": "RsCndExp"
}
```

<a id="schema-f6ed1070bb78"></a>
## RsCndExp_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rules` | `{"type":"array","items":{"originalRef":"Rules_1","$ref":"#/definitions/Rules_1"}}`<br>模型：[Rules_1](../models/R.md#schema-f3d8e559649a) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "rules": {
      "type": "array",
      "items": {
        "originalRef": "Rules_1",
        "$ref": "#/definitions/Rules_1"
      }
    }
  },
  "title": "RsCndExp_1"
}
```

<a id="schema-598ea47ac04a"></a>
## RsOrders

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `order` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fieldName": {
      "type": "string"
    },
    "order": {
      "type": "string"
    }
  },
  "title": "RsOrders"
}
```

<a id="schema-7c696dcb8f5e"></a>
## RsOrders_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `order` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fieldName": {
      "type": "string"
    },
    "order": {
      "type": "string"
    }
  },
  "title": "RsOrders_1"
}
```

<a id="schema-bb11a8e3f871"></a>
## Rules

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `value` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "dimId": {
      "type": "string"
    },
    "fieldKey": {
      "type": "string"
    },
    "fieldName": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "value": {
      "type": "string"
    }
  },
  "title": "Rules"
}
```

<a id="schema-f3d8e559649a"></a>
## Rules_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `value` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fieldName": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    },
    "value": {
      "type": "string"
    }
  },
  "title": "Rules_1"
}
```
