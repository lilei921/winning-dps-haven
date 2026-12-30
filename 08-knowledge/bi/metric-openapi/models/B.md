# Schema 模型：B

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-5302842052a6"></a>
## BatchDownLoadReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `ids` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "ids": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "BatchDownLoadReq"
}
```

<a id="schema-5ce1cd7535e2"></a>
## BiMobileMenuReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `resourceCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "resourceCode": {
      "type": "string"
    }
  },
  "title": "BiMobileMenuReq"
}
```

<a id="schema-9b558be693ca"></a>
## BiQaNoticeSummaryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptKey` | `{"type":"array","description":"科室代理键列表，包含-1时不按科室过滤","items":{"type":"integer","format":"int64"}}` | 是 | 科室代理键列表，包含-1时不按科室过滤 |
| `endDate` | `{"type":"string","description":"结束日期，支持yyyy-MM-dd、yyyy-MM-dd HH:mm:ss"}` | 是 | 结束日期，支持yyyy-MM-dd、yyyy-MM-dd HH:mm:ss |
| `hospitalKey` | `{"type":"array","description":"院区代理键列表，包含-1时不按院区过滤","items":{"type":"integer","format":"int64"}}` | 是 | 院区代理键列表，包含-1时不按院区过滤 |
| `startDate` | `{"type":"string","description":"起始日期，支持yyyy-MM-dd、yyyy-MM-dd HH:mm:ss"}` | 是 | 起始日期，支持yyyy-MM-dd、yyyy-MM-dd HH:mm:ss |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "deptKey",
    "endDate",
    "hospitalKey",
    "startDate"
  ],
  "properties": {
    "deptKey": {
      "type": "array",
      "description": "科室代理键列表，包含-1时不按科室过滤",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "endDate": {
      "type": "string",
      "description": "结束日期，支持yyyy-MM-dd、yyyy-MM-dd HH:mm:ss"
    },
    "hospitalKey": {
      "type": "array",
      "description": "院区代理键列表，包含-1时不按院区过滤",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "startDate": {
      "type": "string",
      "description": "起始日期，支持yyyy-MM-dd、yyyy-MM-dd HH:mm:ss"
    }
  },
  "title": "BiQaNoticeSummaryReq"
}
```

<a id="schema-1c0dc6ec864d"></a>
## BusinessReportDataReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"指标口径编码"}` | 是 | 指标口径编码 |
| `month` | `{"type":"string","description":"月份，格式 yyyy-MM"}` | 是 | 月份，格式 yyyy-MM |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCode",
    "month"
  ],
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "指标口径编码"
    },
    "month": {
      "type": "string",
      "description": "月份，格式 yyyy-MM"
    }
  },
  "title": "BusinessReportDataReq"
}
```

<a id="schema-81a3e32b4390"></a>
## BusinessReportIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `reportType` | `{"type":"string","description":"报表类型编码（可选，为空时返回配置中全部口径）"}` | 未列为必填 | 报表类型编码（可选，为空时返回配置中全部口径） |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "reportType": {
      "type": "string",
      "description": "报表类型编码（可选，为空时返回配置中全部口径）"
    }
  },
  "title": "BusinessReportIndicatorReq"
}
```
