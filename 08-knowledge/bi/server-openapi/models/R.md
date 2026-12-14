# Schema 模型：R

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-03f426df4ce5"></a>
## RedHouseLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `buttonName` | `{"type":"string","description":"按钮名称"}` | 未列为必填 | 按钮名称 |
| `clickId` | `{"type":"string","description":"点击唯一ID"}` | 是 | 点击唯一ID |
| `companyIp` | `{"type":"string","description":"电脑IP"}` | 未列为必填 | 电脑IP |
| `companyMac` | `{"type":"string","description":"电脑MAC"}` | 未列为必填 | 电脑MAC |
| `companyName` | `{"type":"string","description":"电脑名称"}` | 未列为必填 | 电脑名称 |
| `hospitalSOID` | `{"type":"string","description":"医院代码"}` | 是 | 医院代码 |
| `menuId` | `{"type":"string","description":"菜单ID"}` | 是 | 菜单ID |
| `menuName` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |
| `operationTime` | `{"type":"string","description":"操作时间yyyy-MM-dd HH:mm:ss"}` | 是 | 操作时间yyyy-MM-dd HH:mm:ss |
| `produceSource` | `{"type":"string","description":"数据-产品来源"}` | 是 | 数据-产品来源 |
| `request` | `{"type":"string","description":"请求入参"}` | 未列为必填 | 请求入参 |
| `response` | `{"type":"string","description":"请求出参"}` | 未列为必填 | 请求出参 |
| `status` | `{"type":"string","description":"请求状态"}` | 未列为必填 | 请求状态 |
| `systemId` | `{"type":"string","description":"系统ID"}` | 是 | 系统ID |
| `systemName` | `{"type":"string","description":"系统名称"}` | 未列为必填 | 系统名称 |
| `url` | `{"type":"string","description":"请求接口"}` | 未列为必填 | 请求接口 |
| `userId` | `{"type":"string","description":"用户ID"}` | 是 | 用户ID |
| `userName` | `{"type":"string","description":"用户名称"}` | 未列为必填 | 用户名称 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "clickId",
    "hospitalSOID",
    "menuId",
    "operationTime",
    "produceSource",
    "systemId",
    "userId"
  ],
  "properties": {
    "buttonName": {
      "type": "string",
      "description": "按钮名称"
    },
    "clickId": {
      "type": "string",
      "description": "点击唯一ID"
    },
    "companyIp": {
      "type": "string",
      "description": "电脑IP"
    },
    "companyMac": {
      "type": "string",
      "description": "电脑MAC"
    },
    "companyName": {
      "type": "string",
      "description": "电脑名称"
    },
    "hospitalSOID": {
      "type": "string",
      "description": "医院代码"
    },
    "menuId": {
      "type": "string",
      "description": "菜单ID"
    },
    "menuName": {
      "type": "string",
      "description": "菜单名称"
    },
    "operationTime": {
      "type": "string",
      "description": "操作时间yyyy-MM-dd HH:mm:ss"
    },
    "produceSource": {
      "type": "string",
      "description": "数据-产品来源"
    },
    "request": {
      "type": "string",
      "description": "请求入参"
    },
    "response": {
      "type": "string",
      "description": "请求出参"
    },
    "status": {
      "type": "string",
      "description": "请求状态"
    },
    "systemId": {
      "type": "string",
      "description": "系统ID"
    },
    "systemName": {
      "type": "string",
      "description": "系统名称"
    },
    "url": {
      "type": "string",
      "description": "请求接口"
    },
    "userId": {
      "type": "string",
      "description": "用户ID"
    },
    "userName": {
      "type": "string",
      "description": "用户名称"
    }
  },
  "title": "RedHouseLog"
}
```

<a id="schema-49c2279d0bd6"></a>
## RelativityDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "analysisType": {
      "type": "string"
    },
    "data": {
      "type": "object"
    },
    "endDateKey": {
      "type": "string"
    },
    "hospitalSoids": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorGatherIndexId": {
      "type": "string"
    },
    "startDateKey": {
      "type": "string"
    },
    "statisticDims": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "statisticPeriod": {
      "type": "string"
    }
  },
  "title": "RelativityDto"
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
| `linkModelId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `order` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fieldName": {
      "type": "string"
    },
    "linkModelId": {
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
  "title": "Rules"
}
```

<a id="schema-f3d8e559649a"></a>
## Rules_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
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
  "title": "Rules_1"
}
```
