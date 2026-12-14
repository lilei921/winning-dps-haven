# Schema 模型：G

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-90e147dd15c4"></a>
## GkDataBoardQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dataType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `isHz` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnSize": {
      "type": "integer",
      "format": "int32"
    },
    "dataType": {
      "type": "string"
    },
    "deptKey": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "endDateKey": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "isHz": {
      "type": "integer",
      "format": "int32"
    },
    "searchName": {
      "type": "string"
    },
    "startDateKey": {
      "type": "string"
    }
  },
  "title": "GkDataBoardQueryReq"
}
```

<a id="schema-2824e63fa373"></a>
## GkSupplementVerifyQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dataType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimDateStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `searchName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dataType": {
      "type": "string"
    },
    "deptKey": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimDateStr": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "searchName": {
      "type": "string"
    }
  },
  "title": "GkSupplementVerifyQueryReq"
}
```
