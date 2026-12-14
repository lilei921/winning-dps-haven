# Schema 模型：C

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-626333833da4"></a>
## CalculationReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","description":"口径编码","items":{"type":"string"}}` | 是 | 口径编码 |
| `callerId` | `{"type":"string","description":"调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW"}` | 未列为必填 | 调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW |
| `deptKeys` | `{"type":"array","description":"科室id，-1为全部","items":{"type":"string"}}` | 未列为必填 | 科室id，-1为全部 |
| `doctorKeys` | `{"type":"array","description":"医生id，-1为全部","items":{"type":"string"}}` | 未列为必填 | 医生id，-1为全部 |
| `endDateKey` | `{"type":"string","description":"统计结束时间"}` | 是 | 统计结束时间 |
| `hospitalKeys` | `{"type":"array","description":"医院id，-1为全部","items":{"type":"string"}}` | 是 | 医院id，-1为全部 |
| `startDateKey` | `{"type":"string","description":"统计开始时间"}` | 是 | 统计开始时间 |
| `statisticDims` | `{"type":"array","description":"统计维度","items":{"type":"string"}}` | 是 | 统计维度 |
| `statisticPeriod` | `{"type":"string","description":"统计周期","enum":["HOUR","DATE","WEEK","MONTH","SEASON","SEASON2","YEAR"]}` | 是 | 统计周期 |
| `wardKeys` | `{"type":"array","description":"病区id，-1为全部","items":{"type":"string"}}` | 未列为必填 | 病区id，-1为全部 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCodes",
    "endDateKey",
    "hospitalKeys",
    "startDateKey",
    "statisticDims",
    "statisticPeriod"
  ],
  "properties": {
    "caliberCodes": {
      "type": "array",
      "description": "口径编码",
      "items": {
        "type": "string"
      }
    },
    "callerId": {
      "type": "string",
      "description": "调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW"
    },
    "deptKeys": {
      "type": "array",
      "description": "科室id，-1为全部",
      "items": {
        "type": "string"
      }
    },
    "doctorKeys": {
      "type": "array",
      "description": "医生id，-1为全部",
      "items": {
        "type": "string"
      }
    },
    "endDateKey": {
      "type": "string",
      "description": "统计结束时间"
    },
    "hospitalKeys": {
      "type": "array",
      "description": "医院id，-1为全部",
      "items": {
        "type": "string"
      }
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
      "description": "统计周期",
      "enum": [
        "HOUR",
        "DATE",
        "WEEK",
        "MONTH",
        "SEASON",
        "SEASON2",
        "YEAR"
      ]
    },
    "wardKeys": {
      "type": "array",
      "description": "病区id，-1为全部",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "CalculationReq"
}
```

<a id="schema-40fefe87d0ea"></a>
## CaliberConfirmAdsDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsCondition` | `{"type":"string","description":"ads条件"}` | 未列为必填 | ads条件 |
| `adsTableDesc` | `{"type":"string","description":"ADS表备注"}` | 未列为必填 | ADS表备注 |
| `adsTableName` | `{"type":"string","description":"ADS表名"}` | 未列为必填 | ADS表名 |
| `adsTimekeySource` | `{"type":"string","description":"ADS timekey对应的dws业务时间"}` | 未列为必填 | ADS timekey对应的dws业务时间 |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `dwsDetailList` | `{"type":"array","items":{"originalRef":"CaliberConfirmDwsDetailReq","$ref":"#/definitions/CaliberConfirmDwsDetailReq"}}`<br>模型：[CaliberConfirmDwsDetailReq](../models/C.md#schema-4095c94ef720) | 未列为必填 | 未声明 |
| `hospitalOrgName` | `{"type":"string","description":"医院机构(多个逗号分割)"}` | 未列为必填 | 医院机构(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsCondition": {
      "type": "string",
      "description": "ads条件"
    },
    "adsTableDesc": {
      "type": "string",
      "description": "ADS表备注"
    },
    "adsTableName": {
      "type": "string",
      "description": "ADS表名"
    },
    "adsTimekeySource": {
      "type": "string",
      "description": "ADS timekey对应的dws业务时间"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "dwsDetailList": {
      "type": "array",
      "items": {
        "originalRef": "CaliberConfirmDwsDetailReq",
        "$ref": "#/definitions/CaliberConfirmDwsDetailReq"
      }
    },
    "hospitalOrgName": {
      "type": "string",
      "description": "医院机构(多个逗号分割)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "CaliberConfirmAdsDetailReq"
}
```

<a id="schema-cef9436b3798"></a>
## CaliberConfirmConditionDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dwsColumnConditionDesc` | `{"type":"string","description":"DWS字段条件配置"}` | 未列为必填 | DWS字段条件配置 |
| `dwsGenerateId` | `{"type":"integer","format":"int64","description":"dws生成表的ID"}` | 未列为必填 | dws生成表的ID |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberName` | `{"type":"string","description":"公共口径名字"}` | 未列为必填 | 公共口径名字 |
| `publicCaliberId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dwsColumnConditionDesc": {
      "type": "string",
      "description": "DWS字段条件配置"
    },
    "dwsGenerateId": {
      "type": "integer",
      "format": "int64",
      "description": "dws生成表的ID"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberName": {
      "type": "string",
      "description": "公共口径名字"
    },
    "publicCaliberId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "CaliberConfirmConditionDetailReq"
}
```

<a id="schema-4095c94ef720"></a>
## CaliberConfirmDwsDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsGenerateId` | `{"type":"integer","format":"int64","description":"ads生成表的主键"}` | 未列为必填 | ads生成表的主键 |
| `conditionDetailList` | `{"type":"array","items":{"originalRef":"CaliberConfirmConditionDetailReq","$ref":"#/definitions/CaliberConfirmConditionDetailReq"}}`<br>模型：[CaliberConfirmConditionDetailReq](../models/C.md#schema-cef9436b3798) | 未列为必填 | 未声明 |
| `dwsColumnDesc` | `{"type":"string","description":"DWS字段备注"}` | 未列为必填 | DWS字段备注 |
| `dwsColumnName` | `{"type":"string","description":"DWS字段名"}` | 未列为必填 | DWS字段名 |
| `dwsCondition` | `{"type":"string","description":"ads条件"}` | 未列为必填 | ads条件 |
| `dwsTableDesc` | `{"type":"string","description":"DWS表备注"}` | 未列为必填 | DWS表备注 |
| `dwsTableName` | `{"type":"string","description":"DWS表名"}` | 未列为必填 | DWS表名 |
| `hospitalOrgName` | `{"type":"string","description":"医院机构(多个逗号分割)"}` | 未列为必填 | 医院机构(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberName` | `{"type":"string","description":"公共口径名称"}` | 未列为必填 | 公共口径名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsGenerateId": {
      "type": "integer",
      "format": "int64",
      "description": "ads生成表的主键"
    },
    "conditionDetailList": {
      "type": "array",
      "items": {
        "originalRef": "CaliberConfirmConditionDetailReq",
        "$ref": "#/definitions/CaliberConfirmConditionDetailReq"
      }
    },
    "dwsColumnDesc": {
      "type": "string",
      "description": "DWS字段备注"
    },
    "dwsColumnName": {
      "type": "string",
      "description": "DWS字段名"
    },
    "dwsCondition": {
      "type": "string",
      "description": "ads条件"
    },
    "dwsTableDesc": {
      "type": "string",
      "description": "DWS表备注"
    },
    "dwsTableName": {
      "type": "string",
      "description": "DWS表名"
    },
    "hospitalOrgName": {
      "type": "string",
      "description": "医院机构(多个逗号分割)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberName": {
      "type": "string",
      "description": "公共口径名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "CaliberConfirmDwsDetailReq"
}
```

<a id="schema-9f59ef123473"></a>
## CaliberConfirmQueryReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deliverCaliberConfirmStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deliverCaliberSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `reportIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `searchWord` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deliverCaliberConfirmStatus": {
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
  "title": "CaliberConfirmQueryReqVo"
}
```

<a id="schema-985f6cd832d8"></a>
## CancelGroupReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `groupCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "groupCode": {
      "type": "string"
    },
    "themeType": {
      "type": "string"
    }
  },
  "title": "CancelGroupReq"
}
```

<a id="schema-4ebdfff9d38c"></a>
## ChainConfirmQueryReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `calculateStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `calculateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chainConfirmStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deliverCaliberSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSupplement` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "calculateStatus": {
      "type": "integer",
      "format": "int32"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "chainConfirmStatus": {
      "type": "integer",
      "format": "int32"
    },
    "deliverCaliberSource": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32"
    },
    "isSupplement": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "ChainConfirmQueryReqVo"
}
```

<a id="schema-b05eaaf92d7e"></a>
## ColumnComment

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `value` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "name": {
      "type": "string"
    },
    "value": {
      "type": "string"
    }
  },
  "title": "ColumnComment"
}
```

<a id="schema-8406e85657c7"></a>
## ColumnFromConditionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fromTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `joinType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `onContent` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fromTableName": {
      "type": "string"
    },
    "joinType": {
      "type": "string"
    },
    "onContent": {
      "type": "string"
    },
    "tableAlias": {
      "type": "string"
    }
  },
  "title": "ColumnFromConditionReq"
}
```

<a id="schema-33aeb135c598"></a>
## ColumnWhereConditionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `depends` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expressionField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expressionFieldDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPublicCaliber` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `publicCaliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `targetValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "depends": {
      "type": "string"
    },
    "expressionField": {
      "type": "string"
    },
    "expressionFieldDesc": {
      "type": "string"
    },
    "isPublicCaliber": {
      "type": "integer",
      "format": "int32"
    },
    "operator": {
      "type": "string"
    },
    "publicCaliberId": {
      "type": "integer",
      "format": "int64"
    },
    "targetValue": {
      "type": "string"
    },
    "type": {
      "type": "string"
    }
  },
  "title": "ColumnWhereConditionReq"
}
```

<a id="schema-18794b2a1009"></a>
## CopyIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorCategoryId` | `{"type":"integer","format":"int64","description":"指标类型ID"}` | 未列为必填 | 指标类型ID |
| `indicatorClassificationFullPathName` | `{"type":"string","description":"指标分类全路径名称"}` | 未列为必填 | 指标分类全路径名称 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64","description":"指标分类ID"}` | 未列为必填 | 指标分类ID |
| `indicatorId` | `{"type":"string","description":"源指标ID"}` | 是 | 源指标ID |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "indicatorId"
  ],
  "properties": {
    "indicatorCategoryId": {
      "type": "integer",
      "format": "int64",
      "description": "指标类型ID"
    },
    "indicatorClassificationFullPathName": {
      "type": "string",
      "description": "指标分类全路径名称"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64",
      "description": "指标分类ID"
    },
    "indicatorId": {
      "type": "string",
      "description": "源指标ID"
    }
  },
  "title": "CopyIndicatorReq"
}
```

<a id="schema-e342dec9e441"></a>
## CustomAnalyzeReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `deptId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fileName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDelete` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `keyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `minioFilePath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryId": {
      "type": "integer",
      "format": "int64"
    },
    "deptId": {
      "type": "integer",
      "format": "int64"
    },
    "endTime": {
      "type": "string"
    },
    "fileName": {
      "type": "string"
    },
    "isDelete": {
      "type": "integer",
      "format": "int32"
    },
    "keyWord": {
      "type": "string"
    },
    "minioFilePath": {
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
    "startTime": {
      "type": "string"
    },
    "status": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "CustomAnalyzeReq"
}
```

<a id="schema-ec0607e3503e"></a>
## columnConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `checked` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `colDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `colName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnConfigMx` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sort` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "checked": {
      "type": "integer",
      "format": "int32"
    },
    "colDesc": {
      "type": "string"
    },
    "colName": {
      "type": "string"
    },
    "columnConfigMx": {
      "type": "object"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "sort": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "columnConfig"
}
```
