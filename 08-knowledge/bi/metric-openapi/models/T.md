# Schema 模型：T

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-c5424160c44c"></a>
## TableChildItemPreview

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `sql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableChildItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "sql": {
      "type": "string"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "TableChildItemPreview"
}
```

<a id="schema-06bc16d2bb84"></a>
## TableChildItemReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberConfigType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalOrgs` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `itemName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `itemVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `lineFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberConfigType": {
      "type": "integer",
      "format": "int32"
    },
    "distinctFlag": {
      "type": "string"
    },
    "hospitalOrgs": {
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
    "itemName": {
      "type": "string"
    },
    "itemVersion": {
      "type": "string"
    },
    "lineFlag": {
      "type": "integer",
      "format": "int32"
    },
    "tableDesc": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "TableChildItemReq"
}
```

<a id="schema-3fc3776a4b58"></a>
## TableColumnConditionGroupReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnMappingList` | `{"type":"array","items":{"originalRef":"TableColumnMappingReq","$ref":"#/definitions/TableColumnMappingReq"}}`<br>模型：[TableColumnMappingReq](../models/T.md#schema-9ad4653f30c5) | 未列为必填 | 未声明 |
| `conditionList` | `{"type":"array","items":{"originalRef":"TableColumnConditionReq","$ref":"#/definitions/TableColumnConditionReq"}}`<br>模型：[TableColumnConditionReq](../models/T.md#schema-8365fa60fe82) | 未列为必填 | 未声明 |
| `customerSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `resultValue` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnMappingList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnMappingReq",
        "$ref": "#/definitions/TableColumnMappingReq"
      }
    },
    "conditionList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnConditionReq",
        "$ref": "#/definitions/TableColumnConditionReq"
      }
    },
    "customerSql": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "resultValue": {
      "type": "string"
    }
  },
  "title": "TableColumnConditionGroupReq"
}
```

<a id="schema-8365fa60fe82"></a>
## TableColumnConditionReq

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
  "title": "TableColumnConditionReq"
}
```

<a id="schema-9ad4653f30c5"></a>
## TableColumnMappingReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "TableColumnMappingReq"
}
```

<a id="schema-717e678d0943"></a>
## TableColumnRelationReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnOneName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnTwoName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnOneName": {
      "type": "string"
    },
    "columnTwoName": {
      "type": "string"
    },
    "operator": {
      "type": "string"
    }
  },
  "title": "TableColumnRelationReq"
}
```

<a id="schema-63bf5df54197"></a>
## TableColumnSortReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnId": {
      "type": "integer",
      "format": "int64"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "TableColumnSortReq"
}
```

<a id="schema-18a692a86c20"></a>
## TableColumnUsedReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isUsed` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnId": {
      "type": "integer",
      "format": "int64"
    },
    "isUsed": {
      "type": "integer",
      "format": "int32"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "TableColumnUsedReq"
}
```

<a id="schema-037067730feb"></a>
## TableFromAndWhereRefreshReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `tableAliasList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `tableAliasOriginalList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "tableAliasList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "tableAliasOriginalList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "TableFromAndWhereRefreshReq"
}
```

<a id="schema-7baea42f3514"></a>
## TableFromAndWhereReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fromConditionList` | `{"type":"array","items":{"originalRef":"TableFromConditionReq","$ref":"#/definitions/TableFromConditionReq"}}`<br>模型：[TableFromConditionReq](../models/T.md#schema-c448e96eaeaa) | 未列为必填 | 未声明 |
| `tableGroupByField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `whereConditionList` | `{"type":"array","items":{"originalRef":"TableWhereConditionReq","$ref":"#/definitions/TableWhereConditionReq"}}`<br>模型：[TableWhereConditionReq](../models/T.md#schema-aeb45cd7979b) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fromConditionList": {
      "type": "array",
      "items": {
        "originalRef": "TableFromConditionReq",
        "$ref": "#/definitions/TableFromConditionReq"
      }
    },
    "tableGroupByField": {
      "type": "string"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "whereConditionList": {
      "type": "array",
      "items": {
        "originalRef": "TableWhereConditionReq",
        "$ref": "#/definitions/TableWhereConditionReq"
      }
    }
  },
  "title": "TableFromAndWhereReq"
}
```

<a id="schema-c448e96eaeaa"></a>
## TableFromConditionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `builtTimeFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `fromTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isPublicCaliber` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `joinType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `onContent` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `publicCaliberId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "builtTimeFlag": {
      "type": "integer",
      "format": "int32"
    },
    "fromTableName": {
      "type": "string"
    },
    "isPublicCaliber": {
      "type": "integer",
      "format": "int32"
    },
    "joinType": {
      "type": "string"
    },
    "onContent": {
      "type": "string"
    },
    "publicCaliberId": {
      "type": "integer",
      "format": "int64"
    },
    "tableAlias": {
      "type": "string"
    }
  },
  "title": "TableFromConditionReq"
}
```

<a id="schema-e80ea56760a5"></a>
## TableGroupCodeReq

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
  "title": "TableGroupCodeReq"
}
```

<a id="schema-cec7b680e46e"></a>
## TableGroupReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columns` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `groupCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `level` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `masterTableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `masterTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columns": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "groupCode": {
      "type": "string"
    },
    "groupName": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "level": {
      "type": "integer",
      "format": "int32"
    },
    "masterTableInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "masterTableName": {
      "type": "string"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "TableGroupReq"
}
```

<a id="schema-17cdc9234351"></a>
## TableInfoEnableReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `status` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableInfoIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "status": {
      "type": "integer",
      "format": "int32"
    },
    "tableInfoIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    }
  },
  "title": "TableInfoEnableReq"
}
```

<a id="schema-e53eb3b5f6bf"></a>
## TableInitColumnReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dependTableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `lineFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dependTableDesc": {
      "type": "string"
    },
    "dependTableName": {
      "type": "string"
    },
    "lineFlag": {
      "type": "integer",
      "format": "int32"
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
    }
  },
  "title": "TableInitColumnReq"
}
```

<a id="schema-5240f67eab9d"></a>
## TableRelationQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `relationName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "relationName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "TableRelationQueryReq"
}
```

<a id="schema-4c5c4918fcaf"></a>
## TableRelationReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnRelationList` | `{"type":"array","items":{"originalRef":"TableColumnRelationReq","$ref":"#/definitions/TableColumnRelationReq"}}`<br>模型：[TableColumnRelationReq](../models/T.md#schema-717e678d0943) | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `joinType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `relationName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableOneDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableOneName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableTwoDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableTwoName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnRelationList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnRelationReq",
        "$ref": "#/definitions/TableColumnRelationReq"
      }
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "joinType": {
      "type": "string"
    },
    "relationName": {
      "type": "string"
    },
    "tableOneDesc": {
      "type": "string"
    },
    "tableOneName": {
      "type": "string"
    },
    "tableTwoDesc": {
      "type": "string"
    },
    "tableTwoName": {
      "type": "string"
    },
    "tableType": {
      "type": "string"
    }
  },
  "title": "TableRelationReq"
}
```

<a id="schema-9bcffee18a1d"></a>
## TableSqlStepReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `multiOrgFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `stepList` | `{"type":"array","items":{"originalRef":"TableStepResp","$ref":"#/definitions/TableStepResp"}}`<br>模型：[TableStepResp](../models/T.md#schema-60ee922e5b47) | 未列为必填 | 未声明 |
| `tableChildItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "multiOrgFlag": {
      "type": "integer",
      "format": "int32"
    },
    "stepList": {
      "type": "array",
      "items": {
        "originalRef": "TableStepResp",
        "$ref": "#/definitions/TableStepResp"
      }
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "TableSqlStepReq"
}
```

<a id="schema-60ee922e5b47"></a>
## TableStepResp

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dataSource` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dataSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executeParameter` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hasSync` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `masterTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `masterTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `masterTableType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sourceTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stepDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableChildItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dataSource": {
      "type": "integer",
      "format": "int32"
    },
    "dataSql": {
      "type": "string"
    },
    "executeParameter": {
      "type": "string"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "masterTableId": {
      "type": "integer",
      "format": "int64"
    },
    "masterTableName": {
      "type": "string"
    },
    "masterTableType": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "sourceTable": {
      "type": "string"
    },
    "stepDesc": {
      "type": "string"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "TableStepResp"
}
```

<a id="schema-aeb45cd7979b"></a>
## TableWhereConditionReq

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
  "title": "TableWhereConditionReq"
}
```

<a id="schema-565ee1f19838"></a>
## TargetCaliber

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorID` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "indicatorID": {
      "type": "string"
    }
  },
  "title": "TargetCaliber"
}
```

<a id="schema-481b9f5b0faf"></a>
## TargetValueImportReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ceilingValue` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `configId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimMappingId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimMonth` | `{"type":"string","format":"date"}` | 未列为必填 | 未声明 |
| `dimYear` | `{"type":"string","format":"date"}` | 未列为必填 | 未声明 |
| `floorValue` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `referValue` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `targetValue` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "ceilingValue": {
      "type": "number",
      "format": "double"
    },
    "configId": {
      "type": "integer",
      "format": "int64"
    },
    "dimKey": {
      "type": "integer",
      "format": "int64"
    },
    "dimMappingId": {
      "type": "integer",
      "format": "int64"
    },
    "dimMonth": {
      "type": "string",
      "format": "date"
    },
    "dimYear": {
      "type": "string",
      "format": "date"
    },
    "floorValue": {
      "type": "number",
      "format": "double"
    },
    "indicatorId": {
      "type": "string"
    },
    "referValue": {
      "type": "number",
      "format": "double"
    },
    "targetValue": {
      "type": "number",
      "format": "double"
    }
  },
  "title": "TargetValueImportReq"
}
```

<a id="schema-6e6c234bbf47"></a>
## TargetValueYSetReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptKey` | `{"type":"integer","format":"int64","description":"科室key"}` | 未列为必填 | 科室key |
| `dimYear` | `{"type":"string","format":"date"}` | 未列为必填 | 未声明 |
| `distributionType` | `{"type":"integer","format":"int32","description":"0不分配 1近几年比例分配 2近年同步分配  3今年目标比分配"}` | 未列为必填 | 0不分配 1近几年比例分配 2近年同步分配  3今年目标比分配 |
| `formulas` | `{"type":"array","description":"目标值分配公式","items":{"originalRef":"Formula","$ref":"#/definitions/Formula"}}`<br>模型：[Formula](../models/F.md#schema-720f58fb1f93) | 未列为必填 | 目标值分配公式 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"院区key"}` | 未列为必填 | 院区key |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deptKey": {
      "type": "integer",
      "format": "int64",
      "description": "科室key"
    },
    "dimYear": {
      "type": "string",
      "format": "date"
    },
    "distributionType": {
      "type": "integer",
      "format": "int32",
      "description": "0不分配 1近几年比例分配 2近年同步分配  3今年目标比分配"
    },
    "formulas": {
      "type": "array",
      "description": "目标值分配公式",
      "items": {
        "originalRef": "Formula",
        "$ref": "#/definitions/Formula"
      }
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "院区key"
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "TargetValueYSetReq"
}
```

<a id="schema-6aae4da9c88b"></a>
## TempTableIndexReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indexSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `masterTempIndexSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `otherTempIndexSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tempTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indexSql": {
      "type": "string"
    },
    "masterTempIndexSql": {
      "type": "string"
    },
    "otherTempIndexSql": {
      "type": "string"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "tempTableName": {
      "type": "string"
    }
  },
  "title": "TempTableIndexReq"
}
```

<a id="schema-96c3c59b69e7"></a>
## ThemeInIndicatorListReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `checkState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `domainType` | `{"type":"integer","format":"int32","description":"0业务域 1规范域 2管理域 3 指标分类"}` | 未列为必填 | 0业务域 1规范域 2管理域 3 指标分类 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `isSupplement` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string","description":" 指标代码/名称"}` | 未列为必填 |  指标代码/名称 |
| `themeCode` | `{"type":"string","description":"themeCode"}` | 未列为必填 | themeCode |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `zbRuleCode` | `{"type":"string","description":"域的znRuleCode"}` | 未列为必填 | 域的znRuleCode |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "checkState": {
      "type": "integer",
      "format": "int32"
    },
    "domainType": {
      "type": "integer",
      "format": "int32",
      "description": "0业务域 1规范域 2管理域 3 指标分类"
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "isSupplement": {
      "type": "integer",
      "format": "int32"
    },
    "searchKeyWord": {
      "type": "string",
      "description": " 指标代码/名称"
    },
    "themeCode": {
      "type": "string",
      "description": "themeCode"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "zbRuleCode": {
      "type": "string",
      "description": "域的znRuleCode"
    }
  },
  "title": "ThemeInIndicatorListReq"
}
```

<a id="schema-19eabc961735"></a>
## Timestamp

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `date` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hours` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `minutes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `month` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `nanos` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `seconds` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `time` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `year` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "date": {
      "type": "integer",
      "format": "int32"
    },
    "hours": {
      "type": "integer",
      "format": "int32"
    },
    "minutes": {
      "type": "integer",
      "format": "int32"
    },
    "month": {
      "type": "integer",
      "format": "int32"
    },
    "nanos": {
      "type": "integer",
      "format": "int32"
    },
    "seconds": {
      "type": "integer",
      "format": "int32"
    },
    "time": {
      "type": "integer",
      "format": "int64"
    },
    "year": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "Timestamp"
}
```

<a id="schema-61aa6c11ca76"></a>
## TransferFile

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dimensions` | `{"type":"array","items":{"originalRef":"DimensionConfig","$ref":"#/definitions/DimensionConfig"}}`<br>模型：[DimensionConfig](../models/D.md#schema-c594bb7870a8) | 未列为必填 | 未声明 |
| `extensionGroups` | `{"type":"array","items":{"originalRef":"DimensionConfig","$ref":"#/definitions/DimensionConfig"}}`<br>模型：[DimensionConfig](../models/D.md#schema-c594bb7870a8) | 未列为必填 | 未声明 |
| `parent` | `{"originalRef":"DimensionConfig","$ref":"#/definitions/DimensionConfig"}`<br>模型：[DimensionConfig](../models/D.md#schema-c594bb7870a8) | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `version` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dimensions": {
      "type": "array",
      "items": {
        "originalRef": "DimensionConfig",
        "$ref": "#/definitions/DimensionConfig"
      }
    },
    "extensionGroups": {
      "type": "array",
      "items": {
        "originalRef": "DimensionConfig",
        "$ref": "#/definitions/DimensionConfig"
      }
    },
    "parent": {
      "originalRef": "DimensionConfig",
      "$ref": "#/definitions/DimensionConfig"
    },
    "type": {
      "type": "string"
    },
    "version": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "TransferFile"
}
```

<a id="schema-4337e2951462"></a>
## TrialRunReq

说明：一键试算请求

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","description":"口径编码列表。空/不传=全部试算；单元素=单指标重算","items":{"type":"string"}}` | 未列为必填 | 口径编码列表。空/不传=全部试算；单元素=单指标重算 |
| `periodFrom` | `{"type":"string","description":"试算范围开始 yyyy-MM-dd（须<=periodTo；默认上月 1 日）"}` | 是 | 试算范围开始 yyyy-MM-dd（须<=periodTo；默认上月 1 日） |
| `periodTo` | `{"type":"string","description":"试算范围结束 yyyy-MM-dd（须>=periodFrom 且<=今天）"}` | 是 | 试算范围结束 yyyy-MM-dd（须>=periodFrom 且<=今天） |
| `reportId` | `{"type":"integer","format":"int64","description":"画布/专业ID（必填）。⭐ 必须与 sysCode 同时传——report_id 跨 3 系统共用，单传会串系统"}` | 是 | 画布/专业ID（必填）。⭐ 必须与 sysCode 同时传——report_id 跨 3 系统共用，单传会串系统 |
| `reportIds` | `{"type":"array","description":"产品级队列专跑的专业 report_id 集合；空=产品下全部可交付专业（仅 /trial-runs/queue 使用）","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 产品级队列专跑的专业 report_id 集合；空=产品下全部可交付专业（仅 /trial-runs/queue 使用） |
| `runJob` | `{"type":"boolean","description":"执行调度 runJob：true=重新抽取数据(runJob)再校验；false/不传=基于当前数据校验（默认 false）"}` | 未列为必填 | 执行调度 runJob：true=重新抽取数据(runJob)再校验；false/不传=基于当前数据校验（默认 false） |
| `specCalibers` | `{"type":"string","description":"队列内按专业限定口径：{\"reportId\":[\"caliberCode\"...]} 的 JSON 字符串；空=各专业跑全量（仅 /trial-runs/queue 使用）"}` | 未列为必填 | 队列内按专业限定口径：{"reportId":["caliberCode"...]} 的 JSON 字符串；空=各专业跑全量（仅 /trial-runs/queue 使用） |
| `sysCode` | `{"type":"string","description":"系统代码：yyjc / jxkh / zlzb（必填）"}` | 是 | 系统代码：yyjc / jxkh / zlzb（必填） |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "periodFrom",
    "periodTo",
    "reportId",
    "sysCode"
  ],
  "properties": {
    "caliberCodes": {
      "type": "array",
      "description": "口径编码列表。空/不传=全部试算；单元素=单指标重算",
      "items": {
        "type": "string"
      }
    },
    "periodFrom": {
      "type": "string",
      "description": "试算范围开始 yyyy-MM-dd（须<=periodTo；默认上月 1 日）"
    },
    "periodTo": {
      "type": "string",
      "description": "试算范围结束 yyyy-MM-dd（须>=periodFrom 且<=今天）"
    },
    "reportId": {
      "type": "integer",
      "format": "int64",
      "description": "画布/专业ID（必填）。⭐ 必须与 sysCode 同时传——report_id 跨 3 系统共用，单传会串系统"
    },
    "reportIds": {
      "type": "array",
      "description": "产品级队列专跑的专业 report_id 集合；空=产品下全部可交付专业（仅 /trial-runs/queue 使用）",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "runJob": {
      "type": "boolean",
      "description": "执行调度 runJob：true=重新抽取数据(runJob)再校验；false/不传=基于当前数据校验（默认 false）"
    },
    "specCalibers": {
      "type": "string",
      "description": "队列内按专业限定口径：{\"reportId\":[\"caliberCode\"...]} 的 JSON 字符串；空=各专业跑全量（仅 /trial-runs/queue 使用）"
    },
    "sysCode": {
      "type": "string",
      "description": "系统代码：yyjc / jxkh / zlzb（必填）"
    }
  },
  "title": "TrialRunReq",
  "description": "一键试算请求"
}
```
