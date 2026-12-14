# Schema 模型：P

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-ed6bbe2dc729"></a>
## PageBean«IndicatorOverviewReportResult»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `lists` | `{"type":"array","items":{"originalRef":"IndicatorOverviewReportResult","$ref":"#/definitions/IndicatorOverviewReportResult"}}`<br>模型：[IndicatorOverviewReportResult](../models/I.md#schema-10f859a09cc8) | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `totalPage` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `totalSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "lists": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorOverviewReportResult",
        "$ref": "#/definitions/IndicatorOverviewReportResult"
      }
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "totalPage": {
      "type": "integer",
      "format": "int32"
    },
    "totalSize": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "PageBean«IndicatorOverviewReportResult»"
}
```

<a id="schema-6893f6256d92"></a>
## PageParams

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"type":"object","description":"查询参数"}` | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "type": "object",
      "description": "查询参数"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams",
  "description": "分页参数"
}
```

<a id="schema-0f6271f10ec1"></a>
## PageParams«AppCenterMajorVersion»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCenterMajorVersion","$ref":"#/definitions/AppCenterMajorVersion"}`<br>模型：[AppCenterMajorVersion](../models/A.md#schema-d69721fb1bea) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "AppCenterMajorVersion",
      "$ref": "#/definitions/AppCenterMajorVersion"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«AppCenterMajorVersion»",
  "description": "分页参数"
}
```

<a id="schema-1c87650863e9"></a>
## PageParams«AppCenterMinorVersion»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCenterMinorVersion","$ref":"#/definitions/AppCenterMinorVersion"}`<br>模型：[AppCenterMinorVersion](../models/A.md#schema-081a7b5c8fa9) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "AppCenterMinorVersion",
      "$ref": "#/definitions/AppCenterMinorVersion"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«AppCenterMinorVersion»",
  "description": "分页参数"
}
```

<a id="schema-c6ac721568a5"></a>
## PageParams«AppCenterPackageInfo»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCenterPackageInfo","$ref":"#/definitions/AppCenterPackageInfo"}`<br>模型：[AppCenterPackageInfo](../models/A.md#schema-7635ab7a4fcc) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "AppCenterPackageInfo",
      "$ref": "#/definitions/AppCenterPackageInfo"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«AppCenterPackageInfo»",
  "description": "分页参数"
}
```

<a id="schema-5f2162a432ae"></a>
## PageParams«AppCenterRegistSite»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCenterRegistSite","$ref":"#/definitions/AppCenterRegistSite"}`<br>模型：[AppCenterRegistSite](../models/A.md#schema-871be54609d1) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "AppCenterRegistSite",
      "$ref": "#/definitions/AppCenterRegistSite"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«AppCenterRegistSite»",
  "description": "分页参数"
}
```

<a id="schema-6fa55315a1f6"></a>
## PageParams«AppClientNews»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppClientNews","$ref":"#/definitions/AppClientNews"}`<br>模型：[AppClientNews](../models/A.md#schema-19a85e9e3d57) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "AppClientNews",
      "$ref": "#/definitions/AppClientNews"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«AppClientNews»",
  "description": "分页参数"
}
```

<a id="schema-aba080c32e78"></a>
## PageParams«BiScheduleInstance»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"BiScheduleInstance","$ref":"#/definitions/BiScheduleInstance"}`<br>模型：[BiScheduleInstance](../models/B.md#schema-d20cdc5be0ad) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "BiScheduleInstance",
      "$ref": "#/definitions/BiScheduleInstance"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«BiScheduleInstance»",
  "description": "分页参数"
}
```

<a id="schema-17bb974420e4"></a>
## PageParams«BiScheduleJob»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"BiScheduleJob","$ref":"#/definitions/BiScheduleJob"}`<br>模型：[BiScheduleJob](../models/B.md#schema-8b996d1d87f0) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "BiScheduleJob",
      "$ref": "#/definitions/BiScheduleJob"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«BiScheduleJob»",
  "description": "分页参数"
}
```

<a id="schema-b591b2256ecf"></a>
## PageParams«DeliverIndicatorReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DeliverIndicatorReq","$ref":"#/definitions/DeliverIndicatorReq"}`<br>模型：[DeliverIndicatorReq](../models/D.md#schema-627de9a8d62c) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DeliverIndicatorReq",
      "$ref": "#/definitions/DeliverIndicatorReq"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DeliverIndicatorReq»",
  "description": "分页参数"
}
```

<a id="schema-002897b5b26e"></a>
## PageParams«DvAnalysisConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvAnalysisConfig","$ref":"#/definitions/DvAnalysisConfig"}`<br>模型：[DvAnalysisConfig](../models/D.md#schema-dcc1094e46bf) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvAnalysisConfig",
      "$ref": "#/definitions/DvAnalysisConfig"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvAnalysisConfig»",
  "description": "分页参数"
}
```

<a id="schema-970a493dfd9c"></a>
## PageParams«DvDataExportLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDataExportLog","$ref":"#/definitions/DvDataExportLog"}`<br>模型：[DvDataExportLog](../models/D.md#schema-3ada9e7b4a84) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDataExportLog",
      "$ref": "#/definitions/DvDataExportLog"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDataExportLog»",
  "description": "分页参数"
}
```

<a id="schema-f8fa8645e262"></a>
## PageParams«DvDataModelCategory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDataModelCategory","$ref":"#/definitions/DvDataModelCategory"}`<br>模型：[DvDataModelCategory](../models/D.md#schema-0a97b47647e9) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDataModelCategory",
      "$ref": "#/definitions/DvDataModelCategory"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDataModelCategory»",
  "description": "分页参数"
}
```

<a id="schema-d9585686fead"></a>
## PageParams«DvDataModelSqlConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDataModelSqlConfig","$ref":"#/definitions/DvDataModelSqlConfig"}`<br>模型：[DvDataModelSqlConfig](../models/D.md#schema-c7d50f25905b) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDataModelSqlConfig",
      "$ref": "#/definitions/DvDataModelSqlConfig"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDataModelSqlConfig»",
  "description": "分页参数"
}
```

<a id="schema-199d2cc06b92"></a>
## PageParams«DvDataModel»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDataModel","$ref":"#/definitions/DvDataModel"}`<br>模型：[DvDataModel](../models/D.md#schema-9ec2b4a45cf8) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDataModel",
      "$ref": "#/definitions/DvDataModel"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDataModel»",
  "description": "分页参数"
}
```

<a id="schema-e451e516380a"></a>
## PageParams«DvDataSource»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDataSource","$ref":"#/definitions/DvDataSource"}`<br>模型：[DvDataSource](../models/D.md#schema-291d4ad39367) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDataSource",
      "$ref": "#/definitions/DvDataSource"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDataSource»",
  "description": "分页参数"
}
```

<a id="schema-dab6e8582f1c"></a>
## PageParams«DvDemoProcedureData»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDemoProcedureData","$ref":"#/definitions/DvDemoProcedureData"}`<br>模型：[DvDemoProcedureData](../models/D.md#schema-c927bd26e2c7) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDemoProcedureData",
      "$ref": "#/definitions/DvDemoProcedureData"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDemoProcedureData»",
  "description": "分页参数"
}
```

<a id="schema-f753f36c4579"></a>
## PageParams«DvDemoProcedure»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDemoProcedure","$ref":"#/definitions/DvDemoProcedure"}`<br>模型：[DvDemoProcedure](../models/D.md#schema-5c6bb23f140b) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDemoProcedure",
      "$ref": "#/definitions/DvDemoProcedure"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDemoProcedure»",
  "description": "分页参数"
}
```

<a id="schema-0b29cc7f890e"></a>
## PageParams«DvDictCategory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDictCategory","$ref":"#/definitions/DvDictCategory"}`<br>模型：[DvDictCategory](../models/D.md#schema-30a413eb3555) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDictCategory",
      "$ref": "#/definitions/DvDictCategory"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDictCategory»",
  "description": "分页参数"
}
```

<a id="schema-e468739bfabc"></a>
## PageParams«DvDict»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvDict","$ref":"#/definitions/DvDict"}`<br>模型：[DvDict](../models/D.md#schema-13356050d6dd) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvDict",
      "$ref": "#/definitions/DvDict"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvDict»",
  "description": "分页参数"
}
```

<a id="schema-82d2c3266e40"></a>
## PageParams«DvFilterItem»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvFilterItem","$ref":"#/definitions/DvFilterItem"}`<br>模型：[DvFilterItem](../models/D.md#schema-bf6b757fa8f6) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvFilterItem",
      "$ref": "#/definitions/DvFilterItem"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvFilterItem»",
  "description": "分页参数"
}
```

<a id="schema-b79ac69c00f9"></a>
## PageParams«DvFilter»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvFilter","$ref":"#/definitions/DvFilter"}`<br>模型：[DvFilter](../models/D.md#schema-ef0db16581d2) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvFilter",
      "$ref": "#/definitions/DvFilter"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvFilter»",
  "description": "分页参数"
}
```

<a id="schema-17483bd9b9ef"></a>
## PageParams«DvGraphsCategory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvGraphsCategory","$ref":"#/definitions/DvGraphsCategory"}`<br>模型：[DvGraphsCategory](../models/D.md#schema-ff694331b12f) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvGraphsCategory",
      "$ref": "#/definitions/DvGraphsCategory"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvGraphsCategory»",
  "description": "分页参数"
}
```

<a id="schema-0d51d84be50d"></a>
## PageParams«DvGraphsChartCodeHistory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvGraphsChartCodeHistory","$ref":"#/definitions/DvGraphsChartCodeHistory"}`<br>模型：[DvGraphsChartCodeHistory](../models/D.md#schema-308a0397e00f) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvGraphsChartCodeHistory",
      "$ref": "#/definitions/DvGraphsChartCodeHistory"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvGraphsChartCodeHistory»",
  "description": "分页参数"
}
```

<a id="schema-a95e6f16edb1"></a>
## PageParams«DvGraphsChartConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvGraphsChartConfig","$ref":"#/definitions/DvGraphsChartConfig"}`<br>模型：[DvGraphsChartConfig](../models/D.md#schema-399e598fdd76) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvGraphsChartConfig",
      "$ref": "#/definitions/DvGraphsChartConfig"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvGraphsChartConfig»",
  "description": "分页参数"
}
```

<a id="schema-552cf0ce0e28"></a>
## PageParams«DvGraphsChart»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvGraphsChart","$ref":"#/definitions/DvGraphsChart"}`<br>模型：[DvGraphsChart](../models/D.md#schema-847670721f70) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvGraphsChart",
      "$ref": "#/definitions/DvGraphsChart"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvGraphsChart»",
  "description": "分页参数"
}
```

<a id="schema-4b6d7f12697d"></a>
## PageParams«DvMap»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvMap","$ref":"#/definitions/DvMap"}`<br>模型：[DvMap](../models/D.md#schema-76edd7e3800e) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvMap",
      "$ref": "#/definitions/DvMap"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvMap»",
  "description": "分页参数"
}
```

<a id="schema-9d546e7e6176"></a>
## PageParams«DvReport»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvReport","$ref":"#/definitions/DvReport"}`<br>模型：[DvReport](../models/D.md#schema-ba44b899c195) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvReport",
      "$ref": "#/definitions/DvReport"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvReport»",
  "description": "分页参数"
}
```

<a id="schema-d7c88b4fee9f"></a>
## PageParams«DvScreenCategory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvScreenCategory","$ref":"#/definitions/DvScreenCategory"}`<br>模型：[DvScreenCategory](../models/D.md#schema-b95f1b431d90) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvScreenCategory",
      "$ref": "#/definitions/DvScreenCategory"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvScreenCategory»",
  "description": "分页参数"
}
```

<a id="schema-fb8bbaa22095"></a>
## PageParams«DvScreenFilter»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvScreenFilter","$ref":"#/definitions/DvScreenFilter"}`<br>模型：[DvScreenFilter](../models/D.md#schema-f3d8cd4b11bf) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvScreenFilter",
      "$ref": "#/definitions/DvScreenFilter"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvScreenFilter»",
  "description": "分页参数"
}
```

<a id="schema-f7aaa31f8e34"></a>
## PageParams«DvScreen»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvScreen","$ref":"#/definitions/DvScreen"}`<br>模型：[DvScreen](../models/D.md#schema-3e71316a14f6) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvScreen",
      "$ref": "#/definitions/DvScreen"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvScreen»",
  "description": "分页参数"
}
```

<a id="schema-508902e116fc"></a>
## PageParams«DvTheme»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DvTheme","$ref":"#/definitions/DvTheme"}`<br>模型：[DvTheme](../models/D.md#schema-a8163d0f4a33) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DvTheme",
      "$ref": "#/definitions/DvTheme"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DvTheme»",
  "description": "分页参数"
}
```

<a id="schema-6070c53cb46d"></a>
## PageParams«IndicatorDetailGather»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"IndicatorDetailGather","$ref":"#/definitions/IndicatorDetailGather"}`<br>模型：[IndicatorDetailGather](../models/I.md#schema-c1bbd9c364ee) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "IndicatorDetailGather",
      "$ref": "#/definitions/IndicatorDetailGather"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«IndicatorDetailGather»",
  "description": "分页参数"
}
```

<a id="schema-e7f872f4c20e"></a>
## PageParams«IndicatorDetailGather»_1

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"IndicatorDetailGather_1","$ref":"#/definitions/IndicatorDetailGather_1"}`<br>模型：[IndicatorDetailGather_1](../models/I.md#schema-d7b106bbc12c) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "IndicatorDetailGather_1",
      "$ref": "#/definitions/IndicatorDetailGather_1"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«IndicatorDetailGather»_1",
  "description": "分页参数"
}
```

<a id="schema-dfad5b788905"></a>
## PageParams«MenuIndicatorListReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"MenuIndicatorListReq","$ref":"#/definitions/MenuIndicatorListReq"}`<br>模型：[MenuIndicatorListReq](../models/M.md#schema-5dfdb37d60b5) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "MenuIndicatorListReq",
      "$ref": "#/definitions/MenuIndicatorListReq"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«MenuIndicatorListReq»",
  "description": "分页参数"
}
```

<a id="schema-792ae712ee14"></a>
## PageParams«MobileJobMessage»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"MobileJobMessage","$ref":"#/definitions/MobileJobMessage"}`<br>模型：[MobileJobMessage](../models/M.md#schema-45929fdbad1b) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "MobileJobMessage",
      "$ref": "#/definitions/MobileJobMessage"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«MobileJobMessage»",
  "description": "分页参数"
}
```

<a id="schema-803f14dbb430"></a>
## PageParams«MobilePageConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"MobilePageConfig","$ref":"#/definitions/MobilePageConfig"}`<br>模型：[MobilePageConfig](../models/M.md#schema-3ce6873c363e) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "MobilePageConfig",
      "$ref": "#/definitions/MobilePageConfig"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«MobilePageConfig»",
  "description": "分页参数"
}
```

<a id="schema-341df7471ab9"></a>
## PageParams«MsgHistory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"MsgHistory","$ref":"#/definitions/MsgHistory"}`<br>模型：[MsgHistory](../models/M.md#schema-1d0c3b4e3a40) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "MsgHistory",
      "$ref": "#/definitions/MsgHistory"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«MsgHistory»",
  "description": "分页参数"
}
```

<a id="schema-d9e88518f4b5"></a>
## PageParams«MsgTemplate»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"MsgTemplate","$ref":"#/definitions/MsgTemplate"}`<br>模型：[MsgTemplate](../models/M.md#schema-265fffa7f842) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "MsgTemplate",
      "$ref": "#/definitions/MsgTemplate"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«MsgTemplate»",
  "description": "分页参数"
}
```

<a id="schema-c723fa72fb2b"></a>
## PageParams«MsgUserInfo»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"MsgUserInfo","$ref":"#/definitions/MsgUserInfo"}`<br>模型：[MsgUserInfo](../models/M.md#schema-361fadcab947) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "MsgUserInfo",
      "$ref": "#/definitions/MsgUserInfo"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«MsgUserInfo»",
  "description": "分页参数"
}
```

<a id="schema-c17959314915"></a>
## PageParams«SqlModelReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SqlModelReq","$ref":"#/definitions/SqlModelReq"}`<br>模型：[SqlModelReq](../models/S.md#schema-80227fabcd92) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "SqlModelReq",
      "$ref": "#/definitions/SqlModelReq"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«SqlModelReq»",
  "description": "分页参数"
}
```

<a id="schema-2800c3f61330"></a>
## PageParams«SysBdReportLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SysBdReportLog","$ref":"#/definitions/SysBdReportLog"}`<br>模型：[SysBdReportLog](../models/S.md#schema-451ccae10074) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "SysBdReportLog",
      "$ref": "#/definitions/SysBdReportLog"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«SysBdReportLog»",
  "description": "分页参数"
}
```

<a id="schema-0fd359593179"></a>
## PageParams«SysConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SysConfig","$ref":"#/definitions/SysConfig"}`<br>模型：[SysConfig](../models/S.md#schema-d1ae86bc4a01) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "SysConfig",
      "$ref": "#/definitions/SysConfig"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«SysConfig»",
  "description": "分页参数"
}
```

<a id="schema-c2b4965e3251"></a>
## PageParams«SysLanguageDictionary»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SysLanguageDictionary","$ref":"#/definitions/SysLanguageDictionary"}`<br>模型：[SysLanguageDictionary](../models/S.md#schema-72977adc6adc) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "SysLanguageDictionary",
      "$ref": "#/definitions/SysLanguageDictionary"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«SysLanguageDictionary»",
  "description": "分页参数"
}
```

<a id="schema-8579145d58d1"></a>
## PageParams«SysOperLogReqVo»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SysOperLogReqVo","$ref":"#/definitions/SysOperLogReqVo"}`<br>模型：[SysOperLogReqVo](../models/S.md#schema-00dc3fe37018) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "SysOperLogReqVo",
      "$ref": "#/definitions/SysOperLogReqVo"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«SysOperLogReqVo»",
  "description": "分页参数"
}
```

<a id="schema-f970139e7a91"></a>
## PageParams«指标信息表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"指标信息表","$ref":"#/definitions/指标信息表"}`<br>模型：[指标信息表](../models/other.md#schema-b9b735de0efc) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "指标信息表",
      "$ref": "#/definitions/指标信息表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«指标信息表»",
  "description": "分页参数"
}
```

<a id="schema-c0c415ee0328"></a>
## PageParams«指标总览归档主表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"指标总览归档主表","$ref":"#/definitions/指标总览归档主表"}`<br>模型：[指标总览归档主表](../models/other.md#schema-4979315b5877) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "指标总览归档主表",
      "$ref": "#/definitions/指标总览归档主表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«指标总览归档主表»",
  "description": "分页参数"
}
```

<a id="schema-915cc8e83214"></a>
## PageParams«操作日志记录»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"操作日志记录","$ref":"#/definitions/操作日志记录"}`<br>模型：[操作日志记录](../models/other.md#schema-7a0387a795fc) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "操作日志记录",
      "$ref": "#/definitions/操作日志记录"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«操作日志记录»",
  "description": "分页参数"
}
```

<a id="schema-5477b067c2bd"></a>
## PageParams«权限菜单表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"权限菜单表","$ref":"#/definitions/权限菜单表"}`<br>模型：[权限菜单表](../models/other.md#schema-962e1f8aca0b) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "权限菜单表",
      "$ref": "#/definitions/权限菜单表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«权限菜单表»",
  "description": "分页参数"
}
```

<a id="schema-e5dcdf12bb81"></a>
## PageParams«用户信息表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"用户信息表_1","$ref":"#/definitions/用户信息表_1"}`<br>模型：[用户信息表_1](../models/other.md#schema-72d2a671cf40) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "用户信息表_1",
      "$ref": "#/definitions/用户信息表_1"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«用户信息表»",
  "description": "分页参数"
}
```

<a id="schema-f3b9f035a95b"></a>
## PageParams«移动指标权限表(角色菜单-指标权限)»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"移动指标权限表(角色菜单-指标权限)","$ref":"#/definitions/移动指标权限表(角色菜单-指标权限)"}`<br>模型：[移动指标权限表(角色菜单-指标权限)](../models/other.md#schema-3d42dc8df0de) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "移动指标权限表(角色菜单-指标权限)",
      "$ref": "#/definitions/移动指标权限表(角色菜单-指标权限)"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«移动指标权限表(角色菜单-指标权限)»",
  "description": "分页参数"
}
```

<a id="schema-342e8d6bc2ea"></a>
## PageParams«移动端页面指标调度任务»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"移动端页面指标调度任务","$ref":"#/definitions/移动端页面指标调度任务"}`<br>模型：[移动端页面指标调度任务](../models/other.md#schema-8d4d9c3cc5a7) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "移动端页面指标调度任务",
      "$ref": "#/definitions/移动端页面指标调度任务"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«移动端页面指标调度任务»",
  "description": "分页参数"
}
```

<a id="schema-6538167fbc3e"></a>
## PageParams«系统总览配置表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"系统总览配置表","$ref":"#/definitions/系统总览配置表"}`<br>模型：[系统总览配置表](../models/other.md#schema-406f978173a5) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "系统总览配置表",
      "$ref": "#/definitions/系统总览配置表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«系统总览配置表»",
  "description": "分页参数"
}
```

<a id="schema-4d6a3dfa02c6"></a>
## PageParams«组件元素表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"组件元素表","$ref":"#/definitions/组件元素表"}`<br>模型：[组件元素表](../models/other.md#schema-55d780902cfd) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "组件元素表",
      "$ref": "#/definitions/组件元素表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«组件元素表»",
  "description": "分页参数"
}
```

<a id="schema-15a88b407332"></a>
## PageParams«菜单-画布-指标关联关系表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"菜单-画布-指标关联关系表","$ref":"#/definitions/菜单-画布-指标关联关系表"}`<br>模型：[菜单-画布-指标关联关系表](../models/other.md#schema-54787191d18c) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "菜单-画布-指标关联关系表",
      "$ref": "#/definitions/菜单-画布-指标关联关系表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«菜单-画布-指标关联关系表»",
  "description": "分页参数"
}
```

<a id="schema-3d90c4f0df17"></a>
## PageParams«角色信息表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"角色信息表","$ref":"#/definitions/角色信息表"}`<br>模型：[角色信息表](../models/other.md#schema-bd7b043a48fb) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "角色信息表",
      "$ref": "#/definitions/角色信息表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«角色信息表»",
  "description": "分页参数"
}
```

<a id="schema-7de383a31a8a"></a>
## ParallelDataModelCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `componentId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataModelCalDto` | `{"originalRef":"DataModelCalDto","$ref":"#/definitions/DataModelCalDto"}`<br>模型：[DataModelCalDto](../models/D.md#schema-63b7995e7e9c) | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "componentId": {
      "type": "string"
    },
    "dataModelCalDto": {
      "originalRef": "DataModelCalDto",
      "$ref": "#/definitions/DataModelCalDto"
    },
    "traceid": {
      "type": "string"
    }
  },
  "title": "ParallelDataModelCalDto"
}
```
