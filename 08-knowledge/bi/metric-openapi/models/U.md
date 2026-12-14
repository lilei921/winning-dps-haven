# Schema 模型：U

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-9706a3b336d8"></a>
## UpdateMarkReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `configCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorMark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "configCode": {
      "type": "string"
    },
    "indicatorMark": {
      "type": "string"
    },
    "themeType": {
      "type": "string"
    }
  },
  "title": "UpdateMarkReq"
}
```

<a id="schema-04e09b9ebd88"></a>
## UploadDetailAuditReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `auditAction` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `auditOpinion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `auditorAccount` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `auditorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `recordId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "auditAction": {
      "type": "integer",
      "format": "int32"
    },
    "auditOpinion": {
      "type": "string"
    },
    "auditorAccount": {
      "type": "string"
    },
    "auditorName": {
      "type": "string"
    },
    "recordId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "UploadDetailAuditReq"
}
```

<a id="schema-0047dca1c410"></a>
## UploadDetailColumnReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnOrder` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `columnStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `confirmAction` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimInfo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimSelect` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `excelColumnIndex` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `excelHeaderName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldLength` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDimField` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDisplay` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isRequired` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSearch` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSystemPreset` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `matchState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `matchedSystemColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `numericPrecision` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `numericScale` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnOrder": {
      "type": "integer",
      "format": "int32"
    },
    "columnStatus": {
      "type": "integer",
      "format": "int32"
    },
    "confirmAction": {
      "type": "integer",
      "format": "int32"
    },
    "dimInfo": {
      "type": "string"
    },
    "dimSelect": {
      "type": "string"
    },
    "dimTable": {
      "type": "string"
    },
    "excelColumnIndex": {
      "type": "integer",
      "format": "int32"
    },
    "excelHeaderName": {
      "type": "string"
    },
    "fieldComment": {
      "type": "string"
    },
    "fieldLength": {
      "type": "integer",
      "format": "int32"
    },
    "fieldName": {
      "type": "string"
    },
    "fieldType": {
      "type": "string"
    },
    "isDimField": {
      "type": "integer",
      "format": "int32"
    },
    "isDisplay": {
      "type": "integer",
      "format": "int32"
    },
    "isRequired": {
      "type": "integer",
      "format": "int32"
    },
    "isSearch": {
      "type": "integer",
      "format": "int32"
    },
    "isSystemPreset": {
      "type": "integer",
      "format": "int32"
    },
    "matchState": {
      "type": "integer",
      "format": "int32"
    },
    "matchedSystemColumn": {
      "type": "string"
    },
    "numericPrecision": {
      "type": "integer",
      "format": "int32"
    },
    "numericScale": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "UploadDetailColumnReq"
}
```

<a id="schema-d3d072e450f0"></a>
## UploadDetailCreateModelReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columns` | `{"type":"array","items":{"originalRef":"UploadDetailColumnReq","$ref":"#/definitions/UploadDetailColumnReq"}}`<br>模型：[UploadDetailColumnReq](../models/U.md#schema-0047dca1c410) | 未列为必填 | 未声明 |
| `creatorAccount` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `creatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `templateFileName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `templateFilePath` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessCode": {
      "type": "string"
    },
    "columns": {
      "type": "array",
      "items": {
        "originalRef": "UploadDetailColumnReq",
        "$ref": "#/definitions/UploadDetailColumnReq"
      }
    },
    "creatorAccount": {
      "type": "string"
    },
    "creatorName": {
      "type": "string"
    },
    "modelName": {
      "type": "string"
    },
    "templateFileName": {
      "type": "string"
    },
    "templateFilePath": {
      "type": "string"
    }
  },
  "title": "UploadDetailCreateModelReq"
}
```

<a id="schema-59ad6aa7db48"></a>
## UploadDetailQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `importRecordId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `keyword` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `pageNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "importRecordId": {
      "type": "integer",
      "format": "int64"
    },
    "keyword": {
      "type": "string"
    },
    "modelId": {
      "type": "integer",
      "format": "int64"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "UploadDetailQueryReq"
}
```
