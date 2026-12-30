# Schema 模型：I

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-b980acb0b4a4"></a>
## IndicatorApplyReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createUser` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorClass` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorClassificationId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orderDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `publishStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createUser": {
      "type": "string"
    },
    "indicatorClass": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorClassificationId": {
      "type": "string"
    },
    "indicatorType": {
      "type": "string"
    },
    "orderDesc": {
      "type": "string"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 10,
      "description": "页面大小"
    },
    "publishStatus": {
      "type": "integer",
      "format": "int32"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorApplyReq"
}
```

<a id="schema-9cdb9b14a4bd"></a>
## IndicatorApplyUpdateReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `applyId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorClass` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `publishStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "applyId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorClass": {
      "type": "integer",
      "format": "int32"
    },
    "publishStatus": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorApplyUpdateReq"
}
```

<a id="schema-f160002f38d0"></a>
## IndicatorAtomicRelationQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `page` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `page_size` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `updated_from` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updated_to` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "page": {
      "type": "integer",
      "format": "int32"
    },
    "page_size": {
      "type": "integer",
      "format": "int32"
    },
    "updated_from": {
      "type": "string",
      "format": "date-time"
    },
    "updated_to": {
      "type": "string",
      "format": "date-time"
    }
  },
  "title": "IndicatorAtomicRelationQueryReq"
}
```

<a id="schema-068b35206dff"></a>
## IndicatorCaliberDefineReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `applyInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `areaFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `businessDomainFullPathName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `businessDomainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDefineDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDefineId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `caliberDetailList` | `{"type":"array","items":{"originalRef":"IndicatorInfoDetailReq","$ref":"#/definitions/IndicatorInfoDetailReq"}}`<br>模型：[IndicatorInfoDetailReq](../models/I.md#schema-81533a6ed419) | 未列为必填 | 未声明 |
| `caliberEndTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `changeCaliberType` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `compositeType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `confirmDetailList` | `{"type":"array","items":{"originalRef":"CaliberConfirmAdsDetailReq","$ref":"#/definitions/CaliberConfirmAdsDetailReq"}}`<br>模型：[CaliberConfirmAdsDetailReq](../models/C.md#schema-40fefe87d0ea) | 未列为必填 | 未声明 |
| `createSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `defineDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deptDomainId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `director` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `generateCaliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorCaliberTypeSkill` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorCategoryId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isCheck` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `mergeComputeMode` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `publishStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `standardDomainId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `yearonyearAlgorithm` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "applyInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "areaFlag": {
      "type": "integer",
      "format": "int32"
    },
    "businessDomainFullPathName": {
      "type": "string"
    },
    "businessDomainId": {
      "type": "integer",
      "format": "int64"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberDefineDesc": {
      "type": "string"
    },
    "caliberDefineId": {
      "type": "integer",
      "format": "int64"
    },
    "caliberDetailList": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorInfoDetailReq",
        "$ref": "#/definitions/IndicatorInfoDetailReq"
      }
    },
    "caliberEndTime": {
      "type": "string",
      "format": "date-time"
    },
    "caliberName": {
      "type": "string"
    },
    "caliberStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "changeCaliberType": {
      "type": "boolean"
    },
    "compositeType": {
      "type": "integer",
      "format": "int32"
    },
    "confirmDetailList": {
      "type": "array",
      "items": {
        "originalRef": "CaliberConfirmAdsDetailReq",
        "$ref": "#/definitions/CaliberConfirmAdsDetailReq"
      }
    },
    "createSource": {
      "type": "string"
    },
    "defineDate": {
      "type": "string"
    },
    "deptDomainId": {
      "type": "string"
    },
    "director": {
      "type": "string"
    },
    "generateCaliberDesc": {
      "type": "string"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorCaliberTypeSkill": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorCategoryId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "isCheck": {
      "type": "integer",
      "format": "int32"
    },
    "mergeComputeMode": {
      "type": "integer",
      "format": "int32"
    },
    "publishStatus": {
      "type": "integer",
      "format": "int32"
    },
    "standardDomainId": {
      "type": "string"
    },
    "sysCode": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "yearonyearAlgorithm": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorCaliberDefineReq"
}
```

<a id="schema-7d6896f022c0"></a>
## IndicatorCaliberRefReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64"
    },
    "searchKeyWord": {
      "type": "string"
    }
  },
  "title": "IndicatorCaliberRefReq"
}
```

<a id="schema-f2e855be921b"></a>
## IndicatorConfirmReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dateType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainRuleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberStatus": {
      "type": "integer",
      "format": "int32"
    },
    "dateType": {
      "type": "string"
    },
    "domainRuleCode": {
      "type": "string"
    },
    "domainType": {
      "type": "integer",
      "format": "int32"
    },
    "endDate": {
      "type": "string"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "startDate": {
      "type": "string"
    }
  },
  "title": "IndicatorConfirmReq"
}
```

<a id="schema-d88ee0bed6d8"></a>
## IndicatorDetailQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorBusinessCodes` | `{"type":"array","description":"新指标体系编码列表,与indicatorIds至少传一个","items":{"type":"string"}}` | 未列为必填 | 新指标体系编码列表,与indicatorIds至少传一个 |
| `indicatorIds` | `{"type":"array","description":"指标ID列表,与indicatorBusinessCodes至少传一个","items":{"type":"string"}}` | 未列为必填 | 指标ID列表,与indicatorBusinessCodes至少传一个 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorBusinessCodes": {
      "type": "array",
      "description": "新指标体系编码列表,与indicatorIds至少传一个",
      "items": {
        "type": "string"
      }
    },
    "indicatorIds": {
      "type": "array",
      "description": "指标ID列表,与indicatorBusinessCodes至少传一个",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "IndicatorDetailQueryReq"
}
```

<a id="schema-166868bc9eb6"></a>
## IndicatorDimDrillDownSeqDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dimDrillDownSeq` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dimDrillDownSeq": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    }
  },
  "title": "IndicatorDimDrillDownSeqDto"
}
```

<a id="schema-74579cc1b46e"></a>
## IndicatorDimRelationReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNos` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "seqNos": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    }
  },
  "title": "IndicatorDimRelationReq"
}
```

<a id="schema-1a5b85e3ddcd"></a>
## IndicatorDrillDownConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columns` | `{"type":"array","items":{"originalRef":"columnConfig","$ref":"#/definitions/columnConfig"}}`<br>模型：[columnConfig](../models/C.md#schema-ec0607e3503e) | 未列为必填 | 未声明 |
| `tableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columns": {
      "type": "array",
      "items": {
        "originalRef": "columnConfig",
        "$ref": "#/definitions/columnConfig"
      }
    },
    "tableDesc": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "IndicatorDrillDownConfig"
}
```

<a id="schema-3a761c15f1ff"></a>
## IndicatorDrillDownEnableReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `enable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "enable": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "IndicatorDrillDownEnableReq"
}
```

<a id="schema-993d8967e5ac"></a>
## IndicatorDrillDownReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailList` | `{"type":"array","items":{"originalRef":"DrillDownDetail","$ref":"#/definitions/DrillDownDetail"}}`<br>模型：[DrillDownDetail](../models/D.md#schema-3a9fe3d31ac9) | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsTableName": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "detailList": {
      "type": "array",
      "items": {
        "originalRef": "DrillDownDetail",
        "$ref": "#/definitions/DrillDownDetail"
      }
    },
    "indicatorId": {
      "type": "string"
    }
  },
  "title": "IndicatorDrillDownReq"
}
```

<a id="schema-8f0f0e4fcdb1"></a>
## IndicatorDrillDownSqlPreviewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `checkedColumns` | `{"type":"array","items":{"originalRef":"columnConfig","$ref":"#/definitions/columnConfig"}}`<br>模型：[columnConfig](../models/C.md#schema-ec0607e3503e) | 未列为必填 | 未声明 |
| `dimConfig` | `{"originalRef":"SqlPreviewReq","$ref":"#/definitions/SqlPreviewReq"}`<br>模型：[SqlPreviewReq](../models/S.md#schema-21309e7d3455) | 未列为必填 | 未声明 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "checkedColumns": {
      "type": "array",
      "items": {
        "originalRef": "columnConfig",
        "$ref": "#/definitions/columnConfig"
      }
    },
    "dimConfig": {
      "originalRef": "SqlPreviewReq",
      "$ref": "#/definitions/SqlPreviewReq"
    },
    "distinctFlag": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    }
  },
  "title": "IndicatorDrillDownSqlPreviewReq"
}
```

<a id="schema-9a5bdcc553ae"></a>
## IndicatorDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessCaliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDefineDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependIndicator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequencyValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementRuleValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessCaliberCode": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberDefineDesc": {
      "type": "string"
    },
    "caliberId": {
      "type": "integer",
      "format": "int64"
    },
    "caliberName": {
      "type": "string"
    },
    "dataSourceTypeId": {
      "type": "string"
    },
    "dataSourceTypeValue": {
      "type": "string"
    },
    "dependIndicator": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "supplementFrequencyValue": {
      "type": "string"
    },
    "supplementRuleValue": {
      "type": "string"
    },
    "supplementType": {
      "type": "integer",
      "format": "int32"
    },
    "total": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorDto"
}
```

<a id="schema-1eed7101e938"></a>
## IndicatorExportReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorBusinessCodes` | `{"type":"array","description":"勾选的指标外码列表","items":{"type":"string"}}` | 是 | 勾选的指标外码列表 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "indicatorBusinessCodes"
  ],
  "properties": {
    "indicatorBusinessCodes": {
      "type": "array",
      "description": "勾选的指标外码列表",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "IndicatorExportReq"
}
```

<a id="schema-41baf789d563"></a>
## IndicatorGatherCalAdapterDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chartType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `coefficient` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `decimalNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimXName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jgdm` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `rsCndExp` | `{"originalRef":"RsCndExp_1","$ref":"#/definitions/RsCndExp_1"}`<br>模型：[RsCndExp_1](../models/R.md#schema-f6ed1070bb78) | 未列为必填 | 未声明 |
| `rsOrders` | `{"type":"array","items":{"originalRef":"RsOrders_1","$ref":"#/definitions/RsOrders_1"}}`<br>模型：[RsOrders_1](../models/R.md#schema-7c696dcb8f5e) | 未列为必填 | 未声明 |
| `rsTop` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `scopeCndExp` | `{"originalRef":"ScopeCndExp_1","$ref":"#/definitions/ScopeCndExp_1"}`<br>模型：[ScopeCndExp_1](../models/S.md#schema-2e1874bee286) | 未列为必填 | 未声明 |
| `seriesName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seriesType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableShowType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseYear": {
      "type": "string"
    },
    "chartType": {
      "type": "integer",
      "format": "int32"
    },
    "coefficient": {
      "type": "number",
      "format": "double"
    },
    "decimalNum": {
      "type": "integer",
      "format": "int32"
    },
    "dimXName": {
      "type": "string"
    },
    "endDateKey": {
      "type": "string"
    },
    "endTimeKey": {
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
    "indicatorName": {
      "type": "string"
    },
    "jgdm": {
      "type": "string"
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "rsCndExp": {
      "originalRef": "RsCndExp_1",
      "$ref": "#/definitions/RsCndExp_1"
    },
    "rsOrders": {
      "type": "array",
      "items": {
        "originalRef": "RsOrders_1",
        "$ref": "#/definitions/RsOrders_1"
      }
    },
    "rsTop": {
      "type": "integer",
      "format": "int32"
    },
    "scopeCndExp": {
      "originalRef": "ScopeCndExp_1",
      "$ref": "#/definitions/ScopeCndExp_1"
    },
    "seriesName": {
      "type": "string"
    },
    "seriesType": {
      "type": "integer",
      "format": "int32"
    },
    "startDateKey": {
      "type": "string"
    },
    "startTimeKey": {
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
    },
    "tableShowType": {
      "type": "string"
    }
  },
  "title": "IndicatorGatherCalAdapterDto"
}
```

<a id="schema-200ddb32e39c"></a>
## IndicatorGatherCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `avgValue` | `{"type":"boolean","description":"是否返回平均值"}` | 未列为必填 | 是否返回平均值 |
| `baseEndTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `baseStartTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `baseYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberSqlQuery` | `{"type":"object","description":"口径sql查询","additionalProperties":{"type":"array","items":{"type":"string"}}}` | 未列为必填 | 口径sql查询 |
| `callerId` | `{"type":"string","description":"调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW"}` | 未列为必填 | 调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW |
| `chartType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimExtendColumns` | `{"type":"object","description":"统计维度扩展字段","additionalProperties":{"type":"array","items":{"originalRef":"ColumnComment","$ref":"#/definitions/ColumnComment"}}}`<br>模型：[ColumnComment](../models/C.md#schema-b05eaaf92d7e) | 未列为必填 | 统计维度扩展字段 |
| `drillDownDetails` | `{"type":"array","items":{"originalRef":"DrillDownDetail","$ref":"#/definitions/DrillDownDetail"}}`<br>模型：[DrillDownDetail](../models/D.md#schema-3a9fe3d31ac9) | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string","description":"统计结束时间"}` | 是 | 统计结束时间 |
| `frozen` | `{"type":"integer","format":"int32","description":"是否使用固化表 0:不使用 1:使用"}` | 未列为必填 | 是否使用固化表 0:不使用 1:使用 |
| `hospitalSoids` | `{"type":"array","description":"医院id，-1为全部","items":{"type":"string"}}` | 是 | 医院id，-1为全部 |
| `indicatorCaliberCode` | `{"type":"string","description":"指标编码"}` | 是 | 指标编码 |
| `indicatorGatherIndexId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 是 | 指标ID |
| `joinDimKey` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `joinDimTableList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `joinScopeDimList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `logger` | `{"originalRef":"Logger","$ref":"#/definitions/Logger"}`<br>模型：[Logger](../models/L.md#schema-8432c24573f3) | 未列为必填 | 未声明 |
| `maxValue` | `{"type":"boolean","description":"是否返回最大值"}` | 未列为必填 | 是否返回最大值 |
| `multiIndicatorSingleDimFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `recordId` | `{"type":"integer","format":"int64","description":"固化备份记录ID，非空时按备份记录过滤"}` | 未列为必填 | 固化备份记录ID，非空时按备份记录过滤 |
| `rsCndExp` | `{"originalRef":"RsCndExp","$ref":"#/definitions/RsCndExp"}`<br>模型：[RsCndExp](../models/R.md#schema-d95c866a3a05) | 未列为必填 | 未声明 |
| `rsOrders` | `{"type":"array","items":{"originalRef":"RsOrders","$ref":"#/definitions/RsOrders"}}`<br>模型：[RsOrders](../models/R.md#schema-598ea47ac04a) | 未列为必填 | 未声明 |
| `rsTop` | `{"type":"integer","format":"int32","description":"查询数量"}` | 未列为必填 | 查询数量 |
| `scopeCndExp` | `{"description":"过滤条件","originalRef":"ScopeCndExp","$ref":"#/definitions/ScopeCndExp"}`<br>模型：[ScopeCndExp](../models/S.md#schema-e5ff86e227b1) | 未列为必填 | 过滤条件 |
| `selectColumnName` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `standardId` | `{"type":"string","description":"规范域ID"}` | 是 | 规范域ID |
| `startDateKey` | `{"type":"string","description":"统计开始时间"}` | 是 | 统计开始时间 |
| `statisticDims` | `{"type":"array","description":"统计维度","items":{"type":"string"}}` | 是 | 统计维度 |
| `statisticPeriod` | `{"type":"string","description":"统计周期"}` | 是 | 统计周期 |
| `sumAtHeadOrTail` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `themeCode` | `{"type":"string","description":"主题编码"}` | 未列为必填 | 主题编码 |
| `useCache` | `{"type":"boolean","description":"是否使用缓存"}` | 未列为必填 | 是否使用缓存 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "endDateKey",
    "hospitalSoids",
    "indicatorCaliberCode",
    "indicatorId",
    "standardId",
    "startDateKey",
    "statisticDims",
    "statisticPeriod"
  ],
  "properties": {
    "avgValue": {
      "type": "boolean",
      "description": "是否返回平均值"
    },
    "baseEndTime": {
      "type": "string"
    },
    "baseStartTime": {
      "type": "string"
    },
    "baseYear": {
      "type": "string"
    },
    "caliberSqlQuery": {
      "type": "object",
      "description": "口径sql查询",
      "additionalProperties": {
        "type": "array",
        "items": {
          "type": "string"
        }
      }
    },
    "callerId": {
      "type": "string",
      "description": "调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW"
    },
    "chartType": {
      "type": "integer",
      "format": "int32"
    },
    "dimExtendColumns": {
      "type": "object",
      "description": "统计维度扩展字段",
      "additionalProperties": {
        "type": "array",
        "items": {
          "originalRef": "ColumnComment",
          "$ref": "#/definitions/ColumnComment"
        }
      }
    },
    "drillDownDetails": {
      "type": "array",
      "items": {
        "originalRef": "DrillDownDetail",
        "$ref": "#/definitions/DrillDownDetail"
      }
    },
    "endDateKey": {
      "type": "string",
      "description": "统计结束时间"
    },
    "frozen": {
      "type": "integer",
      "format": "int32",
      "description": "是否使用固化表 0:不使用 1:使用"
    },
    "hospitalSoids": {
      "type": "array",
      "description": "医院id，-1为全部",
      "items": {
        "type": "string"
      }
    },
    "indicatorCaliberCode": {
      "type": "string",
      "description": "指标编码"
    },
    "indicatorGatherIndexId": {
      "type": "string",
      "description": "指标编码"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "joinDimKey": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "joinDimTableList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "joinScopeDimList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "logger": {
      "originalRef": "Logger",
      "$ref": "#/definitions/Logger"
    },
    "maxValue": {
      "type": "boolean",
      "description": "是否返回最大值"
    },
    "multiIndicatorSingleDimFlag": {
      "type": "boolean"
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "recordId": {
      "type": "integer",
      "format": "int64",
      "description": "固化备份记录ID，非空时按备份记录过滤"
    },
    "rsCndExp": {
      "originalRef": "RsCndExp",
      "$ref": "#/definitions/RsCndExp"
    },
    "rsOrders": {
      "type": "array",
      "items": {
        "originalRef": "RsOrders",
        "$ref": "#/definitions/RsOrders"
      }
    },
    "rsTop": {
      "type": "integer",
      "format": "int32",
      "description": "查询数量"
    },
    "scopeCndExp": {
      "description": "过滤条件",
      "originalRef": "ScopeCndExp",
      "$ref": "#/definitions/ScopeCndExp"
    },
    "selectColumnName": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "standardId": {
      "type": "string",
      "description": "规范域ID"
    },
    "startDateKey": {
      "type": "string",
      "description": "统计开始时间"
    },
    "statisticDims": {
      "type": "array",
      "description": "统计维度",
      "items": {
        "type": "string"
      }
    },
    "statisticPeriod": {
      "type": "string",
      "description": "统计周期"
    },
    "sumAtHeadOrTail": {
      "type": "integer",
      "format": "int32"
    },
    "themeCode": {
      "type": "string",
      "description": "主题编码"
    },
    "useCache": {
      "type": "boolean",
      "description": "是否使用缓存"
    }
  },
  "title": "IndicatorGatherCalDto"
}
```

<a id="schema-ada41d6b36a1"></a>
## IndicatorGatherDetailDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `busiDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `decimalDigit` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `depends` | `{"type":"array","items":{"originalRef":"Indicators","$ref":"#/definitions/Indicators"}}`<br>模型：[Indicators](../models/I.md#schema-8cf71374fa09) | 未列为必填 | 未声明 |
| `dimens` | `{"type":"array","items":{"originalRef":"Dimens","$ref":"#/definitions/Dimens"}}`<br>模型：[Dimens](../models/D.md#schema-6eca759d6b2e) | 未列为必填 | 未声明 |
| `fmIndicator` | `{"originalRef":"Indicators","$ref":"#/definitions/Indicators"}`<br>模型：[Indicators](../models/I.md#schema-8cf71374fa09) | 未列为必填 | 未声明 |
| `fzIndicator` | `{"originalRef":"Indicators","$ref":"#/definitions/Indicators"}`<br>模型：[Indicators](../models/I.md#schema-8cf71374fa09) | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicators` | `{"type":"array","items":{"originalRef":"Indicators","$ref":"#/definitions/Indicators"}}`<br>模型：[Indicators](../models/I.md#schema-8cf71374fa09) | 未列为必填 | 未声明 |
| `standardId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetCalculateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `unit` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "busiDesc": {
      "type": "string"
    },
    "chName": {
      "type": "string"
    },
    "decimalDigit": {
      "type": "integer",
      "format": "int32"
    },
    "depends": {
      "type": "array",
      "items": {
        "originalRef": "Indicators",
        "$ref": "#/definitions/Indicators"
      }
    },
    "dimens": {
      "type": "array",
      "items": {
        "originalRef": "Dimens",
        "$ref": "#/definitions/Dimens"
      }
    },
    "fmIndicator": {
      "originalRef": "Indicators",
      "$ref": "#/definitions/Indicators"
    },
    "fzIndicator": {
      "originalRef": "Indicators",
      "$ref": "#/definitions/Indicators"
    },
    "indicatorGatherIndexId": {
      "type": "string"
    },
    "indicatorType": {
      "type": "integer",
      "format": "int32"
    },
    "indicators": {
      "type": "array",
      "items": {
        "originalRef": "Indicators",
        "$ref": "#/definitions/Indicators"
      }
    },
    "standardId": {
      "type": "string"
    },
    "statisticPeriod": {
      "type": "string"
    },
    "targetCalculateType": {
      "type": "integer",
      "format": "int32"
    },
    "unit": {
      "type": "string"
    }
  },
  "title": "IndicatorGatherDetailDto"
}
```

<a id="schema-f8b655a3220f"></a>
## IndicatorGroupReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `configCodes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `parentCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "configCodes": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "parentCode": {
      "type": "string"
    },
    "themeType": {
      "type": "string"
    }
  },
  "title": "IndicatorGroupReq"
}
```

<a id="schema-9b3acd4793b7"></a>
## IndicatorIncrementPageReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"页码,从1开始"}` | 未列为必填 | 页码,从1开始 |
| `pageSize` | `{"type":"integer","format":"int32","example":30,"description":"每页条数,默认30,最大200"}` | 未列为必填 | 每页条数,默认30,最大200 |
| `updateTime` | `{"type":"string","description":"更新时间起点,格式 yyyy-MM-dd HH:mm:ss"}` | 是 | 更新时间起点,格式 yyyy-MM-dd HH:mm:ss |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "updateTime"
  ],
  "properties": {
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "页码,从1开始"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 30,
      "description": "每页条数,默认30,最大200"
    },
    "updateTime": {
      "type": "string",
      "description": "更新时间起点,格式 yyyy-MM-dd HH:mm:ss"
    }
  },
  "title": "IndicatorIncrementPageReq"
}
```

<a id="schema-81533a6ed419"></a>
## IndicatorInfoDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `calculationType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDescribe` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberEndTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `caliberStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `changeRecord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configMode` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `configSqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependIndex` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependIndexJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependIndexStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimFieldMapping` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimFilterType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimKeyMap` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimTableKj` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimension` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factMeasure` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `generateCaliberDescribe` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalArea` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSupplement` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `measureExpression` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sm` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlConfigDto` | `{"originalRef":"IndicatorSqlConfigDto","$ref":"#/definitions/IndicatorSqlConfigDto"}`<br>模型：[IndicatorSqlConfigDto](../models/I.md#schema-4839a3233e6e) | 未列为必填 | 未声明 |
| `sqlConfigJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlWhere` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequencyId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequencyValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementReason` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementRuleId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `supplementRuleValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementSqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "calculationType": {
      "type": "integer",
      "format": "int32"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberDescribe": {
      "type": "string"
    },
    "caliberEndTime": {
      "type": "string",
      "format": "date-time"
    },
    "caliberStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "changeRecord": {
      "type": "string"
    },
    "configMode": {
      "type": "integer",
      "format": "int32"
    },
    "configSqlText": {
      "type": "string"
    },
    "dependIndex": {
      "type": "string"
    },
    "dependIndexJson": {
      "type": "string"
    },
    "dependIndexStr": {
      "type": "string"
    },
    "detailId": {
      "type": "integer",
      "format": "int64"
    },
    "dimFieldMapping": {
      "type": "string"
    },
    "dimFilterType": {
      "type": "string"
    },
    "dimKey": {
      "type": "string"
    },
    "dimKeyMap": {
      "type": "string"
    },
    "dimTableKj": {
      "type": "string"
    },
    "dimTableName": {
      "type": "string"
    },
    "dimension": {
      "type": "string"
    },
    "factMeasure": {
      "type": "string"
    },
    "factTable": {
      "type": "string"
    },
    "generateCaliberDescribe": {
      "type": "string"
    },
    "hospitalArea": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isSupplement": {
      "type": "integer",
      "format": "int32"
    },
    "measureExpression": {
      "type": "string"
    },
    "sm": {
      "type": "string"
    },
    "sqlConfigDto": {
      "originalRef": "IndicatorSqlConfigDto",
      "$ref": "#/definitions/IndicatorSqlConfigDto"
    },
    "sqlConfigJson": {
      "type": "string"
    },
    "sqlWhere": {
      "type": "string"
    },
    "supplementFrequencyId": {
      "type": "string"
    },
    "supplementFrequencyValue": {
      "type": "string"
    },
    "supplementReason": {
      "type": "string"
    },
    "supplementRuleId": {
      "type": "integer",
      "format": "int64"
    },
    "supplementRuleValue": {
      "type": "string"
    },
    "supplementSqlText": {
      "type": "string"
    },
    "supplementType": {
      "type": "integer",
      "format": "int32"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorInfoDetailReq"
}
```

<a id="schema-3111463e2393"></a>
## IndicatorInfoNewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `additionalComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `applyInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `businessActivityId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `businessDomainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `businessSceneId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `caliberDefineDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `compositeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configSqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `decimalDigit` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deletedDetailIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `deptDomainId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailList` | `{"type":"array","items":{"originalRef":"IndicatorInfoDetailReq","$ref":"#/definitions/IndicatorInfoDetailReq"}}`<br>模型：[IndicatorInfoDetailReq](../models/I.md#schema-81533a6ed419) | 未列为必填 | 未声明 |
| `director` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `evaluationDictId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `evaluationDictValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `generateCaliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `haveDecimal` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorBusinessCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorBusinessName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCaliberTypeSkill` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorCategoryId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorClassificationFullPathName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorDescribe` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorDetailJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorNatureCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStandardName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorUnitDictId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorUnitDictValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isState` | `{"type":"integer","format":"int32","description":"是否状态指标 ( 0非 1是)"}` | 未列为必填 | 是否状态指标 ( 0非 1是) |
| `isSupplementStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `measureObjCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `measureObjName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `measureWayCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mergeComputeMode` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentBusinessCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `percentType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `percentTypeStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stateType` | `{"type":"integer","format":"int32","description":"如果是状态指标，数据类型：1平均值，2最后一天"}` | 未列为必填 | 如果是状态指标，数据类型：1平均值，2最后一天 |
| `timeSumWayCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `usedParentDatasource` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `yearonyearAlgorithm` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "additionalComment": {
      "type": "string"
    },
    "applyInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "businessActivityId": {
      "type": "integer",
      "format": "int64"
    },
    "businessDomainId": {
      "type": "integer",
      "format": "int64"
    },
    "businessSceneId": {
      "type": "integer",
      "format": "int64"
    },
    "caliberDefineDesc": {
      "type": "string"
    },
    "compositeType": {
      "type": "string"
    },
    "configSqlText": {
      "type": "string"
    },
    "createSource": {
      "type": "string"
    },
    "dataSourceTypeId": {
      "type": "string"
    },
    "dataSourceTypeValue": {
      "type": "string"
    },
    "decimalDigit": {
      "type": "integer",
      "format": "int32"
    },
    "deletedDetailIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "deptDomainId": {
      "type": "string"
    },
    "detailList": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorInfoDetailReq",
        "$ref": "#/definitions/IndicatorInfoDetailReq"
      }
    },
    "director": {
      "type": "string"
    },
    "evaluationDictId": {
      "type": "integer",
      "format": "int64"
    },
    "evaluationDictValue": {
      "type": "string"
    },
    "generateCaliberDesc": {
      "type": "string"
    },
    "haveDecimal": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorBusinessCode": {
      "type": "string"
    },
    "indicatorBusinessName": {
      "type": "string"
    },
    "indicatorCaliberTypeSkill": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorCategoryId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorClassificationFullPathName": {
      "type": "string"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorDescribe": {
      "type": "string"
    },
    "indicatorDetailJson": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorNatureCode": {
      "type": "string"
    },
    "indicatorStandardName": {
      "type": "string"
    },
    "indicatorStatus": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorUnitDictId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorUnitDictValue": {
      "type": "string"
    },
    "isState": {
      "type": "integer",
      "format": "int32",
      "description": "是否状态指标 ( 0非 1是)"
    },
    "isSupplementStr": {
      "type": "string"
    },
    "measureObjCode": {
      "type": "string"
    },
    "measureObjName": {
      "type": "string"
    },
    "measureWayCode": {
      "type": "string"
    },
    "mergeComputeMode": {
      "type": "integer",
      "format": "int32"
    },
    "parentBusinessCode": {
      "type": "string"
    },
    "percentType": {
      "type": "integer",
      "format": "int32"
    },
    "percentTypeStr": {
      "type": "string"
    },
    "remark": {
      "type": "string"
    },
    "stateType": {
      "type": "integer",
      "format": "int32",
      "description": "如果是状态指标，数据类型：1平均值，2最后一天"
    },
    "timeSumWayCode": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "usedParentDatasource": {
      "type": "integer",
      "format": "int32"
    },
    "yearonyearAlgorithm": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorInfoNewReq"
}
```

<a id="schema-72d88d59451d"></a>
## IndicatorInfoReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `additionalComment` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `applyInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `configSqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `decimalDigit` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `detailList` | `{"type":"array","items":{"originalRef":"IndicatorInfoDetailReq","$ref":"#/definitions/IndicatorInfoDetailReq"}}`<br>模型：[IndicatorInfoDetailReq](../models/I.md#schema-81533a6ed419) | 未列为必填 | 未声明 |
| `evaluationDictId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `evaluationDictValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `haveDecimal` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorCategoryId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorClassificationFullPathName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorDescribe` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorDetailJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStandardName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorUnitDictId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorUnitDictValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isState` | `{"type":"integer","format":"int32","description":"是否状态指标 ( 0非 1是)"}` | 未列为必填 | 是否状态指标 ( 0非 1是) |
| `isSupplementStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `percentType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `percentTypeStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stateType` | `{"type":"integer","format":"int32","description":"如果是状态指标，数据类型：1平均值，2最后一天"}` | 未列为必填 | 如果是状态指标，数据类型：1平均值，2最后一天 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `yearonyearAlgorithm` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "additionalComment": {
      "type": "string"
    },
    "applyInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "configSqlText": {
      "type": "string"
    },
    "createSource": {
      "type": "string"
    },
    "dataSourceTypeId": {
      "type": "string"
    },
    "dataSourceTypeValue": {
      "type": "string"
    },
    "decimalDigit": {
      "type": "integer",
      "format": "int32"
    },
    "detailList": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorInfoDetailReq",
        "$ref": "#/definitions/IndicatorInfoDetailReq"
      }
    },
    "evaluationDictId": {
      "type": "integer",
      "format": "int64"
    },
    "evaluationDictValue": {
      "type": "string"
    },
    "haveDecimal": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorCategoryId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorClassificationFullPathName": {
      "type": "string"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorDescribe": {
      "type": "string"
    },
    "indicatorDetailJson": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorStandardName": {
      "type": "string"
    },
    "indicatorStatus": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorUnitDictId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorUnitDictValue": {
      "type": "string"
    },
    "isState": {
      "type": "integer",
      "format": "int32",
      "description": "是否状态指标 ( 0非 1是)"
    },
    "isSupplementStr": {
      "type": "string"
    },
    "percentType": {
      "type": "integer",
      "format": "int32"
    },
    "percentTypeStr": {
      "type": "string"
    },
    "remark": {
      "type": "string"
    },
    "stateType": {
      "type": "integer",
      "format": "int32",
      "description": "如果是状态指标，数据类型：1平均值，2最后一天"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "yearonyearAlgorithm": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorInfoReq"
}
```

<a id="schema-39cf6d6b5f2e"></a>
## IndicatorListByThemeCodeReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `checkState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `includeCaliber` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pageNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `param` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statusList` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `themeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "checkState": {
      "type": "integer",
      "format": "int32"
    },
    "includeCaliber": {
      "type": "boolean"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "param": {
      "type": "string"
    },
    "statusList": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "themeCode": {
      "type": "string"
    }
  },
  "title": "IndicatorListByThemeCodeReq"
}
```

<a id="schema-fb46ceb9eb9f"></a>
## IndicatorLogQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `changeModule` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operateName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "changeModule": {
      "type": "string"
    },
    "endDate": {
      "type": "string"
    },
    "operateName": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "startDate": {
      "type": "string"
    }
  },
  "title": "IndicatorLogQueryReq"
}
```

<a id="schema-01f2a8e99a7f"></a>
## IndicatorOverViewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dateType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKeys` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `hqFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tqFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dateType": {
      "type": "string"
    },
    "endDate": {
      "type": "string"
    },
    "hospitalKeys": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "hqFlag": {
      "type": "integer",
      "format": "int32"
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "parentCode": {
      "type": "string"
    },
    "startDate": {
      "type": "string"
    },
    "tqFlag": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorOverViewReq"
}
```

<a id="schema-16b198629c63"></a>
## IndicatorOverviewConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"originalRef":"IndicatorOverviewConfig","$ref":"#/definitions/IndicatorOverviewConfig"}}`<br>模型：[IndicatorOverviewConfig](../models/I.md#schema-16b198629c63) | 未列为必填 | 未声明 |
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorBusinessCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorBusinessName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorMark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isCheck` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modelId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `parentCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `themeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `unit` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorOverviewConfig",
        "$ref": "#/definitions/IndicatorOverviewConfig"
      }
    },
    "condition": {
      "type": "string"
    },
    "configCode": {
      "type": "string"
    },
    "configName": {
      "type": "string"
    },
    "groupCode": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorBusinessCode": {
      "type": "string"
    },
    "indicatorBusinessName": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorMark": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "isCheck": {
      "type": "integer",
      "format": "int32"
    },
    "isDirectory": {
      "type": "string"
    },
    "isEnable": {
      "type": "string"
    },
    "modelConfig": {
      "type": "string"
    },
    "modelId": {
      "type": "integer",
      "format": "int64"
    },
    "parentCode": {
      "type": "string"
    },
    "parentName": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "themeType": {
      "type": "string"
    },
    "total": {
      "type": "integer",
      "format": "int32"
    },
    "type": {
      "type": "string"
    },
    "unit": {
      "type": "string"
    }
  },
  "title": "IndicatorOverviewConfig"
}
```

<a id="schema-bf40da92eaea"></a>
## IndicatorPageReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessActivityId` | `{"type":"integer","format":"int64","description":"业务活动ID"}` | 未列为必填 | 业务活动ID |
| `businessDomainId` | `{"type":"integer","format":"int64","description":"业务域ID"}` | 未列为必填 | 业务域ID |
| `businessSceneId` | `{"type":"integer","format":"int64","description":"业务场景ID"}` | 未列为必填 | 业务场景ID |
| `indicatorBusinessCode` | `{"type":"string","description":"指标代码(新指标体系外码)或指标ID"}` | 未列为必填 | 指标代码(新指标体系外码)或指标ID |
| `indicatorName` | `{"type":"string","description":"指标名称(模糊)"}` | 未列为必填 | 指标名称(模糊) |
| `indicatorType` | `{"type":"integer","format":"int32","description":"指标类型  0原子、1衍生、2复合"}` | 未列为必填 | 指标类型  0原子、1衍生、2复合 |
| `pageNum` | `{"type":"integer","format":"int32","description":"页码,从1开始"}` | 未列为必填 | 页码,从1开始 |
| `pageSize` | `{"type":"integer","format":"int32","description":"每页条数"}` | 未列为必填 | 每页条数 |
| `queryFlag` | `{"type":"integer","format":"int32","description":"查询方式 0精确(默认)、1模糊,同时匹配指标代码与指标ID"}` | 未列为必填 | 查询方式 0精确(默认)、1模糊,同时匹配指标代码与指标ID |
| `updateTimeSort` | `{"type":"string","description":"更新时间排序:asc升序、desc降序(忽略大小写),不传保持默认排序"}` | 未列为必填 | 更新时间排序:asc升序、desc降序(忽略大小写),不传保持默认排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessActivityId": {
      "type": "integer",
      "format": "int64",
      "description": "业务活动ID"
    },
    "businessDomainId": {
      "type": "integer",
      "format": "int64",
      "description": "业务域ID"
    },
    "businessSceneId": {
      "type": "integer",
      "format": "int64",
      "description": "业务场景ID"
    },
    "indicatorBusinessCode": {
      "type": "string",
      "description": "指标代码(新指标体系外码)或指标ID"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称(模糊)"
    },
    "indicatorType": {
      "type": "integer",
      "format": "int32",
      "description": "指标类型  0原子、1衍生、2复合"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "description": "页码,从1开始"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "description": "每页条数"
    },
    "queryFlag": {
      "type": "integer",
      "format": "int32",
      "description": "查询方式 0精确(默认)、1模糊,同时匹配指标代码与指标ID"
    },
    "updateTimeSort": {
      "type": "string",
      "description": "更新时间排序:asc升序、desc降序(忽略大小写),不传保持默认排序"
    }
  },
  "title": "IndicatorPageReq"
}
```

<a id="schema-37ecd981a4f2"></a>
## IndicatorPreviewSqlReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pubCaliberPhaseFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "pubCaliberPhaseFlag": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "IndicatorPreviewSqlReq"
}
```

<a id="schema-7251afea981e"></a>
## IndicatorPublicRefReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64"
    },
    "searchKeyWord": {
      "type": "string"
    }
  },
  "title": "IndicatorPublicRefReq"
}
```

<a id="schema-d5748385521d"></a>
## IndicatorRecommendReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberDesc": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    }
  },
  "title": "IndicatorRecommendReq"
}
```

<a id="schema-e4209cf2bb39"></a>
## IndicatorReconcileReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `endDate` | `{"type":"string","description":"结束日期,格式 yyyy-MM-dd,含当天全天"}` | 是 | 结束日期,格式 yyyy-MM-dd,含当天全天 |
| `startDate` | `{"type":"string","description":"开始日期,格式 yyyy-MM-dd,含当天 00:00:00"}` | 是 | 开始日期,格式 yyyy-MM-dd,含当天 00:00:00 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "endDate",
    "startDate"
  ],
  "properties": {
    "endDate": {
      "type": "string",
      "description": "结束日期,格式 yyyy-MM-dd,含当天全天"
    },
    "startDate": {
      "type": "string",
      "description": "开始日期,格式 yyyy-MM-dd,含当天 00:00:00"
    }
  },
  "title": "IndicatorReconcileReq"
}
```

<a id="schema-ba2345692007"></a>
## IndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `domainType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sortFiled` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sortType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "domainType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "searchKeyWord": {
      "type": "string"
    },
    "searchType": {
      "type": "string"
    },
    "sortFiled": {
      "type": "string"
    },
    "sortType": {
      "type": "string"
    }
  },
  "title": "IndicatorReq"
}
```

<a id="schema-c356417b7eb2"></a>
## IndicatorSimplePageReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorBusinessCode` | `{"type":"string","description":"指标代码(新指标体系外码,模糊)"}` | 未列为必填 | 指标代码(新指标体系外码,模糊) |
| `indicatorName` | `{"type":"string","description":"指标名称(模糊)"}` | 未列为必填 | 指标名称(模糊) |
| `pageNum` | `{"type":"integer","format":"int32","description":"页码,从1开始"}` | 未列为必填 | 页码,从1开始 |
| `pageSize` | `{"type":"integer","format":"int32","description":"每页条数"}` | 未列为必填 | 每页条数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorBusinessCode": {
      "type": "string",
      "description": "指标代码(新指标体系外码,模糊)"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称(模糊)"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "description": "页码,从1开始"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "description": "每页条数"
    }
  },
  "title": "IndicatorSimplePageReq"
}
```

<a id="schema-4839a3233e6e"></a>
## IndicatorSqlConfigDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessDomainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `calculateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlDl` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlEnd` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlFactTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlGroupBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlMiddle` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlStart` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlTextHq` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlTextTq` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlWd` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlWhere` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessDomainId": {
      "type": "integer",
      "format": "int64"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorId": {
      "type": "string"
    },
    "sqlDl": {
      "type": "string"
    },
    "sqlEnd": {
      "type": "string"
    },
    "sqlFactTable": {
      "type": "string"
    },
    "sqlGroupBy": {
      "type": "string"
    },
    "sqlMiddle": {
      "type": "string"
    },
    "sqlStart": {
      "type": "string"
    },
    "sqlText": {
      "type": "string"
    },
    "sqlTextHq": {
      "type": "string"
    },
    "sqlTextTq": {
      "type": "string"
    },
    "sqlWd": {
      "type": "string"
    },
    "sqlWhere": {
      "type": "string"
    }
  },
  "title": "IndicatorSqlConfigDto"
}
```

<a id="schema-8cf71374fa09"></a>
## Indicators

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `areaFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataSourceTypeValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `decimalDigit` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dependIndicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hasDrillDownConfig` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hasRealTimeDrillDownConfig` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorBusinessCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSupplementFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `yearonyearAlgorithm` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "areaFlag": {
      "type": "integer",
      "format": "int32"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "chName": {
      "type": "string"
    },
    "dataSourceTypeId": {
      "type": "string"
    },
    "dataSourceTypeValue": {
      "type": "string"
    },
    "decimalDigit": {
      "type": "integer",
      "format": "int32"
    },
    "dependIndicatorId": {
      "type": "string"
    },
    "hasDrillDownConfig": {
      "type": "integer",
      "format": "int32"
    },
    "hasRealTimeDrillDownConfig": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorBusinessCode": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "isState": {
      "type": "integer",
      "format": "int32"
    },
    "isSupplementFlag": {
      "type": "integer",
      "format": "int32"
    },
    "type": {
      "type": "string"
    },
    "yearonyearAlgorithm": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "Indicators"
}
```
