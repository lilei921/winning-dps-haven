# Schema 模型：D

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-b4f4a82f9472"></a>
## DataBoardQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dataType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `year` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "indicatorIds": {
      "type": "string"
    },
    "startDateKey": {
      "type": "string"
    },
    "themeId": {
      "type": "integer",
      "format": "int64"
    },
    "year": {
      "type": "string"
    }
  },
  "title": "DataBoardQueryReq"
}
```

<a id="schema-ea5feba3e906"></a>
## DecisionIndicator

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    }
  },
  "title": "DecisionIndicator"
}
```

<a id="schema-c911494fc274"></a>
## DecisionSceneConfigReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `factorIndicators` | `{"type":"array","items":{"originalRef":"DecisionIndicator","$ref":"#/definitions/DecisionIndicator"}}`<br>模型：[DecisionIndicator](../models/D.md#schema-ea5feba3e906) | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `influenceIndicators` | `{"type":"array","items":{"originalRef":"DecisionIndicator","$ref":"#/definitions/DecisionIndicator"}}`<br>模型：[DecisionIndicator](../models/D.md#schema-ea5feba3e906) | 未列为必填 | 未声明 |
| `sceneName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "factorIndicators": {
      "type": "array",
      "items": {
        "originalRef": "DecisionIndicator",
        "$ref": "#/definitions/DecisionIndicator"
      }
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "influenceIndicators": {
      "type": "array",
      "items": {
        "originalRef": "DecisionIndicator",
        "$ref": "#/definitions/DecisionIndicator"
      }
    },
    "sceneName": {
      "type": "string"
    }
  },
  "title": "DecisionSceneConfigReq"
}
```

<a id="schema-1a091de2c7b7"></a>
## DeliverCaliberConfirmReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `atomCaliberConfirmDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calExpression` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberConfirmContent` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDefineDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `confirmDept` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `confirmResult` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dataChainFlow` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deliverCaliberConfirmStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deliverCaliberSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `generateCaliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `generateCaliberDescJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalConfirmUser` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "atomCaliberConfirmDetail": {
      "type": "string"
    },
    "calExpression": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberConfirmContent": {
      "type": "string"
    },
    "caliberDefineDesc": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "confirmDept": {
      "type": "string"
    },
    "confirmResult": {
      "type": "integer",
      "format": "int32"
    },
    "dataChainFlow": {
      "type": "string"
    },
    "deliverCaliberConfirmStatus": {
      "type": "integer",
      "format": "int32"
    },
    "deliverCaliberSource": {
      "type": "string"
    },
    "generateCaliberDesc": {
      "type": "string"
    },
    "generateCaliberDescJson": {
      "type": "string"
    },
    "hospitalConfirmUser": {
      "type": "string"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32"
    },
    "reportId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "DeliverCaliberConfirmReqVo"
}
```

<a id="schema-4741d00a5f72"></a>
## DeliverChainConfirmQueryReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chainConfirmStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deliverCaliberSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `reportIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `searchWord` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "chainConfirmStatus": {
      "type": "integer",
      "format": "int32"
    },
    "deliverCaliberSource": {
      "type": "string"
    },
    "reportId": {
      "type": "integer",
      "format": "int64"
    },
    "reportIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "searchWord": {
      "type": "string"
    }
  },
  "title": "DeliverChainConfirmQueryReqVo"
}
```

<a id="schema-8f402d3bcf87"></a>
## DeliverIndicatorCheckReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deliverCaliberSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `keyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `reportIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `screenId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deliverCaliberSource": {
      "type": "string"
    },
    "deptKey": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "endDateKey": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "keyWord": {
      "type": "string"
    },
    "reportId": {
      "type": "integer",
      "format": "int64"
    },
    "reportIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "screenId": {
      "type": "integer",
      "format": "int64"
    },
    "startDateKey": {
      "type": "string"
    },
    "statisticPeriod": {
      "type": "string"
    },
    "sysCode": {
      "type": "string"
    }
  },
  "title": "DeliverIndicatorCheckReq"
}
```

<a id="schema-e5758f4496b1"></a>
## DeliverIndicatorConfirmUser

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `userId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "userId": {
      "type": "string"
    },
    "userName": {
      "type": "string"
    }
  },
  "title": "DeliverIndicatorConfirmUser"
}
```

<a id="schema-b96ad892a79e"></a>
## DeliverIndicatorMenuReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `isAdmin` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `rylx` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "isAdmin": {
      "type": "boolean"
    },
    "rylx": {
      "type": "string"
    },
    "userId": {
      "type": "string"
    },
    "userName": {
      "type": "string"
    }
  },
  "title": "DeliverIndicatorMenuReq"
}
```

<a id="schema-627de9a8d62c"></a>
## DeliverIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `confirmInfo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `confirmUserList` | `{"type":"array","items":{"originalRef":"DeliverIndicatorConfirmUser","$ref":"#/definitions/DeliverIndicatorConfirmUser"}}`<br>模型：[DeliverIndicatorConfirmUser](../models/D.md#schema-e5758f4496b1) | 未列为必填 | 未声明 |
| `firstMenuCodeList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuCodeList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `userIdList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "confirmInfo": {
      "type": "integer",
      "format": "int32"
    },
    "confirmUserList": {
      "type": "array",
      "items": {
        "originalRef": "DeliverIndicatorConfirmUser",
        "$ref": "#/definitions/DeliverIndicatorConfirmUser"
      }
    },
    "firstMenuCodeList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorName": {
      "type": "string"
    },
    "menuCodeList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "userIdList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "DeliverIndicatorReq"
}
```

<a id="schema-b0c709e8ec0f"></a>
## DeliverIndicatorSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `confirmUserId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `confirmUserName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firstLevelMenuCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorCaliber` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCaliberIsSelect` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorCheckPath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorRemark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDebug` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `secondLevelMenuCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "confirmUserId": {
      "type": "string"
    },
    "confirmUserName": {
      "type": "string"
    },
    "firstLevelMenuCode": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorCaliber": {
      "type": "string"
    },
    "indicatorCaliberIsSelect": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorCheckPath": {
      "type": "string"
    },
    "indicatorCode": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorRemark": {
      "type": "string"
    },
    "isDebug": {
      "type": "integer",
      "format": "int32"
    },
    "secondLevelMenuCode": {
      "type": "string"
    }
  },
  "title": "DeliverIndicatorSaveReq"
}
```

<a id="schema-5a8454b3e020"></a>
## DeliverProcessReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `batchNo` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `errorMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processEndTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `processId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processNodeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `processStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "batchNo": {
      "type": "integer",
      "format": "int64"
    },
    "errorMsg": {
      "type": "string"
    },
    "processEndTime": {
      "type": "string",
      "format": "date-time"
    },
    "processId": {
      "type": "integer",
      "format": "int64"
    },
    "processNodeType": {
      "type": "string"
    },
    "processStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "processStatus": {
      "type": "string"
    }
  },
  "title": "DeliverProcessReqVo"
}
```

<a id="schema-bc27f2ee9ec9"></a>
## DimSupplementAlterRulePageSearchReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `alterType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `caliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeCode` | `{"type":"string","description":"themeCode"}` | 未列为必填 | themeCode |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "alterType": {
      "type": "integer",
      "format": "int32"
    },
    "caliberType": {
      "type": "integer",
      "format": "int32"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "themeCode": {
      "type": "string",
      "description": "themeCode"
    }
  },
  "title": "DimSupplementAlterRulePageSearchReq"
}
```

<a id="schema-09e19a44ce71"></a>
## DimSupplementAlterRuleReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `alterType` | `{"type":"integer","format":"int32","description":"0提醒可以保存、1警示不能保存"}` | 未列为必填 | 0提醒可以保存、1警示不能保存 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rangeEnd` | `{"type":"number","format":"double","description":"区间高值"}` | 未列为必填 | 区间高值 |
| `rangeStart` | `{"type":"number","format":"double","description":"区间低值"}` | 未列为必填 | 区间低值 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "alterType": {
      "type": "integer",
      "format": "int32",
      "description": "0提醒可以保存、1警示不能保存"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "rangeEnd": {
      "type": "number",
      "format": "double",
      "description": "区间高值"
    },
    "rangeStart": {
      "type": "number",
      "format": "double",
      "description": "区间低值"
    },
    "supplementFrequency": {
      "type": "string"
    }
  },
  "title": "DimSupplementAlterRuleReq"
}
```

<a id="schema-02cae453d82c"></a>
## DimSupplementAttachReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimDateStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "deptKey": {
      "type": "integer",
      "format": "int32"
    },
    "dimDateStr": {
      "type": "string"
    },
    "endDate": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorId": {
      "type": "string"
    },
    "startDate": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    }
  },
  "title": "DimSupplementAttachReq"
}
```

<a id="schema-dc059cbb48b0"></a>
## DimSupplementConfigReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `caliberNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dim1DataKeys` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dim1DataNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dim1Key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim1Name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2DataKeys` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dim2DataNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dim2Key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2Name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimManagerName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimRelations` | `{"type":"array","items":{"originalRef":"DimSupplementRelationReq","$ref":"#/definitions/DimSupplementRelationReq"}}`<br>模型：[DimSupplementRelationReq](../models/D.md#schema-6d664a3e13f6) | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorDimRelations` | `{"type":"array","items":{"originalRef":"IndicatorDimRelationReq","$ref":"#/definitions/IndicatorDimRelationReq"}}`<br>模型：[IndicatorDimRelationReq](../models/I.md#schema-74579cc1b46e) | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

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
    "caliberNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dim1DataKeys": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dim1DataNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dim1Key": {
      "type": "string"
    },
    "dim1Name": {
      "type": "string"
    },
    "dim2DataKeys": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dim2DataNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dim2Key": {
      "type": "string"
    },
    "dim2Name": {
      "type": "string"
    },
    "dimManagerName": {
      "type": "string"
    },
    "dimRelations": {
      "type": "array",
      "items": {
        "originalRef": "DimSupplementRelationReq",
        "$ref": "#/definitions/DimSupplementRelationReq"
      }
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorDimRelations": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorDimRelationReq",
        "$ref": "#/definitions/IndicatorDimRelationReq"
      }
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "DimSupplementConfigReq"
}
```

<a id="schema-7b727a94a66b"></a>
## DimSupplementDataAuditReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `arraignAuditSuccess` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimRelationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `ids` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `submitAll` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementYear` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "arraignAuditSuccess": {
      "type": "string"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32"
    },
    "ids": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "submitAll": {
      "type": "boolean"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "supplementYear": {
      "type": "string"
    }
  },
  "title": "DimSupplementDataAuditReq"
}
```

<a id="schema-40549da87f08"></a>
## DimSupplementDataReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrlList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dataIndex` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimRelationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `value` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrlList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "caliberCode": {
      "type": "string"
    },
    "dataId": {
      "type": "integer",
      "format": "int64"
    },
    "dataIndex": {
      "type": "integer",
      "format": "int32"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "remark": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "supplementYear": {
      "type": "string"
    },
    "value": {
      "type": "string"
    }
  },
  "title": "DimSupplementDataReq"
}
```

<a id="schema-c38cac5c6230"></a>
## DimSupplementDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dataId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dataId": {
      "type": "integer",
      "format": "int64"
    },
    "supplementFrequency": {
      "type": "string"
    }
  },
  "title": "DimSupplementDetailReq"
}
```

<a id="schema-7be05b501696"></a>
## DimSupplementIndicatorAttachReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrlList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimRelationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrlList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "caliberCode": {
      "type": "string"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    }
  },
  "title": "DimSupplementIndicatorAttachReq"
}
```

<a id="schema-73bcbe6c09cb"></a>
## DimSupplementQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dim1Key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim1Values` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2Key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2Values` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `filterDeptIndicators` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `filterDimValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isShowSamePeriod` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSupplementCompleted` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchRoleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dim1Key": {
      "type": "string"
    },
    "dim1Values": {
      "type": "string"
    },
    "dim2Key": {
      "type": "string"
    },
    "dim2Values": {
      "type": "string"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "filterDeptIndicators": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "filterDimValue": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32"
    },
    "isShowSamePeriod": {
      "type": "integer",
      "format": "int32"
    },
    "isSupplementCompleted": {
      "type": "integer",
      "format": "int32"
    },
    "searchName": {
      "type": "string"
    },
    "searchRoleId": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "supplementYear": {
      "type": "string"
    },
    "themeId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "DimSupplementQueryReq"
}
```

<a id="schema-6d664a3e13f6"></a>
## DimSupplementRelationReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dim1DataKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dim1DataName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2DataKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dim2DataName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `enableSupplement` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dim1DataKey": {
      "type": "integer",
      "format": "int64"
    },
    "dim1DataName": {
      "type": "string"
    },
    "dim2DataKey": {
      "type": "integer",
      "format": "int64"
    },
    "dim2DataName": {
      "type": "string"
    },
    "enableSupplement": {
      "type": "integer",
      "format": "int32"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "DimSupplementRelationReq"
}
```

<a id="schema-6eca759d6b2e"></a>
## Dimens

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `cate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chartType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimSummaryId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldChName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fieldNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `kzwdFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `label` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `options` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `summaryId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "cate": {
      "type": "string"
    },
    "chName": {
      "type": "string"
    },
    "chartType": {
      "type": "string"
    },
    "dimSummaryId": {
      "type": "string"
    },
    "fieldChName": {
      "type": "string"
    },
    "fieldNo": {
      "type": "string"
    },
    "groupName": {
      "type": "string"
    },
    "kzwdFlag": {
      "type": "string"
    },
    "label": {
      "type": "string"
    },
    "options": {
      "type": "string"
    },
    "summaryId": {
      "type": "string"
    },
    "tableNo": {
      "type": "string"
    },
    "type": {
      "type": "string"
    }
  },
  "title": "Dimens"
}
```

<a id="schema-c594bb7870a8"></a>
## DimensionConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chartType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"originalRef":"DimensionConfig","$ref":"#/definitions/DimensionConfig"}}`<br>模型：[DimensionConfig](../models/D.md#schema-c594bb7870a8) | 未列为必填 | 未声明 |
| `dimCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimMemo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendColumns` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `nextDimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextKzKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextKzValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restrictFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `wdkzKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `wdkzLb` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `wdkzName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `wdkzTable` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "chartType": {
      "type": "string"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "DimensionConfig",
        "$ref": "#/definitions/DimensionConfig"
      }
    },
    "dimCode": {
      "type": "string"
    },
    "dimKey": {
      "type": "string"
    },
    "dimMemo": {
      "type": "string"
    },
    "dimName": {
      "type": "string"
    },
    "dimTable": {
      "type": "string"
    },
    "extendColumns": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "nextDimKey": {
      "type": "string"
    },
    "nextKzKey": {
      "type": "string"
    },
    "nextKzValue": {
      "type": "string"
    },
    "remark": {
      "type": "string"
    },
    "restrictFlag": {
      "type": "integer",
      "format": "int32"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "wdkzKey": {
      "type": "string"
    },
    "wdkzLb": {
      "type": "string"
    },
    "wdkzName": {
      "type": "string"
    },
    "wdkzTable": {
      "type": "string"
    }
  },
  "title": "DimensionConfig"
}
```

<a id="schema-2eb4cf6eabb2"></a>
## DimensionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `ascOrDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `key` | `{"type":"string","description":"维度表维度key"}` | 是 | 维度表维度key |
| `page` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pageNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchKey` | `{"type":"string","description":"查询值"}` | 未列为必填 | 查询值 |
| `searchKeyValue` | `{"type":"string","description":"根据key的值去查询"}` | 未列为必填 | 根据key的值去查询 |
| `tableCode` | `{"type":"string","description":"维度表"}` | 是 | 维度表 |
| `type` | `{"type":"string","description":"查找类型 code,name,key"}` | 未列为必填 | 查找类型 code,name,key |
| `whereSql` | `{"type":"string","description":"where条件"}` | 未列为必填 | where条件 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "key",
    "tableCode"
  ],
  "properties": {
    "ascOrDesc": {
      "type": "string"
    },
    "key": {
      "type": "string",
      "description": "维度表维度key"
    },
    "page": {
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
    "searchKey": {
      "type": "string",
      "description": "查询值"
    },
    "searchKeyValue": {
      "type": "string",
      "description": "根据key的值去查询"
    },
    "tableCode": {
      "type": "string",
      "description": "维度表"
    },
    "type": {
      "type": "string",
      "description": "查找类型 code,name,key"
    },
    "whereSql": {
      "type": "string",
      "description": "where条件"
    }
  },
  "title": "DimensionReq"
}
```

<a id="schema-92ef5245aefe"></a>
## DomainCodeReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `level` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "level": {
      "type": "integer",
      "format": "int32"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "DomainCodeReq"
}
```

<a id="schema-7a51a76711f0"></a>
## DomainIndicator

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `standardName` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "standardName": {
      "type": "string"
    }
  },
  "title": "DomainIndicator"
}
```

<a id="schema-97dab7e1ec00"></a>
## DomainIndicatorListReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `busiZbRuleCode` | `{"type":"string","description":"业务域znRuleCode"}` | 未列为必填 | 业务域znRuleCode |
| `dimMappingId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainType` | `{"type":"integer","format":"int32","description":"0业务域 1规范域 2管理域"}` | 未列为必填 | 0业务域 1规范域 2管理域 |
| `isSupplementFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchBusinessCode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string","description":" 指标代码/名称"}` | 未列为必填 |  指标代码/名称 |
| `themCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `zbRuleCode` | `{"type":"string","description":"要添加指标的规范域或者管理域的znRuleCode"}` | 未列为必填 | 要添加指标的规范域或者管理域的znRuleCode |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "busiZbRuleCode": {
      "type": "string",
      "description": "业务域znRuleCode"
    },
    "dimMappingId": {
      "type": "integer",
      "format": "int64"
    },
    "dimYear": {
      "type": "string"
    },
    "domainType": {
      "type": "integer",
      "format": "int32",
      "description": "0业务域 1规范域 2管理域"
    },
    "isSupplementFlag": {
      "type": "integer",
      "format": "int32"
    },
    "roleId": {
      "type": "string"
    },
    "searchBusinessCode": {
      "type": "boolean"
    },
    "searchKeyWord": {
      "type": "string",
      "description": " 指标代码/名称"
    },
    "themCode": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "zbRuleCode": {
      "type": "string",
      "description": "要添加指标的规范域或者管理域的znRuleCode"
    }
  },
  "title": "DomainIndicatorListReq"
}
```

<a id="schema-78190faa6c47"></a>
## DownLoadReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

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
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "DownLoadReq"
}
```

<a id="schema-3a9fe3d31ac9"></a>
## DrillDownDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `allColumns` | `{"type":"array","items":{"originalRef":"IndicatorDrillDownConfig","$ref":"#/definitions/IndicatorDrillDownConfig"}}`<br>模型：[IndicatorDrillDownConfig](../models/I.md#schema-1a5b85e3ddcd) | 未列为必填 | 未声明 |
| `checkedColumns` | `{"type":"array","items":{"originalRef":"columnConfig","$ref":"#/definitions/columnConfig"}}`<br>模型：[columnConfig](../models/C.md#schema-ec0607e3503e) | 未列为必填 | 未声明 |
| `childItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `childItemName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `config` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `customSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `enable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `promptFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `promptMsg` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "allColumns": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorDrillDownConfig",
        "$ref": "#/definitions/IndicatorDrillDownConfig"
      }
    },
    "checkedColumns": {
      "type": "array",
      "items": {
        "originalRef": "columnConfig",
        "$ref": "#/definitions/columnConfig"
      }
    },
    "childItemId": {
      "type": "integer",
      "format": "int64"
    },
    "childItemName": {
      "type": "string"
    },
    "config": {
      "type": "string"
    },
    "configType": {
      "type": "integer",
      "format": "int32"
    },
    "customSql": {
      "type": "string"
    },
    "distinctFlag": {
      "type": "string"
    },
    "enable": {
      "type": "integer",
      "format": "int32"
    },
    "promptFlag": {
      "type": "integer",
      "format": "int32"
    },
    "promptMsg": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "DrillDownDetail"
}
```

<a id="schema-d56c128aa9ae"></a>
## DveCallReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `changeTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `content` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "changeTime": {
      "type": "string"
    },
    "content": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    }
  },
  "title": "DveCallReq"
}
```

<a id="schema-70843ed851bd"></a>
## DvePublicaCaliberBindReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dimTableNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dveIndicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dveIndicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dveIndicatorTypeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dveReqParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dveRespParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `evaluableDql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `publicCaliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dimTableNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dveIndicatorId": {
      "type": "string"
    },
    "dveIndicatorName": {
      "type": "string"
    },
    "dveIndicatorTypeName": {
      "type": "string"
    },
    "dveReqParams": {
      "type": "string"
    },
    "dveRespParams": {
      "type": "string"
    },
    "evaluableDql": {
      "type": "string"
    },
    "factTableName": {
      "type": "string"
    },
    "publicCaliberId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "DvePublicaCaliberBindReq"
}
```

<a id="schema-195562d9fa2e"></a>
## DwdTableReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberConfigType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimSequenceColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisDistributedColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisKeyColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisKeyType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hdwDimTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isIncrementTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `planStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableChildItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableGroupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseTableName": {
      "type": "string"
    },
    "caliberConfigType": {
      "type": "integer",
      "format": "int32"
    },
    "dimSequenceColumn": {
      "type": "string"
    },
    "distinctFlag": {
      "type": "string"
    },
    "dorisDistributedColumn": {
      "type": "string"
    },
    "dorisKeyColumn": {
      "type": "string"
    },
    "dorisKeyType": {
      "type": "string"
    },
    "hdwDimTableName": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isIncrementTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "planStepId": {
      "type": "integer",
      "format": "int64"
    },
    "remark": {
      "type": "string"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64"
    },
    "tableDesc": {
      "type": "string"
    },
    "tableGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "tableGroupName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "tableType": {
      "type": "string"
    }
  },
  "title": "DwdTableReq"
}
```

<a id="schema-2a5a7dab8290"></a>
## DwsTableColumnReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attributeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateFormula` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateFormulaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `colDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `colName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnGroupByField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `columnLength` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnMappingList` | `{"type":"array","items":{"originalRef":"TableColumnMappingReq","$ref":"#/definitions/TableColumnMappingReq"}}`<br>模型：[TableColumnMappingReq](../models/T.md#schema-9ad4653f30c5) | 未列为必填 | 未声明 |
| `columnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `decimalDigits` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `defaultValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnLength` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fromConditionList` | `{"type":"array","items":{"originalRef":"ColumnFromConditionReq","$ref":"#/definitions/ColumnFromConditionReq"}}`<br>模型：[ColumnFromConditionReq](../models/C.md#schema-8406e85657c7) | 未列为必填 | 未声明 |
| `groupList` | `{"type":"array","items":{"originalRef":"TableColumnConditionGroupReq","$ref":"#/definitions/TableColumnConditionGroupReq"}}`<br>模型：[TableColumnConditionGroupReq](../models/T.md#schema-3fc3776a4b58) | 未列为必填 | 未声明 |
| `isDynamic` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPrimary` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `lineFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `masterCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nullAble` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sameTempColumnIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `valueFormula` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `whereConditionList` | `{"type":"array","items":{"originalRef":"ColumnWhereConditionReq","$ref":"#/definitions/ColumnWhereConditionReq"}}`<br>模型：[ColumnWhereConditionReq](../models/C.md#schema-33aeb135c598) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attributeName": {
      "type": "string"
    },
    "calculateFormula": {
      "type": "string"
    },
    "calculateFormulaName": {
      "type": "string"
    },
    "calculateMethod": {
      "type": "string"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32"
    },
    "colDesc": {
      "type": "string"
    },
    "colName": {
      "type": "string"
    },
    "columnAlias": {
      "type": "string"
    },
    "columnGroupByField": {
      "type": "string"
    },
    "columnId": {
      "type": "integer",
      "format": "int64"
    },
    "columnLength": {
      "type": "string"
    },
    "columnMappingList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnMappingReq",
        "$ref": "#/definitions/TableColumnMappingReq"
      }
    },
    "columnType": {
      "type": "string"
    },
    "decimalDigits": {
      "type": "integer",
      "format": "int32"
    },
    "defaultValue": {
      "type": "string"
    },
    "dependTableColumnDesc": {
      "type": "string"
    },
    "dependTableColumnLength": {
      "type": "string"
    },
    "dependTableColumnName": {
      "type": "string"
    },
    "dependTableColumnType": {
      "type": "string"
    },
    "dependTableDesc": {
      "type": "string"
    },
    "dependTableName": {
      "type": "string"
    },
    "fromConditionList": {
      "type": "array",
      "items": {
        "originalRef": "ColumnFromConditionReq",
        "$ref": "#/definitions/ColumnFromConditionReq"
      }
    },
    "groupList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnConditionGroupReq",
        "$ref": "#/definitions/TableColumnConditionGroupReq"
      }
    },
    "isDynamic": {
      "type": "integer",
      "format": "int32"
    },
    "isPrimary": {
      "type": "integer",
      "format": "int32"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "lineFlag": {
      "type": "integer",
      "format": "int32"
    },
    "masterCalculateMethod": {
      "type": "string"
    },
    "nullAble": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "sameTempColumnIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "tableName": {
      "type": "string"
    },
    "tableType": {
      "type": "string"
    },
    "tempCalculateMethod": {
      "type": "string"
    },
    "valueFormula": {
      "type": "string"
    },
    "whereConditionList": {
      "type": "array",
      "items": {
        "originalRef": "ColumnWhereConditionReq",
        "$ref": "#/definitions/ColumnWhereConditionReq"
      }
    }
  },
  "title": "DwsTableColumnReq"
}
```

<a id="schema-8cb4f457eb18"></a>
## DwsTableReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberConfigType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimSequenceColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisDistributedColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisKeyColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisKeyType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hdwDimTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isIncrementTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `planStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableChildItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableGroupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseTableName": {
      "type": "string"
    },
    "caliberConfigType": {
      "type": "integer",
      "format": "int32"
    },
    "dimSequenceColumn": {
      "type": "string"
    },
    "distinctFlag": {
      "type": "string"
    },
    "dorisDistributedColumn": {
      "type": "string"
    },
    "dorisKeyColumn": {
      "type": "string"
    },
    "dorisKeyType": {
      "type": "string"
    },
    "hdwDimTableName": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isIncrementTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "planStepId": {
      "type": "integer",
      "format": "int64"
    },
    "remark": {
      "type": "string"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64"
    },
    "tableDesc": {
      "type": "string"
    },
    "tableGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "tableGroupName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "tableType": {
      "type": "string"
    }
  },
  "title": "DwsTableReq"
}
```
