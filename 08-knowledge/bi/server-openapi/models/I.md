# Schema 模型：I

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-55ef8f319189"></a>
## IndexHeadConfigReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `headThemeConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `skinThemeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "headThemeConfig": {
      "type": "string"
    },
    "skinThemeCode": {
      "type": "string"
    }
  },
  "title": "IndexHeadConfigReq"
}
```

<a id="schema-7ad1f4851afd"></a>
## IndicatorDataPoint

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dateField` | `{"type":"string","description":"时间字段/维度"}` | 是 | 时间字段/维度 |
| `value` | `{"type":"object","description":"数据值"}` | 是 | 数据值 |
| `valueKey` | `{"type":"string","description":"值对应的指标口径/键名"}` | 是 | 值对应的指标口径/键名 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "dateField",
    "value",
    "valueKey"
  ],
  "properties": {
    "dateField": {
      "type": "string",
      "description": "时间字段/维度"
    },
    "value": {
      "type": "object",
      "description": "数据值"
    },
    "valueKey": {
      "type": "string",
      "description": "值对应的指标口径/键名"
    }
  },
  "title": "IndicatorDataPoint"
}
```

<a id="schema-c1bbd9c364ee"></a>
## IndicatorDetailGather

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "map": {
      "type": "object"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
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
  "title": "IndicatorDetailGather"
}
```

<a id="schema-d7b106bbc12c"></a>
## IndicatorDetailGather_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "map": {
      "type": "object"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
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
  "title": "IndicatorDetailGather_1"
}
```

<a id="schema-50461d0dca60"></a>
## IndicatorDwpGatherCalDto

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
| `indicatorGatherId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rsCndExp` | `{"originalRef":"RsCndExp","$ref":"#/definitions/RsCndExp"}`<br>模型：[RsCndExp](../models/R.md#schema-d95c866a3a05) | 未列为必填 | 未声明 |
| `rsOrders` | `{"type":"array","items":{"originalRef":"RsOrders","$ref":"#/definitions/RsOrders"}}`<br>模型：[RsOrders](../models/R.md#schema-598ea47ac04a) | 未列为必填 | 未声明 |
| `rsTop` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `scopeCndExp` | `{"originalRef":"ScopeCndExp","$ref":"#/definitions/ScopeCndExp"}`<br>模型：[ScopeCndExp](../models/S.md#schema-e5ff86e227b1) | 未列为必填 | 未声明 |
| `seriesName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seriesType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemType` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "indicatorGatherId": {
      "type": "string"
    },
    "indicatorGatherIndexId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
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
      "format": "int32"
    },
    "scopeCndExp": {
      "originalRef": "ScopeCndExp",
      "$ref": "#/definitions/ScopeCndExp"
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
    "systemType": {
      "type": "string"
    },
    "tableShowType": {
      "type": "string"
    }
  },
  "title": "IndicatorDwpGatherCalDto"
}
```

<a id="schema-e9f4382ee291"></a>
## IndicatorExportDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `exportType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorGatherCalDto` | `{"originalRef":"IndicatorDwpGatherCalDto","$ref":"#/definitions/IndicatorDwpGatherCalDto"}`<br>模型：[IndicatorDwpGatherCalDto](../models/I.md#schema-50461d0dca60) | 未列为必填 | 未声明 |
| `url` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "exportType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorGatherCalDto": {
      "originalRef": "IndicatorDwpGatherCalDto",
      "$ref": "#/definitions/IndicatorDwpGatherCalDto"
    },
    "url": {
      "type": "string"
    }
  },
  "title": "IndicatorExportDto"
}
```

<a id="schema-1734258127ad"></a>
## IndicatorExportDto_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `exportType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorGatherCalDto` | `{"originalRef":"IndicatorGatherCalDto","$ref":"#/definitions/IndicatorGatherCalDto"}`<br>模型：[IndicatorGatherCalDto](../models/I.md#schema-200ddb32e39c) | 未列为必填 | 未声明 |
| `url` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "exportType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorGatherCalDto": {
      "originalRef": "IndicatorGatherCalDto",
      "$ref": "#/definitions/IndicatorGatherCalDto"
    },
    "url": {
      "type": "string"
    }
  },
  "title": "IndicatorExportDto_1"
}
```

<a id="schema-200ddb32e39c"></a>
## IndicatorGatherCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `avgValue` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `baseYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calcDim` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `callerId` | `{"type":"string","description":"调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW"}` | 未列为必填 | 调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW |
| `chartType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `coefficient` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `comName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `compositeGroup` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dataShowExt` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `decimalNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deptLevel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `devMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `dimExtendColumns` | `{"type":"object","description":"统计维度扩展字段","additionalProperties":{"type":"array","items":{"originalRef":"ColumnComment","$ref":"#/definitions/ColumnComment"}}}`<br>模型：[ColumnComment](../models/C.md#schema-b05eaaf92d7e) | 未列为必填 | 统计维度扩展字段 |
| `dimXName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `drillCodeForXAxis` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fixedTimeKeyAttr` | `{"type":"boolean","description":"时间维度属性固定"}` | 未列为必填 | 时间维度属性固定 |
| `frozen` | `{"type":"integer","format":"int32","description":"是否使用固化表 0:不使用 1:使用"}` | 未列为必填 | 是否使用固化表 0:不使用 1:使用 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorCaliberCode` | `{"type":"string","description":"指标编码"}` | 是 | 指标编码 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 是 | 指标ID |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `interactionEventsParams` | `{"type":"array","items":{"originalRef":"InteractionEventsParam","$ref":"#/definitions/InteractionEventsParam"}}`<br>模型：[InteractionEventsParam](../models/I.md#schema-f0f74f5a854b) | 未列为必填 | 未声明 |
| `isDrill` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `jgdm` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ljfs` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `maxValue` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `recordId` | `{"type":"integer","format":"int64","description":"固化备份记录ID，非空时按备份记录过滤"}` | 未列为必填 | 固化备份记录ID，非空时按备份记录过滤 |
| `rootChartType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `rsCndExp` | `{"originalRef":"RsCndExp_1","$ref":"#/definitions/RsCndExp_1"}`<br>模型：[RsCndExp_1](../models/R.md#schema-f6ed1070bb78) | 未列为必填 | 未声明 |
| `rsOrders` | `{"type":"array","items":{"originalRef":"RsOrders_1","$ref":"#/definitions/RsOrders_1"}}`<br>模型：[RsOrders_1](../models/R.md#schema-7c696dcb8f5e) | 未列为必填 | 未声明 |
| `rsTop` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `samePeriodType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scopeCndExp` | `{"originalRef":"ScopeCndExp_1","$ref":"#/definitions/ScopeCndExp_1"}`<br>模型：[ScopeCndExp_1](../models/S.md#schema-2e1874bee286) | 未列为必填 | 未声明 |
| `selectDim` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seriesName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seriesType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `standardId` | `{"type":"string","description":"规范域ID"}` | 是 | 规范域ID |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sumAtHeadOrTail` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableShowType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableTotal` | `{"type":"boolean","description":"表格合计"}` | 未列为必填 | 表格合计 |
| `tbIndicatorNames` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `timKeyShowNum` | `{"type":"integer","format":"int32","description":"图表时间维度专用，如果X轴没有6条数据，则需要补齐6条"}` | 未列为必填 | 图表时间维度专用，如果X轴没有6条数据，则需要补齐6条 |
| `token` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tqIndicatorNames` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `useAuth` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `useCache` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `xdateSupplement` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "indicatorCaliberCode",
    "indicatorId",
    "standardId"
  ],
  "properties": {
    "avgValue": {
      "type": "boolean"
    },
    "baseYear": {
      "type": "string"
    },
    "calcDim": {
      "type": "string"
    },
    "callerId": {
      "type": "string",
      "description": "调用方服务标识; JXKH,ZLZB,YYFX,DF,DATAVIEW"
    },
    "chartType": {
      "type": "integer",
      "format": "int32"
    },
    "coefficient": {
      "type": "number",
      "format": "double"
    },
    "comName": {
      "type": "string"
    },
    "compositeGroup": {
      "type": "boolean"
    },
    "dataShowExt": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "decimalNum": {
      "type": "integer",
      "format": "int32"
    },
    "deptLevel": {
      "type": "integer",
      "format": "int32"
    },
    "devMode": {
      "type": "boolean"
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
    "dimXName": {
      "type": "string"
    },
    "drillCodeForXAxis": {
      "type": "string"
    },
    "endDateKey": {
      "type": "string"
    },
    "endTimeKey": {
      "type": "string"
    },
    "fixedTimeKeyAttr": {
      "type": "boolean",
      "description": "时间维度属性固定"
    },
    "frozen": {
      "type": "integer",
      "format": "int32",
      "description": "是否使用固化表 0:不使用 1:使用"
    },
    "hospitalSoids": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorCaliberCode": {
      "type": "string",
      "description": "指标编码"
    },
    "indicatorGatherIndexId": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorName": {
      "type": "string"
    },
    "interactionEventsParams": {
      "type": "array",
      "items": {
        "originalRef": "InteractionEventsParam",
        "$ref": "#/definitions/InteractionEventsParam"
      }
    },
    "isDrill": {
      "type": "boolean"
    },
    "jgdm": {
      "type": "string"
    },
    "ljfs": {
      "type": "string"
    },
    "maxValue": {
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
    "rootChartType": {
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
    "samePeriodType": {
      "type": "string"
    },
    "scopeCndExp": {
      "originalRef": "ScopeCndExp_1",
      "$ref": "#/definitions/ScopeCndExp_1"
    },
    "selectDim": {
      "type": "string"
    },
    "seriesName": {
      "type": "string"
    },
    "seriesType": {
      "type": "integer",
      "format": "int32"
    },
    "standardId": {
      "type": "string",
      "description": "规范域ID"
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
    "sumAtHeadOrTail": {
      "type": "integer",
      "format": "int32"
    },
    "tableShowType": {
      "type": "string"
    },
    "tableTotal": {
      "type": "boolean",
      "description": "表格合计"
    },
    "tbIndicatorNames": {
      "type": "string"
    },
    "themeCode": {
      "type": "string"
    },
    "timKeyShowNum": {
      "type": "integer",
      "format": "int32",
      "description": "图表时间维度专用，如果X轴没有6条数据，则需要补齐6条"
    },
    "token": {
      "type": "string"
    },
    "tqIndicatorNames": {
      "type": "string"
    },
    "useAuth": {
      "type": "boolean"
    },
    "useCache": {
      "type": "boolean"
    },
    "xdateSupplement": {
      "type": "boolean"
    }
  },
  "title": "IndicatorGatherCalDto"
}
```

<a id="schema-b702201f0b9e"></a>
## IndicatorGatherDrillDownDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `drillDown` | `{"originalRef":"DrillDown","$ref":"#/definitions/DrillDown"}`<br>模型：[DrillDown](../models/D.md#schema-8b53257c0922) | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scopeCndExp` | `{"originalRef":"ScopeCndExp","$ref":"#/definitions/ScopeCndExp"}`<br>模型：[ScopeCndExp](../models/S.md#schema-e5ff86e227b1) | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "drillDown": {
      "originalRef": "DrillDown",
      "$ref": "#/definitions/DrillDown"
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
    "scopeCndExp": {
      "originalRef": "ScopeCndExp",
      "$ref": "#/definitions/ScopeCndExp"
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
    }
  },
  "title": "IndicatorGatherDrillDownDto"
}
```

<a id="schema-48c1dee81639"></a>
## IndicatorGatherDrillDownDto_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `drillDown` | `{"originalRef":"DrillDown_1","$ref":"#/definitions/DrillDown_1"}`<br>模型：[DrillDown_1](../models/D.md#schema-6f7a667d5591) | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scopeCndExp` | `{"originalRef":"ScopeCndExp_1","$ref":"#/definitions/ScopeCndExp_1"}`<br>模型：[ScopeCndExp_1](../models/S.md#schema-2e1874bee286) | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTimeKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "drillDown": {
      "originalRef": "DrillDown_1",
      "$ref": "#/definitions/DrillDown_1"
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
    "scopeCndExp": {
      "originalRef": "ScopeCndExp_1",
      "$ref": "#/definitions/ScopeCndExp_1"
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
    }
  },
  "title": "IndicatorGatherDrillDownDto_1"
}
```

<a id="schema-01f2a8e99a7f"></a>
## IndicatorOverViewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnKeys` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dateType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKeys` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `hqFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `themeType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tqFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnKeys": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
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
    "themeType": {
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

<a id="schema-10f859a09cc8"></a>
## IndicatorOverviewReportResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `additionalComment` | `{"type":"string","description":"补充说明"}` | 未列为必填 | 补充说明 |
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `caliberDescription` | `{"type":"string","description":"口径说明"}` | 未列为必填 | 口径说明 |
| `condition` | `{"type":"string","description":"条件/表达式"}` | 未列为必填 | 条件/表达式 |
| `configCode` | `{"type":"string","description":"配置编码"}` | 是 | 配置编码 |
| `configName` | `{"type":"string","description":"配置名称"}` | 是 | 配置名称 |
| `dataList` | `{"type":"array","description":"数据点列表（包含时间字段、值、值键名）","items":{"originalRef":"IndicatorDataPoint","$ref":"#/definitions/IndicatorDataPoint"}}`<br>模型：[IndicatorDataPoint](../models/I.md#schema-7ad1f4851afd) | 未列为必填 | 数据点列表（包含时间字段、值、值键名） |
| `empty` | `{"type":"boolean","description":"是否为空结果"}` | 未列为必填 | 是否为空结果 |
| `evaluationValue` | `{"type":"string","description":"评价标准值"}` | 未列为必填 | 评价标准值 |
| `groupCode` | `{"type":"string","description":"分组编码"}` | 未列为必填 | 分组编码 |
| `indicatorDefinition` | `{"type":"string","description":"指标定义"}` | 未列为必填 | 指标定义 |
| `indicatorId` | `{"type":"string","description":"指标Id"}` | 未列为必填 | 指标Id |
| `indicatorMark` | `{"type":"string","description":"指标标识名称"}` | 未列为必填 | 指标标识名称 |
| `isDirectory` | `{"type":"string","description":"是否目录节点 1-节点 0-叶子"}` | 未列为必填 | 是否目录节点 1-节点 0-叶子 |
| `responsibleDepartments` | `{"type":"string","description":"责任部门"}` | 未列为必填 | 责任部门 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序号"}` | 未列为必填 | 排序号 |
| `standardStatus` | `{"type":"integer","format":"int32","description":"是否达标：1-达标，0-未达标，空-无法判断"}` | 未列为必填 | 是否达标：1-达标，0-未达标，空-无法判断 |
| `type` | `{"type":"string","description":"类型：report-上报，indicator-指标，sql-SQL 模型"}` | 未列为必填 | 类型：report-上报，indicator-指标，sql-SQL 模型 |
| `unit` | `{"type":"string","description":"单位"}` | 未列为必填 | 单位 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "configCode",
    "configName"
  ],
  "properties": {
    "additionalComment": {
      "type": "string",
      "description": "补充说明"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
    },
    "caliberDescription": {
      "type": "string",
      "description": "口径说明"
    },
    "condition": {
      "type": "string",
      "description": "条件/表达式"
    },
    "configCode": {
      "type": "string",
      "description": "配置编码"
    },
    "configName": {
      "type": "string",
      "description": "配置名称"
    },
    "dataList": {
      "type": "array",
      "description": "数据点列表（包含时间字段、值、值键名）",
      "items": {
        "originalRef": "IndicatorDataPoint",
        "$ref": "#/definitions/IndicatorDataPoint"
      }
    },
    "empty": {
      "type": "boolean",
      "description": "是否为空结果"
    },
    "evaluationValue": {
      "type": "string",
      "description": "评价标准值"
    },
    "groupCode": {
      "type": "string",
      "description": "分组编码"
    },
    "indicatorDefinition": {
      "type": "string",
      "description": "指标定义"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标Id"
    },
    "indicatorMark": {
      "type": "string",
      "description": "指标标识名称"
    },
    "isDirectory": {
      "type": "string",
      "description": "是否目录节点 1-节点 0-叶子"
    },
    "responsibleDepartments": {
      "type": "string",
      "description": "责任部门"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序号"
    },
    "standardStatus": {
      "type": "integer",
      "format": "int32",
      "description": "是否达标：1-达标，0-未达标，空-无法判断"
    },
    "type": {
      "type": "string",
      "description": "类型：report-上报，indicator-指标，sql-SQL 模型"
    },
    "unit": {
      "type": "string",
      "description": "单位"
    }
  },
  "title": "IndicatorOverviewReportResult"
}
```

<a id="schema-ba2345692007"></a>
## IndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `config` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `iconPath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStandardName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberAlias": {
      "type": "string"
    },
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "config": {
      "type": "string"
    },
    "domainId": {
      "type": "integer",
      "format": "int64"
    },
    "iconPath": {
      "type": "string"
    },
    "indicatorCode": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorStandardName": {
      "type": "string"
    }
  },
  "title": "IndicatorReq"
}
```

<a id="schema-f0f74f5a854b"></a>
## InteractionEventsParam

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
  "title": "InteractionEventsParam"
}
```
