# Schema 模型：M

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-2e8e5032db1e"></a>
## Map«string,string»

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "title": "Map«string,string»",
  "additionalProperties": {
    "type": "string"
  }
}
```

<a id="schema-76858e0dad9a"></a>
## MergeIndicatorsDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicators` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `targetIndicator` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicators": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "targetIndicator": {
      "type": "string"
    }
  },
  "title": "MergeIndicatorsDto"
}
```

<a id="schema-5d942e83e6ff"></a>
## MobileDeptReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptLevel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deptNos` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailDeptKeys` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailDeptLevel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectDeptKeys` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectDeptLevel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deptLevel": {
      "type": "integer",
      "format": "int32"
    },
    "deptNos": {
      "type": "string"
    },
    "detailDeptKeys": {
      "type": "string"
    },
    "detailDeptLevel": {
      "type": "integer",
      "format": "int32"
    },
    "dimKey": {
      "type": "string"
    },
    "dimName": {
      "type": "string"
    },
    "selectDeptKeys": {
      "type": "string"
    },
    "selectDeptLevel": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "MobileDeptReq"
}
```

<a id="schema-d6cea7c26f10"></a>
## MultiNodeConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicConditions` | `{"type":"array","items":{"originalRef":"公共口径条件","$ref":"#/definitions/公共口径条件"}}`<br>模型：[公共口径条件](../models/other.md#schema-d12f56d04c62) | 未列为必填 | 未声明 |
| `caliberPublicFromConditions` | `{"type":"array","items":{"originalRef":"from配置信息表","$ref":"#/definitions/from配置信息表"}}`<br>模型：[from配置信息表](../models/F.md#schema-6923b8b2b90d) | 未列为必填 | 未声明 |
| `caliberPublicOtherDatas` | `{"type":"array","items":{"originalRef":"公共口径条件_1","$ref":"#/definitions/公共口径条件_1"}}`<br>模型：[公共口径条件_1](../models/other.md#schema-fb4c9ab55db1) | 未列为必填 | 未声明 |
| `caliberPublicTableExtends` | `{"type":"array","items":{"originalRef":"公共口径扩展表_2","$ref":"#/definitions/公共口径扩展表_2"}}`<br>模型：[公共口径扩展表_2](../models/other.md#schema-e7a99a3729a6) | 未列为必填 | 未声明 |
| `caliberPublicTableMappings` | `{"type":"array","items":{"originalRef":"公共口径表映射关系","$ref":"#/definitions/公共口径表映射关系"}}`<br>模型：[公共口径表映射关系](../models/other.md#schema-d93efe919ec6) | 未列为必填 | 未声明 |
| `caliberPublics` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `childItem` | `{"originalRef":"AppCaliberTableChildItem_1","$ref":"#/definitions/AppCaliberTableChildItem_1"}`<br>模型：[AppCaliberTableChildItem_1](../models/A.md#schema-d71cc713ed69) | 未列为必填 | 未声明 |
| `tableColumnConditions` | `{"type":"array","items":{"originalRef":"AppCaliberTableColumnCondition","$ref":"#/definitions/AppCaliberTableColumnCondition"}}`<br>模型：[AppCaliberTableColumnCondition](../models/A.md#schema-4ea4fdf1c74c) | 未列为必填 | 未声明 |
| `tableColumnLogs` | `{"type":"array","items":{"originalRef":"AppCaliberTableColumnLog","$ref":"#/definitions/AppCaliberTableColumnLog"}}`<br>模型：[AppCaliberTableColumnLog](../models/A.md#schema-19e03309af42) | 未列为必填 | 未声明 |
| `tableColumnMappings` | `{"type":"array","items":{"originalRef":"AppCaliberTableColumnMapping","$ref":"#/definitions/AppCaliberTableColumnMapping"}}`<br>模型：[AppCaliberTableColumnMapping](../models/A.md#schema-b6ee84b88fbb) | 未列为必填 | 未声明 |
| `tableColumns` | `{"type":"array","items":{"originalRef":"口径配置列","$ref":"#/definitions/口径配置列"}}`<br>模型：[口径配置列](../models/other.md#schema-5c5061ddfbcd) | 未列为必填 | 未声明 |
| `tableFromConditions` | `{"type":"array","items":{"originalRef":"from配置信息表_1","$ref":"#/definitions/from配置信息表_1"}}`<br>模型：[from配置信息表_1](../models/F.md#schema-4efe2885c1c8) | 未列为必填 | 未声明 |
| `tableInfo` | `{"originalRef":"口径配置主表","$ref":"#/definitions/口径配置主表"}`<br>模型：[口径配置主表](../models/other.md#schema-4d5b8d82fc05) | 未列为必填 | 未声明 |
| `tableInfoPlanSteps` | `{"type":"array","items":{"originalRef":"口径配置主表_1","$ref":"#/definitions/口径配置主表_1"}}`<br>模型：[口径配置主表_1](../models/other.md#schema-adbdb1cb3213) | 未列为必填 | 未声明 |
| `tableLogs` | `{"type":"array","items":{"originalRef":"AppCaliberTableLog","$ref":"#/definitions/AppCaliberTableLog"}}`<br>模型：[AppCaliberTableLog](../models/A.md#schema-e9e651868008) | 未列为必填 | 未声明 |
| `tableSourceMappings` | `{"type":"array","items":{"originalRef":"模型所使用的源表","$ref":"#/definitions/模型所使用的源表"}}`<br>模型：[模型所使用的源表](../models/other.md#schema-e775ce4b76b0) | 未列为必填 | 未声明 |
| `tableWhereConditions` | `{"type":"array","items":{"originalRef":"where条件配置信息","$ref":"#/definitions/where条件配置信息"}}`<br>模型：[where条件配置信息](../models/W.md#schema-70ed9416421e) | 未列为必填 | 未声明 |
| `tempTableInfos` | `{"type":"array","items":{"originalRef":"MultiNodeConfig_1","$ref":"#/definitions/MultiNodeConfig_1"}}`<br>模型：[MultiNodeConfig_1](../models/M.md#schema-d6c5d31a08f6) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicConditions": {
      "type": "array",
      "items": {
        "originalRef": "公共口径条件",
        "$ref": "#/definitions/公共口径条件"
      }
    },
    "caliberPublicFromConditions": {
      "type": "array",
      "items": {
        "originalRef": "from配置信息表",
        "$ref": "#/definitions/from配置信息表"
      }
    },
    "caliberPublicOtherDatas": {
      "type": "array",
      "items": {
        "originalRef": "公共口径条件_1",
        "$ref": "#/definitions/公共口径条件_1"
      }
    },
    "caliberPublicTableExtends": {
      "type": "array",
      "items": {
        "originalRef": "公共口径扩展表_2",
        "$ref": "#/definitions/公共口径扩展表_2"
      }
    },
    "caliberPublicTableMappings": {
      "type": "array",
      "items": {
        "originalRef": "公共口径表映射关系",
        "$ref": "#/definitions/公共口径表映射关系"
      }
    },
    "caliberPublics": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "childItem": {
      "originalRef": "AppCaliberTableChildItem_1",
      "$ref": "#/definitions/AppCaliberTableChildItem_1"
    },
    "tableColumnConditions": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableColumnCondition",
        "$ref": "#/definitions/AppCaliberTableColumnCondition"
      }
    },
    "tableColumnLogs": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableColumnLog",
        "$ref": "#/definitions/AppCaliberTableColumnLog"
      }
    },
    "tableColumnMappings": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableColumnMapping",
        "$ref": "#/definitions/AppCaliberTableColumnMapping"
      }
    },
    "tableColumns": {
      "type": "array",
      "items": {
        "originalRef": "口径配置列",
        "$ref": "#/definitions/口径配置列"
      }
    },
    "tableFromConditions": {
      "type": "array",
      "items": {
        "originalRef": "from配置信息表_1",
        "$ref": "#/definitions/from配置信息表_1"
      }
    },
    "tableInfo": {
      "originalRef": "口径配置主表",
      "$ref": "#/definitions/口径配置主表"
    },
    "tableInfoPlanSteps": {
      "type": "array",
      "items": {
        "originalRef": "口径配置主表_1",
        "$ref": "#/definitions/口径配置主表_1"
      }
    },
    "tableLogs": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableLog",
        "$ref": "#/definitions/AppCaliberTableLog"
      }
    },
    "tableSourceMappings": {
      "type": "array",
      "items": {
        "originalRef": "模型所使用的源表",
        "$ref": "#/definitions/模型所使用的源表"
      }
    },
    "tableWhereConditions": {
      "type": "array",
      "items": {
        "originalRef": "where条件配置信息",
        "$ref": "#/definitions/where条件配置信息"
      }
    },
    "tempTableInfos": {
      "type": "array",
      "items": {
        "originalRef": "MultiNodeConfig_1",
        "$ref": "#/definitions/MultiNodeConfig_1"
      }
    }
  },
  "title": "MultiNodeConfig"
}
```

<a id="schema-d6c5d31a08f6"></a>
## MultiNodeConfig_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicConditions` | `{"type":"array","items":{"originalRef":"公共口径条件","$ref":"#/definitions/公共口径条件"}}`<br>模型：[公共口径条件](../models/other.md#schema-d12f56d04c62) | 未列为必填 | 未声明 |
| `caliberPublicFromConditions` | `{"type":"array","items":{"originalRef":"from配置信息表","$ref":"#/definitions/from配置信息表"}}`<br>模型：[from配置信息表](../models/F.md#schema-6923b8b2b90d) | 未列为必填 | 未声明 |
| `caliberPublicOtherDatas` | `{"type":"array","items":{"originalRef":"公共口径条件_1","$ref":"#/definitions/公共口径条件_1"}}`<br>模型：[公共口径条件_1](../models/other.md#schema-fb4c9ab55db1) | 未列为必填 | 未声明 |
| `caliberPublicTableExtends` | `{"type":"array","items":{"originalRef":"公共口径扩展表_2","$ref":"#/definitions/公共口径扩展表_2"}}`<br>模型：[公共口径扩展表_2](../models/other.md#schema-e7a99a3729a6) | 未列为必填 | 未声明 |
| `caliberPublicTableMappings` | `{"type":"array","items":{"originalRef":"公共口径表映射关系","$ref":"#/definitions/公共口径表映射关系"}}`<br>模型：[公共口径表映射关系](../models/other.md#schema-d93efe919ec6) | 未列为必填 | 未声明 |
| `caliberPublics` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `childItem` | `{"originalRef":"AppCaliberTableChildItem_1","$ref":"#/definitions/AppCaliberTableChildItem_1"}`<br>模型：[AppCaliberTableChildItem_1](../models/A.md#schema-d71cc713ed69) | 未列为必填 | 未声明 |
| `tableColumnConditions` | `{"type":"array","items":{"originalRef":"AppCaliberTableColumnCondition","$ref":"#/definitions/AppCaliberTableColumnCondition"}}`<br>模型：[AppCaliberTableColumnCondition](../models/A.md#schema-4ea4fdf1c74c) | 未列为必填 | 未声明 |
| `tableColumnLogs` | `{"type":"array","items":{"originalRef":"AppCaliberTableColumnLog","$ref":"#/definitions/AppCaliberTableColumnLog"}}`<br>模型：[AppCaliberTableColumnLog](../models/A.md#schema-19e03309af42) | 未列为必填 | 未声明 |
| `tableColumnMappings` | `{"type":"array","items":{"originalRef":"AppCaliberTableColumnMapping","$ref":"#/definitions/AppCaliberTableColumnMapping"}}`<br>模型：[AppCaliberTableColumnMapping](../models/A.md#schema-b6ee84b88fbb) | 未列为必填 | 未声明 |
| `tableColumns` | `{"type":"array","items":{"originalRef":"口径配置列","$ref":"#/definitions/口径配置列"}}`<br>模型：[口径配置列](../models/other.md#schema-5c5061ddfbcd) | 未列为必填 | 未声明 |
| `tableFromConditions` | `{"type":"array","items":{"originalRef":"from配置信息表_1","$ref":"#/definitions/from配置信息表_1"}}`<br>模型：[from配置信息表_1](../models/F.md#schema-4efe2885c1c8) | 未列为必填 | 未声明 |
| `tableInfo` | `{"originalRef":"口径配置主表","$ref":"#/definitions/口径配置主表"}`<br>模型：[口径配置主表](../models/other.md#schema-4d5b8d82fc05) | 未列为必填 | 未声明 |
| `tableInfoPlanSteps` | `{"type":"array","items":{"originalRef":"口径配置主表_1","$ref":"#/definitions/口径配置主表_1"}}`<br>模型：[口径配置主表_1](../models/other.md#schema-adbdb1cb3213) | 未列为必填 | 未声明 |
| `tableLogs` | `{"type":"array","items":{"originalRef":"AppCaliberTableLog","$ref":"#/definitions/AppCaliberTableLog"}}`<br>模型：[AppCaliberTableLog](../models/A.md#schema-e9e651868008) | 未列为必填 | 未声明 |
| `tableSourceMappings` | `{"type":"array","items":{"originalRef":"模型所使用的源表","$ref":"#/definitions/模型所使用的源表"}}`<br>模型：[模型所使用的源表](../models/other.md#schema-e775ce4b76b0) | 未列为必填 | 未声明 |
| `tableWhereConditions` | `{"type":"array","items":{"originalRef":"where条件配置信息","$ref":"#/definitions/where条件配置信息"}}`<br>模型：[where条件配置信息](../models/W.md#schema-70ed9416421e) | 未列为必填 | 未声明 |
| `tempTableInfos` | `{"type":"array","items":{"originalRef":"MultiNodeConfig_1","$ref":"#/definitions/MultiNodeConfig_1"}}`<br>模型：[MultiNodeConfig_1](../models/M.md#schema-d6c5d31a08f6) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicConditions": {
      "type": "array",
      "items": {
        "originalRef": "公共口径条件",
        "$ref": "#/definitions/公共口径条件"
      }
    },
    "caliberPublicFromConditions": {
      "type": "array",
      "items": {
        "originalRef": "from配置信息表",
        "$ref": "#/definitions/from配置信息表"
      }
    },
    "caliberPublicOtherDatas": {
      "type": "array",
      "items": {
        "originalRef": "公共口径条件_1",
        "$ref": "#/definitions/公共口径条件_1"
      }
    },
    "caliberPublicTableExtends": {
      "type": "array",
      "items": {
        "originalRef": "公共口径扩展表_2",
        "$ref": "#/definitions/公共口径扩展表_2"
      }
    },
    "caliberPublicTableMappings": {
      "type": "array",
      "items": {
        "originalRef": "公共口径表映射关系",
        "$ref": "#/definitions/公共口径表映射关系"
      }
    },
    "caliberPublics": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "childItem": {
      "originalRef": "AppCaliberTableChildItem_1",
      "$ref": "#/definitions/AppCaliberTableChildItem_1"
    },
    "tableColumnConditions": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableColumnCondition",
        "$ref": "#/definitions/AppCaliberTableColumnCondition"
      }
    },
    "tableColumnLogs": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableColumnLog",
        "$ref": "#/definitions/AppCaliberTableColumnLog"
      }
    },
    "tableColumnMappings": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableColumnMapping",
        "$ref": "#/definitions/AppCaliberTableColumnMapping"
      }
    },
    "tableColumns": {
      "type": "array",
      "items": {
        "originalRef": "口径配置列",
        "$ref": "#/definitions/口径配置列"
      }
    },
    "tableFromConditions": {
      "type": "array",
      "items": {
        "originalRef": "from配置信息表_1",
        "$ref": "#/definitions/from配置信息表_1"
      }
    },
    "tableInfo": {
      "originalRef": "口径配置主表",
      "$ref": "#/definitions/口径配置主表"
    },
    "tableInfoPlanSteps": {
      "type": "array",
      "items": {
        "originalRef": "口径配置主表_1",
        "$ref": "#/definitions/口径配置主表_1"
      }
    },
    "tableLogs": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableLog",
        "$ref": "#/definitions/AppCaliberTableLog"
      }
    },
    "tableSourceMappings": {
      "type": "array",
      "items": {
        "originalRef": "模型所使用的源表",
        "$ref": "#/definitions/模型所使用的源表"
      }
    },
    "tableWhereConditions": {
      "type": "array",
      "items": {
        "originalRef": "where条件配置信息",
        "$ref": "#/definitions/where条件配置信息"
      }
    },
    "tempTableInfos": {
      "type": "array",
      "items": {
        "originalRef": "MultiNodeConfig_1",
        "$ref": "#/definitions/MultiNodeConfig_1"
      }
    }
  },
  "title": "MultiNodeConfig_1"
}
```
