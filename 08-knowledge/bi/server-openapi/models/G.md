# Schema 模型：G

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-7916d440c6b8"></a>
## GapDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `data1` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `data2` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDateKey2` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `flatRange` | `{"type":"number","format":"float"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDateKey2` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "data1": {
      "type": "object"
    },
    "data2": {
      "type": "object"
    },
    "endDateKey": {
      "type": "string"
    },
    "endDateKey2": {
      "type": "string"
    },
    "flatRange": {
      "type": "number",
      "format": "float"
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
    "startDateKey2": {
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
  "title": "GapDto"
}
```
