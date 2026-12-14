# Schema 模型：F

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-755ed7f05011"></a>
## FactorDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `dimName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "dimName": {
      "type": "string"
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
    "indicatorName": {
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
  "title": "FactorDto"
}
```

<a id="schema-d8f606a6a720"></a>
## ForecastDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `forecastEndDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `forecastStartDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "forecastEndDate": {
      "type": "string"
    },
    "forecastStartDate": {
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
  "title": "ForecastDto"
}
```
