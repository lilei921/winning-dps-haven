# Schema 模型：Q

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-QualityRuleItemDto"></a>
## QualityRuleItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ruleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ruleName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `enabled` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `resultId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `checkTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hdwValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `biValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ywValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dwsValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ywHdwDeviationRate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hdwDwsDeviationRate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dwsBiDeviationRate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `checkResult` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `period` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `countDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dateFormat` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `counts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hdwSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `biSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ywSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dwsSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `category` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetConsistentResult` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "ruleCode": {
      "type": "string"
    },
    "ruleName": {
      "type": "string"
    },
    "enabled": {
      "type": "boolean"
    },
    "resultId": {
      "type": "string"
    },
    "clusterId": {
      "type": "string"
    },
    "clusterName": {
      "type": "string"
    },
    "targetId": {
      "type": "string"
    },
    "targetName": {
      "type": "string"
    },
    "statDate": {
      "type": "string"
    },
    "checkTime": {
      "type": "string"
    },
    "hdwValue": {
      "type": "string"
    },
    "biValue": {
      "type": "string"
    },
    "ywValue": {
      "type": "string"
    },
    "dwsValue": {
      "type": "string"
    },
    "ywHdwDeviationRate": {
      "type": "string"
    },
    "hdwDwsDeviationRate": {
      "type": "string"
    },
    "dwsBiDeviationRate": {
      "type": "string"
    },
    "checkResult": {
      "type": "string"
    },
    "period": {
      "type": "string"
    },
    "countDate": {
      "type": "string"
    },
    "dateFormat": {
      "type": "string"
    },
    "startDate": {
      "type": "string"
    },
    "endDate": {
      "type": "string"
    },
    "counts": {
      "type": "string"
    },
    "hdwSql": {
      "type": "string"
    },
    "biSql": {
      "type": "string"
    },
    "ywSql": {
      "type": "string"
    },
    "dwsSql": {
      "type": "string"
    },
    "category": {
      "type": "string"
    },
    "targetConsistentResult": {
      "type": "string"
    }
  }
}
```


<a id="schema-QualityRulesDto"></a>
## QualityRulesDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `rules` | `{"type":"array","items":{"$ref":"#/components/schemas/QualityRuleItemDto"}}`<br>模型：[QualityRuleItemDto](../models/Q.md#schema-QualityRuleItemDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "rules": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/QualityRuleItemDto"
      }
    }
  }
}
```
