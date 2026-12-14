# Schema 模型：P

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-62755253abe8"></a>
## PageParams«AppAnalyzeCategory»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppAnalyzeCategory","$ref":"#/definitions/AppAnalyzeCategory"}`<br>模型：[AppAnalyzeCategory](../models/A.md#schema-a8a69b3e65ac) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppAnalyzeCategory",
      "$ref": "#/definitions/AppAnalyzeCategory"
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
  "title": "PageParams«AppAnalyzeCategory»",
  "description": "分页参数"
}
```

<a id="schema-4583d26bd762"></a>
## PageParams«AppApplicationTheme»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppApplicationTheme","$ref":"#/definitions/AppApplicationTheme"}`<br>模型：[AppApplicationTheme](../models/A.md#schema-84b11d0eaf55) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppApplicationTheme",
      "$ref": "#/definitions/AppApplicationTheme"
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
  "title": "PageParams«AppApplicationTheme»",
  "description": "分页参数"
}
```

<a id="schema-f256c3f5296a"></a>
## PageParams«AppBloodAnalysisLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodAnalysisLog","$ref":"#/definitions/AppBloodAnalysisLog"}`<br>模型：[AppBloodAnalysisLog](../models/A.md#schema-49ed96375901) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodAnalysisLog",
      "$ref": "#/definitions/AppBloodAnalysisLog"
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
  "title": "PageParams«AppBloodAnalysisLog»",
  "description": "分页参数"
}
```

<a id="schema-451907f1b2c0"></a>
## PageParams«AppBloodAnalysisResult»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodAnalysisResult","$ref":"#/definitions/AppBloodAnalysisResult"}`<br>模型：[AppBloodAnalysisResult](../models/A.md#schema-ff13b05ba76e) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodAnalysisResult",
      "$ref": "#/definitions/AppBloodAnalysisResult"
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
  "title": "PageParams«AppBloodAnalysisResult»",
  "description": "分页参数"
}
```

<a id="schema-23272229b438"></a>
## PageParams«AppBloodColumnFromRelation»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodColumnFromRelation","$ref":"#/definitions/AppBloodColumnFromRelation"}`<br>模型：[AppBloodColumnFromRelation](../models/A.md#schema-cfc4b015af10) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodColumnFromRelation",
      "$ref": "#/definitions/AppBloodColumnFromRelation"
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
  "title": "PageParams«AppBloodColumnFromRelation»",
  "description": "分页参数"
}
```

<a id="schema-f0d0cdd2df29"></a>
## PageParams«AppBloodColumnRelation»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodColumnRelation","$ref":"#/definitions/AppBloodColumnRelation"}`<br>模型：[AppBloodColumnRelation](../models/A.md#schema-444186d153d7) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodColumnRelation",
      "$ref": "#/definitions/AppBloodColumnRelation"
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
  "title": "PageParams«AppBloodColumnRelation»",
  "description": "分页参数"
}
```

<a id="schema-a90817bd51d4"></a>
## PageParams«AppBloodColumnWhereRelation»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodColumnWhereRelation","$ref":"#/definitions/AppBloodColumnWhereRelation"}`<br>模型：[AppBloodColumnWhereRelation](../models/A.md#schema-ef1951c8441e) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodColumnWhereRelation",
      "$ref": "#/definitions/AppBloodColumnWhereRelation"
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
  "title": "PageParams«AppBloodColumnWhereRelation»",
  "description": "分页参数"
}
```

<a id="schema-0f3a89b05f3d"></a>
## PageParams«AppBloodTableColumn»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodTableColumn","$ref":"#/definitions/AppBloodTableColumn"}`<br>模型：[AppBloodTableColumn](../models/A.md#schema-41ea071609c5) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodTableColumn",
      "$ref": "#/definitions/AppBloodTableColumn"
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
  "title": "PageParams«AppBloodTableColumn»",
  "description": "分页参数"
}
```

<a id="schema-bd2074cfcc58"></a>
## PageParams«AppBloodTableInfo»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodTableInfo","$ref":"#/definitions/AppBloodTableInfo"}`<br>模型：[AppBloodTableInfo](../models/A.md#schema-230dd001b612) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodTableInfo",
      "$ref": "#/definitions/AppBloodTableInfo"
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
  "title": "PageParams«AppBloodTableInfo»",
  "description": "分页参数"
}
```

<a id="schema-635b768fa0ac"></a>
## PageParams«AppBloodTableRelation»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppBloodTableRelation","$ref":"#/definitions/AppBloodTableRelation"}`<br>模型：[AppBloodTableRelation](../models/A.md#schema-72332fc87d92) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppBloodTableRelation",
      "$ref": "#/definitions/AppBloodTableRelation"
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
  "title": "PageParams«AppBloodTableRelation»",
  "description": "分页参数"
}
```

<a id="schema-5719433d3cbf"></a>
## PageParams«AppCaliberGenerateAds»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberGenerateAds","$ref":"#/definitions/AppCaliberGenerateAds"}`<br>模型：[AppCaliberGenerateAds](../models/A.md#schema-eac15cdfde8c) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberGenerateAds",
      "$ref": "#/definitions/AppCaliberGenerateAds"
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
  "title": "PageParams«AppCaliberGenerateAds»",
  "description": "分页参数"
}
```

<a id="schema-80a7b83cea2c"></a>
## PageParams«AppCaliberGenerateDwsCondition»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberGenerateDwsCondition","$ref":"#/definitions/AppCaliberGenerateDwsCondition"}`<br>模型：[AppCaliberGenerateDwsCondition](../models/A.md#schema-8100c812a676) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberGenerateDwsCondition",
      "$ref": "#/definitions/AppCaliberGenerateDwsCondition"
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
  "title": "PageParams«AppCaliberGenerateDwsCondition»",
  "description": "分页参数"
}
```

<a id="schema-2335d2b14305"></a>
## PageParams«AppCaliberGenerateDwsHdw»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberGenerateDwsHdw","$ref":"#/definitions/AppCaliberGenerateDwsHdw"}`<br>模型：[AppCaliberGenerateDwsHdw](../models/A.md#schema-108127fe5b9f) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberGenerateDwsHdw",
      "$ref": "#/definitions/AppCaliberGenerateDwsHdw"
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
  "title": "PageParams«AppCaliberGenerateDwsHdw»",
  "description": "分页参数"
}
```

<a id="schema-cbe7066ab126"></a>
## PageParams«AppCaliberGenerateDwsOds»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberGenerateDwsOds","$ref":"#/definitions/AppCaliberGenerateDwsOds"}`<br>模型：[AppCaliberGenerateDwsOds](../models/A.md#schema-e3c5e7fc9643) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberGenerateDwsOds",
      "$ref": "#/definitions/AppCaliberGenerateDwsOds"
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
  "title": "PageParams«AppCaliberGenerateDwsOds»",
  "description": "分页参数"
}
```

<a id="schema-4b9c0d7812d3"></a>
## PageParams«AppCaliberGenerateDws»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberGenerateDws","$ref":"#/definitions/AppCaliberGenerateDws"}`<br>模型：[AppCaliberGenerateDws](../models/A.md#schema-de69afdad86e) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberGenerateDws",
      "$ref": "#/definitions/AppCaliberGenerateDws"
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
  "title": "PageParams«AppCaliberGenerateDws»",
  "description": "分页参数"
}
```

<a id="schema-c5309500b702"></a>
## PageParams«AppCaliberHdwTableColumnMetadata»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberHdwTableColumnMetadata","$ref":"#/definitions/AppCaliberHdwTableColumnMetadata"}`<br>模型：[AppCaliberHdwTableColumnMetadata](../models/A.md#schema-563299db12a3) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberHdwTableColumnMetadata",
      "$ref": "#/definitions/AppCaliberHdwTableColumnMetadata"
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
  "title": "PageParams«AppCaliberHdwTableColumnMetadata»",
  "description": "分页参数"
}
```

<a id="schema-85a29247e56f"></a>
## PageParams«AppCaliberPublicLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberPublicLog","$ref":"#/definitions/AppCaliberPublicLog"}`<br>模型：[AppCaliberPublicLog](../models/A.md#schema-02aeb403bf56) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberPublicLog",
      "$ref": "#/definitions/AppCaliberPublicLog"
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
  "title": "PageParams«AppCaliberPublicLog»",
  "description": "分页参数"
}
```

<a id="schema-f7267b6d1936"></a>
## PageParams«AppCaliberTableChildItem»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableChildItem","$ref":"#/definitions/AppCaliberTableChildItem"}`<br>模型：[AppCaliberTableChildItem](../models/A.md#schema-b4b89e8c3fce) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableChildItem",
      "$ref": "#/definitions/AppCaliberTableChildItem"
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
  "title": "PageParams«AppCaliberTableChildItem»",
  "description": "分页参数"
}
```

<a id="schema-1449d7511b49"></a>
## PageParams«AppCaliberTableColumnCondition»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableColumnCondition","$ref":"#/definitions/AppCaliberTableColumnCondition"}`<br>模型：[AppCaliberTableColumnCondition](../models/A.md#schema-4ea4fdf1c74c) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableColumnCondition",
      "$ref": "#/definitions/AppCaliberTableColumnCondition"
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
  "title": "PageParams«AppCaliberTableColumnCondition»",
  "description": "分页参数"
}
```

<a id="schema-8f4634319d79"></a>
## PageParams«AppCaliberTableColumnGroupMapping»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableColumnGroupMapping","$ref":"#/definitions/AppCaliberTableColumnGroupMapping"}`<br>模型：[AppCaliberTableColumnGroupMapping](../models/A.md#schema-d65fe235244c) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableColumnGroupMapping",
      "$ref": "#/definitions/AppCaliberTableColumnGroupMapping"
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
  "title": "PageParams«AppCaliberTableColumnGroupMapping»",
  "description": "分页参数"
}
```

<a id="schema-b8c09dcd5518"></a>
## PageParams«AppCaliberTableColumnLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableColumnLog","$ref":"#/definitions/AppCaliberTableColumnLog"}`<br>模型：[AppCaliberTableColumnLog](../models/A.md#schema-19e03309af42) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableColumnLog",
      "$ref": "#/definitions/AppCaliberTableColumnLog"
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
  "title": "PageParams«AppCaliberTableColumnLog»",
  "description": "分页参数"
}
```

<a id="schema-8e75b59d4790"></a>
## PageParams«AppCaliberTableColumnMapping»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableColumnMapping","$ref":"#/definitions/AppCaliberTableColumnMapping"}`<br>模型：[AppCaliberTableColumnMapping](../models/A.md#schema-b6ee84b88fbb) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableColumnMapping",
      "$ref": "#/definitions/AppCaliberTableColumnMapping"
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
  "title": "PageParams«AppCaliberTableColumnMapping»",
  "description": "分页参数"
}
```

<a id="schema-c8dbfbaeb21b"></a>
## PageParams«AppCaliberTableGroupField»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableGroupField","$ref":"#/definitions/AppCaliberTableGroupField"}`<br>模型：[AppCaliberTableGroupField](../models/A.md#schema-42214badea8e) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableGroupField",
      "$ref": "#/definitions/AppCaliberTableGroupField"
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
  "title": "PageParams«AppCaliberTableGroupField»",
  "description": "分页参数"
}
```

<a id="schema-399191015c20"></a>
## PageParams«AppCaliberTableLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCaliberTableLog","$ref":"#/definitions/AppCaliberTableLog"}`<br>模型：[AppCaliberTableLog](../models/A.md#schema-e9e651868008) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCaliberTableLog",
      "$ref": "#/definitions/AppCaliberTableLog"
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
  "title": "PageParams«AppCaliberTableLog»",
  "description": "分页参数"
}
```

<a id="schema-4429e8a6c4d6"></a>
## PageParams«AppCustomAnalyzeInfo»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppCustomAnalyzeInfo","$ref":"#/definitions/AppCustomAnalyzeInfo"}`<br>模型：[AppCustomAnalyzeInfo](../models/A.md#schema-a4ebaff8a860) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppCustomAnalyzeInfo",
      "$ref": "#/definitions/AppCustomAnalyzeInfo"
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
  "title": "PageParams«AppCustomAnalyzeInfo»",
  "description": "分页参数"
}
```

<a id="schema-9a7753488d23"></a>
## PageParams«AppDecisionFactorIndicator»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDecisionFactorIndicator","$ref":"#/definitions/AppDecisionFactorIndicator"}`<br>模型：[AppDecisionFactorIndicator](../models/A.md#schema-04ceab7b6bef) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDecisionFactorIndicator",
      "$ref": "#/definitions/AppDecisionFactorIndicator"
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
  "title": "PageParams«AppDecisionFactorIndicator»",
  "description": "分页参数"
}
```

<a id="schema-b8c72e905694"></a>
## PageParams«AppDecisionInfluenceIndicator»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDecisionInfluenceIndicator","$ref":"#/definitions/AppDecisionInfluenceIndicator"}`<br>模型：[AppDecisionInfluenceIndicator](../models/A.md#schema-82a144c77629) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDecisionInfluenceIndicator",
      "$ref": "#/definitions/AppDecisionInfluenceIndicator"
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
  "title": "PageParams«AppDecisionInfluenceIndicator»",
  "description": "分页参数"
}
```

<a id="schema-4ebf12374fc8"></a>
## PageParams«AppDecisionSceneConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDecisionSceneConfig","$ref":"#/definitions/AppDecisionSceneConfig"}`<br>模型：[AppDecisionSceneConfig](../models/A.md#schema-f34ffbcbd765) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDecisionSceneConfig",
      "$ref": "#/definitions/AppDecisionSceneConfig"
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
  "title": "PageParams«AppDecisionSceneConfig»",
  "description": "分页参数"
}
```

<a id="schema-2574251e6c55"></a>
## PageParams«AppDeliverCaliberConfirmLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDeliverCaliberConfirmLog","$ref":"#/definitions/AppDeliverCaliberConfirmLog"}`<br>模型：[AppDeliverCaliberConfirmLog](../models/A.md#schema-9f18e9a97a39) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDeliverCaliberConfirmLog",
      "$ref": "#/definitions/AppDeliverCaliberConfirmLog"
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
  "title": "PageParams«AppDeliverCaliberConfirmLog»",
  "description": "分页参数"
}
```

<a id="schema-0fb1cb1565ce"></a>
## PageParams«AppDeliverChainConfirmLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDeliverChainConfirmLog","$ref":"#/definitions/AppDeliverChainConfirmLog"}`<br>模型：[AppDeliverChainConfirmLog](../models/A.md#schema-1f1207074eea) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDeliverChainConfirmLog",
      "$ref": "#/definitions/AppDeliverChainConfirmLog"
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
  "title": "PageParams«AppDeliverChainConfirmLog»",
  "description": "分页参数"
}
```

<a id="schema-f79e6119c714"></a>
## PageParams«AppDeliverFlowProcessDetailLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDeliverFlowProcessDetailLog","$ref":"#/definitions/AppDeliverFlowProcessDetailLog"}`<br>模型：[AppDeliverFlowProcessDetailLog](../models/A.md#schema-95fb41250264) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDeliverFlowProcessDetailLog",
      "$ref": "#/definitions/AppDeliverFlowProcessDetailLog"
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
  "title": "PageParams«AppDeliverFlowProcessDetailLog»",
  "description": "分页参数"
}
```

<a id="schema-c6110ee1a043"></a>
## PageParams«AppDeliverFlowProcessLog»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDeliverFlowProcessLog","$ref":"#/definitions/AppDeliverFlowProcessLog"}`<br>模型：[AppDeliverFlowProcessLog](../models/A.md#schema-af9dc0056f77) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDeliverFlowProcessLog",
      "$ref": "#/definitions/AppDeliverFlowProcessLog"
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
  "title": "PageParams«AppDeliverFlowProcessLog»",
  "description": "分页参数"
}
```

<a id="schema-8b95fb7d15fc"></a>
## PageParams«AppDeliverMenuProgress»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDeliverMenuProgress","$ref":"#/definitions/AppDeliverMenuProgress"}`<br>模型：[AppDeliverMenuProgress](../models/A.md#schema-1a96682c6cdf) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDeliverMenuProgress",
      "$ref": "#/definitions/AppDeliverMenuProgress"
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
  "title": "PageParams«AppDeliverMenuProgress»",
  "description": "分页参数"
}
```

<a id="schema-72393a253969"></a>
## PageParams«AppDimMapping»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppDimMapping","$ref":"#/definitions/AppDimMapping"}`<br>模型：[AppDimMapping](../models/A.md#schema-3149261ea004) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppDimMapping",
      "$ref": "#/definitions/AppDimMapping"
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
  "title": "PageParams«AppDimMapping»",
  "description": "分页参数"
}
```

<a id="schema-1b6cfb02d7b7"></a>
## PageParams«AppIndicatorAdsRelation»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorAdsRelation","$ref":"#/definitions/AppIndicatorAdsRelation"}`<br>模型：[AppIndicatorAdsRelation](../models/A.md#schema-1f4795e54a65) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorAdsRelation",
      "$ref": "#/definitions/AppIndicatorAdsRelation"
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
  "title": "PageParams«AppIndicatorAdsRelation»",
  "description": "分页参数"
}
```

<a id="schema-fe9f30d2e747"></a>
## PageParams«AppIndicatorApplyInfo»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorApplyInfo","$ref":"#/definitions/AppIndicatorApplyInfo"}`<br>模型：[AppIndicatorApplyInfo](../models/A.md#schema-8ac177fbddb7) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorApplyInfo",
      "$ref": "#/definitions/AppIndicatorApplyInfo"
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
  "title": "PageParams«AppIndicatorApplyInfo»",
  "description": "分页参数"
}
```

<a id="schema-90fe045093aa"></a>
## PageParams«AppIndicatorCalculateMapping»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorCalculateMapping","$ref":"#/definitions/AppIndicatorCalculateMapping"}`<br>模型：[AppIndicatorCalculateMapping](../models/A.md#schema-38244f27a8f9) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorCalculateMapping",
      "$ref": "#/definitions/AppIndicatorCalculateMapping"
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
  "title": "PageParams«AppIndicatorCalculateMapping»",
  "description": "分页参数"
}
```

<a id="schema-6ea41e40185e"></a>
## PageParams«AppIndicatorCaliberChain»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorCaliberChain","$ref":"#/definitions/AppIndicatorCaliberChain"}`<br>模型：[AppIndicatorCaliberChain](../models/A.md#schema-752a834b25a3) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorCaliberChain",
      "$ref": "#/definitions/AppIndicatorCaliberChain"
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
  "title": "PageParams«AppIndicatorCaliberChain»",
  "description": "分页参数"
}
```

<a id="schema-1ba73be8724a"></a>
## PageParams«AppIndicatorCaliberDefine»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorCaliberDefine","$ref":"#/definitions/AppIndicatorCaliberDefine"}`<br>模型：[AppIndicatorCaliberDefine](../models/A.md#schema-45a9dc418465) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorCaliberDefine",
      "$ref": "#/definitions/AppIndicatorCaliberDefine"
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
  "title": "PageParams«AppIndicatorCaliberDefine»",
  "description": "分页参数"
}
```

<a id="schema-f69710e46c90"></a>
## PageParams«AppIndicatorDrillDownConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorDrillDownConfig","$ref":"#/definitions/AppIndicatorDrillDownConfig"}`<br>模型：[AppIndicatorDrillDownConfig](../models/A.md#schema-9912e2c3158b) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorDrillDownConfig",
      "$ref": "#/definitions/AppIndicatorDrillDownConfig"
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
  "title": "PageParams«AppIndicatorDrillDownConfig»",
  "description": "分页参数"
}
```

<a id="schema-22ca9c20277e"></a>
## PageParams«AppIndicatorException»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorException","$ref":"#/definitions/AppIndicatorException"}`<br>模型：[AppIndicatorException](../models/A.md#schema-73a64fb63588) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorException",
      "$ref": "#/definitions/AppIndicatorException"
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
  "title": "PageParams«AppIndicatorException»",
  "description": "分页参数"
}
```

<a id="schema-28ff774163ff"></a>
## PageParams«AppIndicatorReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorReq","$ref":"#/definitions/AppIndicatorReq"}`<br>模型：[AppIndicatorReq](../models/A.md#schema-58eca9098476) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorReq",
      "$ref": "#/definitions/AppIndicatorReq"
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
  "title": "PageParams«AppIndicatorReq»",
  "description": "分页参数"
}
```

<a id="schema-3c39109533c7"></a>
## PageParams«AppIndicatorServerLogReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorServerLogReq","$ref":"#/definitions/AppIndicatorServerLogReq"}`<br>模型：[AppIndicatorServerLogReq](../models/A.md#schema-5c2cd7fe470d) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorServerLogReq",
      "$ref": "#/definitions/AppIndicatorServerLogReq"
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
  "title": "PageParams«AppIndicatorServerLogReq»",
  "description": "分页参数"
}
```

<a id="schema-aafe4ea2a502"></a>
## PageParams«AppIndicatorSumWayMapping»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorSumWayMapping","$ref":"#/definitions/AppIndicatorSumWayMapping"}`<br>模型：[AppIndicatorSumWayMapping](../models/A.md#schema-affe2012fcaf) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorSumWayMapping",
      "$ref": "#/definitions/AppIndicatorSumWayMapping"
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
  "title": "PageParams«AppIndicatorSumWayMapping»",
  "description": "分页参数"
}
```

<a id="schema-4d33e263f6bb"></a>
## PageParams«AppIndicatorTheme»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppIndicatorTheme","$ref":"#/definitions/AppIndicatorTheme"}`<br>模型：[AppIndicatorTheme](../models/A.md#schema-7473e6192880) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppIndicatorTheme",
      "$ref": "#/definitions/AppIndicatorTheme"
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
  "title": "PageParams«AppIndicatorTheme»",
  "description": "分页参数"
}
```

<a id="schema-633711072f50"></a>
## PageParams«AppReleaseUpgradeArchive»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppReleaseUpgradeArchive","$ref":"#/definitions/AppReleaseUpgradeArchive"}`<br>模型：[AppReleaseUpgradeArchive](../models/A.md#schema-8b6daff208a3) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppReleaseUpgradeArchive",
      "$ref": "#/definitions/AppReleaseUpgradeArchive"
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
  "title": "PageParams«AppReleaseUpgradeArchive»",
  "description": "分页参数"
}
```

<a id="schema-d7ba6492ab9d"></a>
## PageParams«AppSupplementDimConfig»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppSupplementDimConfig","$ref":"#/definitions/AppSupplementDimConfig"}`<br>模型：[AppSupplementDimConfig](../models/A.md#schema-00823ffdfb37) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppSupplementDimConfig",
      "$ref": "#/definitions/AppSupplementDimConfig"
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
  "title": "PageParams«AppSupplementDimConfig»",
  "description": "分页参数"
}
```

<a id="schema-7bcfd8d400ba"></a>
## PageParams«AppSupplementDimIndicator»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppSupplementDimIndicator","$ref":"#/definitions/AppSupplementDimIndicator"}`<br>模型：[AppSupplementDimIndicator](../models/A.md#schema-78d7d1f993b2) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppSupplementDimIndicator",
      "$ref": "#/definitions/AppSupplementDimIndicator"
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
  "title": "PageParams«AppSupplementDimIndicator»",
  "description": "分页参数"
}
```

<a id="schema-b21a6ea3a5ea"></a>
## PageParams«AppSupplementDimRelation»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppSupplementDimRelation","$ref":"#/definitions/AppSupplementDimRelation"}`<br>模型：[AppSupplementDimRelation](../models/A.md#schema-7aec572dd65f) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppSupplementDimRelation",
      "$ref": "#/definitions/AppSupplementDimRelation"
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
  "title": "PageParams«AppSupplementDimRelation»",
  "description": "分页参数"
}
```

<a id="schema-a1ad1f2d6808"></a>
## PageParams«AppSupplementDimValueQAttach»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppSupplementDimValueQAttach","$ref":"#/definitions/AppSupplementDimValueQAttach"}`<br>模型：[AppSupplementDimValueQAttach](../models/A.md#schema-d5c979cdb832) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppSupplementDimValueQAttach",
      "$ref": "#/definitions/AppSupplementDimValueQAttach"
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
  "title": "PageParams«AppSupplementDimValueQAttach»",
  "description": "分页参数"
}
```

<a id="schema-e88e5e86ec10"></a>
## PageParams«AppSupplementDimValueYAttach»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"AppSupplementDimValueYAttach","$ref":"#/definitions/AppSupplementDimValueYAttach"}`<br>模型：[AppSupplementDimValueYAttach](../models/A.md#schema-b8a4c5e72487) | 未列为必填 | 查询参数 |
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
      "originalRef": "AppSupplementDimValueYAttach",
      "$ref": "#/definitions/AppSupplementDimValueYAttach"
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
  "title": "PageParams«AppSupplementDimValueYAttach»",
  "description": "分页参数"
}
```

<a id="schema-2398deae704e"></a>
## PageParams«ApplicationThemeIndicatorListReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"ApplicationThemeIndicatorListReq","$ref":"#/definitions/ApplicationThemeIndicatorListReq"}`<br>模型：[ApplicationThemeIndicatorListReq](../models/A.md#schema-7ec00a48b855) | 未列为必填 | 查询参数 |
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
      "originalRef": "ApplicationThemeIndicatorListReq",
      "$ref": "#/definitions/ApplicationThemeIndicatorListReq"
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
  "title": "PageParams«ApplicationThemeIndicatorListReq»",
  "description": "分页参数"
}
```

<a id="schema-03a7a3c67c3b"></a>
## PageParams«DataBoardQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DataBoardQueryReq","$ref":"#/definitions/DataBoardQueryReq"}`<br>模型：[DataBoardQueryReq](../models/D.md#schema-b4f4a82f9472) | 未列为必填 | 查询参数 |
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
      "originalRef": "DataBoardQueryReq",
      "$ref": "#/definitions/DataBoardQueryReq"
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
  "title": "PageParams«DataBoardQueryReq»",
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

<a id="schema-37988696d6de"></a>
## PageParams«DimSupplementAlterRulePageSearchReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DimSupplementAlterRulePageSearchReq","$ref":"#/definitions/DimSupplementAlterRulePageSearchReq"}`<br>模型：[DimSupplementAlterRulePageSearchReq](../models/D.md#schema-bc27f2ee9ec9) | 未列为必填 | 查询参数 |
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
      "originalRef": "DimSupplementAlterRulePageSearchReq",
      "$ref": "#/definitions/DimSupplementAlterRulePageSearchReq"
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
  "title": "PageParams«DimSupplementAlterRulePageSearchReq»",
  "description": "分页参数"
}
```

<a id="schema-5f046885bf3a"></a>
## PageParams«DimSupplementQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DimSupplementQueryReq","$ref":"#/definitions/DimSupplementQueryReq"}`<br>模型：[DimSupplementQueryReq](../models/D.md#schema-73bcbe6c09cb) | 未列为必填 | 查询参数 |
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
      "originalRef": "DimSupplementQueryReq",
      "$ref": "#/definitions/DimSupplementQueryReq"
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
  "title": "PageParams«DimSupplementQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-361b825449c2"></a>
## PageParams«DomainIndicatorListReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DomainIndicatorListReq","$ref":"#/definitions/DomainIndicatorListReq"}`<br>模型：[DomainIndicatorListReq](../models/D.md#schema-97dab7e1ec00) | 未列为必填 | 查询参数 |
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
      "originalRef": "DomainIndicatorListReq",
      "$ref": "#/definitions/DomainIndicatorListReq"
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
  "title": "PageParams«DomainIndicatorListReq»",
  "description": "分页参数"
}
```

<a id="schema-346e61c0d6d2"></a>
## PageParams«GkDataBoardQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"GkDataBoardQueryReq","$ref":"#/definitions/GkDataBoardQueryReq"}`<br>模型：[GkDataBoardQueryReq](../models/G.md#schema-90e147dd15c4) | 未列为必填 | 查询参数 |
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
      "originalRef": "GkDataBoardQueryReq",
      "$ref": "#/definitions/GkDataBoardQueryReq"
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
  "title": "PageParams«GkDataBoardQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-b9554e1be146"></a>
## PageParams«GkSupplementVerifyQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"GkSupplementVerifyQueryReq","$ref":"#/definitions/GkSupplementVerifyQueryReq"}`<br>模型：[GkSupplementVerifyQueryReq](../models/G.md#schema-2824e63fa373) | 未列为必填 | 查询参数 |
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
      "originalRef": "GkSupplementVerifyQueryReq",
      "$ref": "#/definitions/GkSupplementVerifyQueryReq"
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
  "title": "PageParams«GkSupplementVerifyQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-d5b6163816ba"></a>
## PageParams«HDW主题分类和表数据»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"HDW主题分类和表数据","$ref":"#/definitions/HDW主题分类和表数据"}`<br>模型：[HDW主题分类和表数据](../models/H.md#schema-49b22e769473) | 未列为必填 | 查询参数 |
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
      "originalRef": "HDW主题分类和表数据",
      "$ref": "#/definitions/HDW主题分类和表数据"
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
  "title": "PageParams«HDW主题分类和表数据»",
  "description": "分页参数"
}
```

<a id="schema-60219deaa4a6"></a>
## PageParams«IndicatorConfirmReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"IndicatorConfirmReq","$ref":"#/definitions/IndicatorConfirmReq"}`<br>模型：[IndicatorConfirmReq](../models/I.md#schema-f2e855be921b) | 未列为必填 | 查询参数 |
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
      "originalRef": "IndicatorConfirmReq",
      "$ref": "#/definitions/IndicatorConfirmReq"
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
  "title": "PageParams«IndicatorConfirmReq»",
  "description": "分页参数"
}
```

<a id="schema-369361bd77ab"></a>
## PageParams«IndicatorLogQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"IndicatorLogQueryReq","$ref":"#/definitions/IndicatorLogQueryReq"}`<br>模型：[IndicatorLogQueryReq](../models/I.md#schema-fb46ceb9eb9f) | 未列为必填 | 查询参数 |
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
      "originalRef": "IndicatorLogQueryReq",
      "$ref": "#/definitions/IndicatorLogQueryReq"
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
  "title": "PageParams«IndicatorLogQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-6b9ad4292ae0"></a>
## PageParams«IndicatorReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"IndicatorReq","$ref":"#/definitions/IndicatorReq"}`<br>模型：[IndicatorReq](../models/I.md#schema-ba2345692007) | 未列为必填 | 查询参数 |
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
      "originalRef": "IndicatorReq",
      "$ref": "#/definitions/IndicatorReq"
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
  "title": "PageParams«IndicatorReq»",
  "description": "分页参数"
}
```

<a id="schema-b1c1325ef2b8"></a>
## PageParams«PublicViewReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"PublicViewReq","$ref":"#/definitions/PublicViewReq"}`<br>模型：[PublicViewReq](../models/P.md#schema-ec1967b8a038) | 未列为必填 | 查询参数 |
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
      "originalRef": "PublicViewReq",
      "$ref": "#/definitions/PublicViewReq"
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
  "title": "PageParams«PublicViewReq»",
  "description": "分页参数"
}
```

<a id="schema-2047979393c4"></a>
## PageParams«RoleIndicatorQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"RoleIndicatorQueryReq","$ref":"#/definitions/RoleIndicatorQueryReq"}`<br>模型：[RoleIndicatorQueryReq](../models/R.md#schema-8889d1ce8332) | 未列为必填 | 查询参数 |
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
      "originalRef": "RoleIndicatorQueryReq",
      "$ref": "#/definitions/RoleIndicatorQueryReq"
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
  "title": "PageParams«RoleIndicatorQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-8eff13ba0bd4"></a>
## PageParams«SupplementQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SupplementQueryReq","$ref":"#/definitions/SupplementQueryReq"}`<br>模型：[SupplementQueryReq](../models/S.md#schema-2fddb3559224) | 未列为必填 | 查询参数 |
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
      "originalRef": "SupplementQueryReq",
      "$ref": "#/definitions/SupplementQueryReq"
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
  "title": "PageParams«SupplementQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-40c2e15eebed"></a>
## PageParams«TableRelationQueryReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"TableRelationQueryReq","$ref":"#/definitions/TableRelationQueryReq"}`<br>模型：[TableRelationQueryReq](../models/T.md#schema-5240f67eab9d) | 未列为必填 | 查询参数 |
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
      "originalRef": "TableRelationQueryReq",
      "$ref": "#/definitions/TableRelationQueryReq"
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
  "title": "PageParams«TableRelationQueryReq»",
  "description": "分页参数"
}
```

<a id="schema-8e1afe5ba617"></a>
## PageParams«ThemeInIndicatorListReq»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"ThemeInIndicatorListReq","$ref":"#/definitions/ThemeInIndicatorListReq"}`<br>模型：[ThemeInIndicatorListReq](../models/T.md#schema-96c3c59b69e7) | 未列为必填 | 查询参数 |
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
      "originalRef": "ThemeInIndicatorListReq",
      "$ref": "#/definitions/ThemeInIndicatorListReq"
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
  "title": "PageParams«ThemeInIndicatorListReq»",
  "description": "分页参数"
}
```

<a id="schema-151eff1d0a78"></a>
## PageParams«where条件配置信息»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"where条件配置信息","$ref":"#/definitions/where条件配置信息"}`<br>模型：[where条件配置信息](../models/W.md#schema-70ed9416421e) | 未列为必填 | 查询参数 |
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
      "originalRef": "where条件配置信息",
      "$ref": "#/definitions/where条件配置信息"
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
  "title": "PageParams«where条件配置信息»",
  "description": "分页参数"
}
```

<a id="schema-9239d99f85b9"></a>
## PageParams«全院目标值»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"全院目标值","$ref":"#/definitions/全院目标值"}`<br>模型：[全院目标值](../models/other.md#schema-f6a960d31536) | 未列为必填 | 查询参数 |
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
      "originalRef": "全院目标值",
      "$ref": "#/definitions/全院目标值"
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
  "title": "PageParams«全院目标值»",
  "description": "分页参数"
}
```

<a id="schema-b3fb628eb411"></a>
## PageParams«全院目标值»_1

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"全院目标值_1","$ref":"#/definitions/全院目标值_1"}`<br>模型：[全院目标值_1](../models/other.md#schema-d900967f9a50) | 未列为必填 | 查询参数 |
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
      "originalRef": "全院目标值_1",
      "$ref": "#/definitions/全院目标值_1"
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
  "title": "PageParams«全院目标值»_1",
  "description": "分页参数"
}
```

<a id="schema-84ba68973786"></a>
## PageParams«全院目标值»_2

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"全院目标值_2","$ref":"#/definitions/全院目标值_2"}`<br>模型：[全院目标值_2](../models/other.md#schema-515cdbaa93a3) | 未列为必填 | 查询参数 |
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
      "originalRef": "全院目标值_2",
      "$ref": "#/definitions/全院目标值_2"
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
  "title": "PageParams«全院目标值»_2",
  "description": "分页参数"
}
```

<a id="schema-5a4828a385a7"></a>
## PageParams«公共口径主表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径主表","$ref":"#/definitions/公共口径主表"}`<br>模型：[公共口径主表](../models/other.md#schema-eb993c50b536) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径主表",
      "$ref": "#/definitions/公共口径主表"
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
  "title": "PageParams«公共口径主表»",
  "description": "分页参数"
}
```

<a id="schema-ba4cbf8f7660"></a>
## PageParams«公共口径手动引用表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径手动引用表","$ref":"#/definitions/公共口径手动引用表"}`<br>模型：[公共口径手动引用表](../models/other.md#schema-399bc2b30694) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径手动引用表",
      "$ref": "#/definitions/公共口径手动引用表"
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
  "title": "PageParams«公共口径手动引用表»",
  "description": "分页参数"
}
```

<a id="schema-c07f748fb23e"></a>
## PageParams«公共口径条件»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径条件","$ref":"#/definitions/公共口径条件"}`<br>模型：[公共口径条件](../models/other.md#schema-d12f56d04c62) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径条件",
      "$ref": "#/definitions/公共口径条件"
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
  "title": "PageParams«公共口径条件»",
  "description": "分页参数"
}
```

<a id="schema-129651a8a782"></a>
## PageParams«公共口径条件»_1

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径条件_1","$ref":"#/definitions/公共口径条件_1"}`<br>模型：[公共口径条件_1](../models/other.md#schema-fb4c9ab55db1) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径条件_1",
      "$ref": "#/definitions/公共口径条件_1"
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
  "title": "PageParams«公共口径条件»_1",
  "description": "分页参数"
}
```

<a id="schema-ce3189b5d519"></a>
## PageParams«公共口径确认日志表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径确认日志表","$ref":"#/definitions/公共口径确认日志表"}`<br>模型：[公共口径确认日志表](../models/other.md#schema-e4746dd6db6a) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径确认日志表",
      "$ref": "#/definitions/公共口径确认日志表"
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
  "title": "PageParams«公共口径确认日志表»",
  "description": "分页参数"
}
```

<a id="schema-24555dd5fb40"></a>
## PageParams«公共口径确认表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径确认表","$ref":"#/definitions/公共口径确认表"}`<br>模型：[公共口径确认表](../models/other.md#schema-56e1cc8df0be) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径确认表",
      "$ref": "#/definitions/公共口径确认表"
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
  "title": "PageParams«公共口径确认表»",
  "description": "分页参数"
}
```

<a id="schema-dccef46fdafc"></a>
## PageParams«公共口径确认表»_1

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径确认表_1","$ref":"#/definitions/公共口径确认表_1"}`<br>模型：[公共口径确认表_1](../models/other.md#schema-76131915a270) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径确认表_1",
      "$ref": "#/definitions/公共口径确认表_1"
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
  "title": "PageParams«公共口径确认表»_1",
  "description": "分页参数"
}
```

<a id="schema-d28fedc3d7e4"></a>
## PageParams«公共口径表映射关系»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"公共口径表映射关系","$ref":"#/definitions/公共口径表映射关系"}`<br>模型：[公共口径表映射关系](../models/other.md#schema-d93efe919ec6) | 未列为必填 | 查询参数 |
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
      "originalRef": "公共口径表映射关系",
      "$ref": "#/definitions/公共口径表映射关系"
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
  "title": "PageParams«公共口径表映射关系»",
  "description": "分页参数"
}
```

<a id="schema-e1faea369ba0"></a>
## PageParams«口径配置主表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"口径配置主表","$ref":"#/definitions/口径配置主表"}`<br>模型：[口径配置主表](../models/other.md#schema-4d5b8d82fc05) | 未列为必填 | 查询参数 |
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
      "originalRef": "口径配置主表",
      "$ref": "#/definitions/口径配置主表"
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
  "title": "PageParams«口径配置主表»",
  "description": "分页参数"
}
```

<a id="schema-87f349c60804"></a>
## PageParams«口径配置主表»_1

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"口径配置主表_1","$ref":"#/definitions/口径配置主表_1"}`<br>模型：[口径配置主表_1](../models/other.md#schema-adbdb1cb3213) | 未列为必填 | 查询参数 |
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
      "originalRef": "口径配置主表_1",
      "$ref": "#/definitions/口径配置主表_1"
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
  "title": "PageParams«口径配置主表»_1",
  "description": "分页参数"
}
```

<a id="schema-51c494c733cd"></a>
## PageParams«口径配置列»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"口径配置列","$ref":"#/definitions/口径配置列"}`<br>模型：[口径配置列](../models/other.md#schema-5c5061ddfbcd) | 未列为必填 | 查询参数 |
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
      "originalRef": "口径配置列",
      "$ref": "#/definitions/口径配置列"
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
  "title": "PageParams«口径配置列»",
  "description": "分页参数"
}
```

<a id="schema-9d13b0e05245"></a>
## PageParams«指标-公共口径关联关系表(字段级)»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"指标-公共口径关联关系表(字段级)","$ref":"#/definitions/指标-公共口径关联关系表(字段级)"}`<br>模型：[指标-公共口径关联关系表(字段级)](../models/other.md#schema-94922cf4ee7d) | 未列为必填 | 查询参数 |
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
      "originalRef": "指标-公共口径关联关系表(字段级)",
      "$ref": "#/definitions/指标-公共口径关联关系表(字段级)"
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
  "title": "PageParams«指标-公共口径关联关系表(字段级)»",
  "description": "分页参数"
}
```

<a id="schema-1abd91a0ead4"></a>
## PageParams«指标下钻结果表(带维度)»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"指标下钻结果表(带维度)","$ref":"#/definitions/指标下钻结果表(带维度)"}`<br>模型：[指标下钻结果表(带维度)](../models/other.md#schema-5920a1d0d40c) | 未列为必填 | 查询参数 |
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
      "originalRef": "指标下钻结果表(带维度)",
      "$ref": "#/definitions/指标下钻结果表(带维度)"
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
  "title": "PageParams«指标下钻结果表(带维度)»",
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

<a id="schema-96a93dff01c4"></a>
## PageParams«指标口径确认表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"指标口径确认表","$ref":"#/definitions/指标口径确认表"}`<br>模型：[指标口径确认表](../models/other.md#schema-c241c31325b7) | 未列为必填 | 查询参数 |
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
      "originalRef": "指标口径确认表",
      "$ref": "#/definitions/指标口径确认表"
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
  "title": "PageParams«指标口径确认表»",
  "description": "分页参数"
}
```

<a id="schema-7a9eacaece1e"></a>
## PageParams«指标模型关联关系表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"指标模型关联关系表","$ref":"#/definitions/指标模型关联关系表"}`<br>模型：[指标模型关联关系表](../models/other.md#schema-3b617823ecbf) | 未列为必填 | 查询参数 |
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
      "originalRef": "指标模型关联关系表",
      "$ref": "#/definitions/指标模型关联关系表"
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
  "title": "PageParams«指标模型关联关系表»",
  "description": "分页参数"
}
```

<a id="schema-b494fc782bff"></a>
## PageParams«数据核对确认日志表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"数据核对确认日志表","$ref":"#/definitions/数据核对确认日志表"}`<br>模型：[数据核对确认日志表](../models/other.md#schema-d6bc6ec41fe2) | 未列为必填 | 查询参数 |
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
      "originalRef": "数据核对确认日志表",
      "$ref": "#/definitions/数据核对确认日志表"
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
  "title": "PageParams«数据核对确认日志表»",
  "description": "分页参数"
}
```

<a id="schema-7ce381ec0616"></a>
## PageParams«数据核对确认表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"数据核对确认表","$ref":"#/definitions/数据核对确认表"}`<br>模型：[数据核对确认表](../models/other.md#schema-bc5379ca0cdd) | 未列为必填 | 查询参数 |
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
      "originalRef": "数据核对确认表",
      "$ref": "#/definitions/数据核对确认表"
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
  "title": "PageParams«数据核对确认表»",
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

<a id="schema-bf351e7ed80b"></a>
## PageParams«模型-公共口径关联关系表(表级)»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"模型-公共口径关联关系表(表级)","$ref":"#/definitions/模型-公共口径关联关系表(表级)"}`<br>模型：[模型-公共口径关联关系表(表级)](../models/other.md#schema-3ae09d672c4d) | 未列为必填 | 查询参数 |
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
      "originalRef": "模型-公共口径关联关系表(表级)",
      "$ref": "#/definitions/模型-公共口径关联关系表(表级)"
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
  "title": "PageParams«模型-公共口径关联关系表(表级)»",
  "description": "分页参数"
}
```

<a id="schema-359a1f1547c1"></a>
## PageParams«模型所使用的源表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"模型所使用的源表","$ref":"#/definitions/模型所使用的源表"}`<br>模型：[模型所使用的源表](../models/other.md#schema-e775ce4b76b0) | 未列为必填 | 查询参数 |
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
      "originalRef": "模型所使用的源表",
      "$ref": "#/definitions/模型所使用的源表"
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
  "title": "PageParams«模型所使用的源表»",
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

<a id="schema-93b29daea120"></a>
## PageParams«菜单-公共口径关联关系表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"菜单-公共口径关联关系表","$ref":"#/definitions/菜单-公共口径关联关系表"}`<br>模型：[菜单-公共口径关联关系表](../models/other.md#schema-2867390a18c6) | 未列为必填 | 查询参数 |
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
      "originalRef": "菜单-公共口径关联关系表",
      "$ref": "#/definitions/菜单-公共口径关联关系表"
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
  "title": "PageParams«菜单-公共口径关联关系表»",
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

<a id="schema-84dc7ae5b8e5"></a>
## PageParams«质量指标补录日志表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"质量指标补录日志表","$ref":"#/definitions/质量指标补录日志表"}`<br>模型：[质量指标补录日志表](../models/other.md#schema-b3bbcbece641) | 未列为必填 | 查询参数 |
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
      "originalRef": "质量指标补录日志表",
      "$ref": "#/definitions/质量指标补录日志表"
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
  "title": "PageParams«质量指标补录日志表»",
  "description": "分页参数"
}
```

<a id="schema-1eab89457f0a"></a>
## PageParams«质量指标补录结果表--分院分月»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"质量指标补录结果表--分院分月","$ref":"#/definitions/质量指标补录结果表--分院分月"}`<br>模型：[质量指标补录结果表--分院分月](../models/other.md#schema-4e1ca43e5781) | 未列为必填 | 查询参数 |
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
      "originalRef": "质量指标补录结果表--分院分月",
      "$ref": "#/definitions/质量指标补录结果表--分院分月"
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
  "title": "PageParams«质量指标补录结果表--分院分月»",
  "description": "分页参数"
}
```

<a id="schema-955e1c1621e6"></a>
## PageParams«质量指标补录结果表--分院分月»_1

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"质量指标补录结果表--分院分月_1","$ref":"#/definitions/质量指标补录结果表--分院分月_1"}`<br>模型：[质量指标补录结果表--分院分月_1](../models/other.md#schema-3330d2b34115) | 未列为必填 | 查询参数 |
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
      "originalRef": "质量指标补录结果表--分院分月_1",
      "$ref": "#/definitions/质量指标补录结果表--分院分月_1"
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
  "title": "PageParams«质量指标补录结果表--分院分月»_1",
  "description": "分页参数"
}
```

<a id="schema-e09c6c837576"></a>
## PageParams«质量指标补录结果表--分院分月»_2

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"质量指标补录结果表--分院分月_2","$ref":"#/definitions/质量指标补录结果表--分院分月_2"}`<br>模型：[质量指标补录结果表--分院分月_2](../models/other.md#schema-bc9a59b25f98) | 未列为必填 | 查询参数 |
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
      "originalRef": "质量指标补录结果表--分院分月_2",
      "$ref": "#/definitions/质量指标补录结果表--分院分月_2"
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
  "title": "PageParams«质量指标补录结果表--分院分月»_2",
  "description": "分页参数"
}
```

<a id="schema-1e29af077e99"></a>
## PageParams«质量指标补录结果表--科室按月补录»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"质量指标补录结果表--科室按月补录","$ref":"#/definitions/质量指标补录结果表--科室按月补录"}`<br>模型：[质量指标补录结果表--科室按月补录](../models/other.md#schema-d524e156cb92) | 未列为必填 | 查询参数 |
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
      "originalRef": "质量指标补录结果表--科室按月补录",
      "$ref": "#/definitions/质量指标补录结果表--科室按月补录"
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
  "title": "PageParams«质量指标补录结果表--科室按月补录»",
  "description": "分页参数"
}
```

<a id="schema-7bd9f44f36fc"></a>
## PageParams«链路确认表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"链路确认表","$ref":"#/definitions/链路确认表"}`<br>模型：[链路确认表](../models/other.md#schema-da96da254370) | 未列为必填 | 查询参数 |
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
      "originalRef": "链路确认表",
      "$ref": "#/definitions/链路确认表"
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
  "title": "PageParams«链路确认表»",
  "description": "分页参数"
}
```

<a id="schema-f9cd7271b373"></a>
## PublicCaliberConditionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `depends` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependsDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expressionField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expressionFieldDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetValueDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "dependsDesc": {
      "type": "string"
    },
    "expressionField": {
      "type": "string"
    },
    "expressionFieldDesc": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    },
    "targetValue": {
      "type": "string"
    },
    "targetValueDesc": {
      "type": "string"
    },
    "type": {
      "type": "string"
    }
  },
  "title": "PublicCaliberConditionReq"
}
```

<a id="schema-ef19e7b41485"></a>
## PublicCaliberExportReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `isAllExport` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pubCaliberCodes` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "isAllExport": {
      "type": "boolean"
    },
    "pubCaliberCodes": {
      "type": "string"
    }
  },
  "title": "PublicCaliberExportReq"
}
```

<a id="schema-eed79cd7bca6"></a>
## PublicCaliberExtendReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberPublicType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `conditionList` | `{"type":"array","items":{"originalRef":"PublicCaliberConditionReq","$ref":"#/definitions/PublicCaliberConditionReq"}}`<br>模型：[PublicCaliberConditionReq](../models/P.md#schema-f9cd7271b373) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dependTableList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `extendDimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendDimName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendDimTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendDimValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendList` | `{"type":"array","items":{"originalRef":"PublicCaliberExtendReq","$ref":"#/definitions/PublicCaliberExtendReq"}}`<br>模型：[PublicCaliberExtendReq](../models/P.md#schema-eed79cd7bca6) | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isConfirm` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `primaryFieldConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pubCaliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `pubCaliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `resultCol` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `resultColDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `timeField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `viewFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseTableName": {
      "type": "string"
    },
    "caliberDesc": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32"
    },
    "conditionList": {
      "type": "array",
      "items": {
        "originalRef": "PublicCaliberConditionReq",
        "$ref": "#/definitions/PublicCaliberConditionReq"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32"
    },
    "dependTableList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "extendDimKey": {
      "type": "string"
    },
    "extendDimName": {
      "type": "string"
    },
    "extendDimTable": {
      "type": "string"
    },
    "extendDimValue": {
      "type": "string"
    },
    "extendList": {
      "type": "array",
      "items": {
        "originalRef": "PublicCaliberExtendReq",
        "$ref": "#/definitions/PublicCaliberExtendReq"
      }
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isConfirm": {
      "type": "integer",
      "format": "int32"
    },
    "noteType": {
      "type": "integer",
      "format": "int32"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "primaryFieldConfig": {
      "type": "string"
    },
    "pubCaliberCode": {
      "type": "string"
    },
    "pubCaliberId": {
      "type": "integer",
      "format": "int64"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32"
    },
    "resultCol": {
      "type": "string"
    },
    "resultColDesc": {
      "type": "string"
    },
    "timeField": {
      "type": "string"
    },
    "viewFlag": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "PublicCaliberExtendReq"
}
```

<a id="schema-c4f53efbdb70"></a>
## PublicCaliberImportReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `catchDataId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `ids` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "catchDataId": {
      "type": "integer",
      "format": "int64"
    },
    "ids": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    }
  },
  "title": "PublicCaliberImportReq"
}
```

<a id="schema-73a0636aa3ce"></a>
## PublicCaliberReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberPublicType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `conditionList` | `{"type":"array","items":{"originalRef":"PublicCaliberConditionReq","$ref":"#/definitions/PublicCaliberConditionReq"}}`<br>模型：[PublicCaliberConditionReq](../models/P.md#schema-f9cd7271b373) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dependTableList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `extendList` | `{"type":"array","items":{"originalRef":"PublicCaliberExtendReq","$ref":"#/definitions/PublicCaliberExtendReq"}}`<br>模型：[PublicCaliberExtendReq](../models/P.md#schema-eed79cd7bca6) | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isConfirm` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `primaryFieldConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pubCaliberType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `resultCol` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `resultColDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `timeField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `viewFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseTableName": {
      "type": "string"
    },
    "caliberDesc": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32"
    },
    "conditionList": {
      "type": "array",
      "items": {
        "originalRef": "PublicCaliberConditionReq",
        "$ref": "#/definitions/PublicCaliberConditionReq"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32"
    },
    "dependTableList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "extendList": {
      "type": "array",
      "items": {
        "originalRef": "PublicCaliberExtendReq",
        "$ref": "#/definitions/PublicCaliberExtendReq"
      }
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isConfirm": {
      "type": "integer",
      "format": "int32"
    },
    "noteType": {
      "type": "integer",
      "format": "int32"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "primaryFieldConfig": {
      "type": "string"
    },
    "pubCaliberCode": {
      "type": "string"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32"
    },
    "resultCol": {
      "type": "string"
    },
    "resultColDesc": {
      "type": "string"
    },
    "timeField": {
      "type": "string"
    },
    "viewFlag": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "PublicCaliberReq"
}
```

<a id="schema-b0b750860323"></a>
## PublicExtendTableFromReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicExtendId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `fromConditionList` | `{"type":"array","items":{"originalRef":"PublicFromConditionReq","$ref":"#/definitions/PublicFromConditionReq"}}`<br>模型：[PublicFromConditionReq](../models/P.md#schema-3047bb18b565) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicExtendId": {
      "type": "integer",
      "format": "int64"
    },
    "fromConditionList": {
      "type": "array",
      "items": {
        "originalRef": "PublicFromConditionReq",
        "$ref": "#/definitions/PublicFromConditionReq"
      }
    }
  },
  "title": "PublicExtendTableFromReq"
}
```

<a id="schema-3047bb18b565"></a>
## PublicFromConditionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fromTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `joinType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `onContent` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    }
  },
  "title": "PublicFromConditionReq"
}
```

<a id="schema-c8dc935a26da"></a>
## PublicTableFromReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `fromConditionList` | `{"type":"array","items":{"originalRef":"PublicFromConditionReq","$ref":"#/definitions/PublicFromConditionReq"}}`<br>模型：[PublicFromConditionReq](../models/P.md#schema-3047bb18b565) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicId": {
      "type": "integer",
      "format": "int64"
    },
    "fromConditionList": {
      "type": "array",
      "items": {
        "originalRef": "PublicFromConditionReq",
        "$ref": "#/definitions/PublicFromConditionReq"
      }
    }
  },
  "title": "PublicTableFromReq"
}
```

<a id="schema-ec1967b8a038"></a>
## PublicViewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `hospScopeSoid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `noOrgView` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `viewName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `whereColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "hospScopeSoid": {
      "type": "string"
    },
    "noOrgView": {
      "type": "integer",
      "format": "int32"
    },
    "pubCaliberCode": {
      "type": "string"
    },
    "sourceNo": {
      "type": "string"
    },
    "sysCode": {
      "type": "string"
    },
    "viewName": {
      "type": "string"
    },
    "whereColumnName": {
      "type": "string"
    }
  },
  "title": "PublicViewReq"
}
```
