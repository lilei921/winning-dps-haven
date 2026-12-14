# Schema 模型：A

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-e7cf14cc2022"></a>
## AdsReportJkDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `data` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `operateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `params` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "data": {
      "type": "string"
    },
    "operateType": {
      "type": "integer",
      "format": "int32"
    },
    "params": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "AdsReportJkDto"
}
```

<a id="schema-ca381752000c"></a>
## AdsTableColumnReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attributeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateFormula` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateFormulaName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `calculateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `colDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `colName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnGroupByField` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `columnLength` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `columnMappingList` | `{"type":"array","items":{"originalRef":"TableColumnMappingReq","$ref":"#/definitions/TableColumnMappingReq"}}`<br>模型：[TableColumnMappingReq](../models/T.md#schema-9ad4653f30c5) | 未列为必填 | 未声明 |
| `columnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `decimalDigits` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `defaultValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnLength` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableColumnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fromConditionList` | `{"type":"array","items":{"originalRef":"ColumnFromConditionReq","$ref":"#/definitions/ColumnFromConditionReq"}}`<br>模型：[ColumnFromConditionReq](../models/C.md#schema-8406e85657c7) | 未列为必填 | 未声明 |
| `groupList` | `{"type":"array","items":{"originalRef":"TableColumnConditionGroupReq","$ref":"#/definitions/TableColumnConditionGroupReq"}}`<br>模型：[TableColumnConditionGroupReq](../models/T.md#schema-3fc3776a4b58) | 未列为必填 | 未声明 |
| `isDynamic` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPrimary` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `lineFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `masterCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nullAble` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sameTempColumnIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `valueFormula` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `whereConditionList` | `{"type":"array","items":{"originalRef":"ColumnWhereConditionReq","$ref":"#/definitions/ColumnWhereConditionReq"}}`<br>模型：[ColumnWhereConditionReq](../models/C.md#schema-33aeb135c598) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attributeName": {
      "type": "string"
    },
    "calculateFormula": {
      "type": "string"
    },
    "calculateFormulaName": {
      "type": "string"
    },
    "calculateMethod": {
      "type": "string"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32"
    },
    "colDesc": {
      "type": "string"
    },
    "colName": {
      "type": "string"
    },
    "columnAlias": {
      "type": "string"
    },
    "columnGroupByField": {
      "type": "string"
    },
    "columnId": {
      "type": "integer",
      "format": "int64"
    },
    "columnLength": {
      "type": "string"
    },
    "columnMappingList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnMappingReq",
        "$ref": "#/definitions/TableColumnMappingReq"
      }
    },
    "columnType": {
      "type": "string"
    },
    "decimalDigits": {
      "type": "integer",
      "format": "int32"
    },
    "defaultValue": {
      "type": "string"
    },
    "dependTableColumnDesc": {
      "type": "string"
    },
    "dependTableColumnLength": {
      "type": "string"
    },
    "dependTableColumnName": {
      "type": "string"
    },
    "dependTableColumnType": {
      "type": "string"
    },
    "dependTableDesc": {
      "type": "string"
    },
    "dependTableName": {
      "type": "string"
    },
    "fromConditionList": {
      "type": "array",
      "items": {
        "originalRef": "ColumnFromConditionReq",
        "$ref": "#/definitions/ColumnFromConditionReq"
      }
    },
    "groupList": {
      "type": "array",
      "items": {
        "originalRef": "TableColumnConditionGroupReq",
        "$ref": "#/definitions/TableColumnConditionGroupReq"
      }
    },
    "isDynamic": {
      "type": "integer",
      "format": "int32"
    },
    "isPrimary": {
      "type": "integer",
      "format": "int32"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "lineFlag": {
      "type": "integer",
      "format": "int32"
    },
    "masterCalculateMethod": {
      "type": "string"
    },
    "nullAble": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "sameTempColumnIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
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
    },
    "tempCalculateMethod": {
      "type": "string"
    },
    "valueFormula": {
      "type": "string"
    },
    "whereConditionList": {
      "type": "array",
      "items": {
        "originalRef": "ColumnWhereConditionReq",
        "$ref": "#/definitions/ColumnWhereConditionReq"
      }
    }
  },
  "title": "AdsTableColumnReq"
}
```

<a id="schema-b1375f09acc7"></a>
## AdsTableReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberConfigType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dimSequenceColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisDistributedColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisKeyColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisKeyType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hdwDimTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isIncrementTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `planStepId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableChildItemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableGroupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseTableName": {
      "type": "string"
    },
    "caliberConfigType": {
      "type": "integer",
      "format": "int32"
    },
    "dimSequenceColumn": {
      "type": "string"
    },
    "distinctFlag": {
      "type": "string"
    },
    "dorisDistributedColumn": {
      "type": "string"
    },
    "dorisKeyColumn": {
      "type": "string"
    },
    "dorisKeyType": {
      "type": "string"
    },
    "hdwDimTableName": {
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
    "isIncrementTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "planStepId": {
      "type": "integer",
      "format": "int64"
    },
    "remark": {
      "type": "string"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64"
    },
    "tableDesc": {
      "type": "string"
    },
    "tableGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "tableGroupName": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "tableType": {
      "type": "string"
    }
  },
  "title": "AdsTableReq"
}
```

<a id="schema-40fa923d8c56"></a>
## AksoCheckInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `checkName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `checkResult` | `{"type":"object"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "checkName": {
      "type": "string"
    },
    "checkResult": {
      "type": "object"
    }
  },
  "title": "AksoCheckInfo"
}
```

<a id="schema-9da36dd817f5"></a>
## AnalysisParam

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `config` | `{"type":"string","description":"分析内容配置"}` | 未列为必填 | 分析内容配置 |
| `id` | `{"type":"integer","format":"int64","description":"自助分析设计器ID，埋点等使用"}` | 未列为必填 | 自助分析设计器ID，埋点等使用 |
| `linkId` | `{"type":"string","description":"数据源ID 数据集ID、模型ID、区域指标分类ID、院内指标IDS组、ADS模型ID"}` | 未列为必填 | 数据源ID 数据集ID、模型ID、区域指标分类ID、院内指标IDS组、ADS模型ID |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "config": {
      "type": "string",
      "description": "分析内容配置"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "自助分析设计器ID，埋点等使用"
    },
    "linkId": {
      "type": "string",
      "description": "数据源ID 数据集ID、模型ID、区域指标分类ID、院内指标IDS组、ADS模型ID"
    }
  },
  "title": "AnalysisParam"
}
```

<a id="schema-053f187b5448"></a>
## AnalysisParamReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前请求第几页，从0开始"}` | 未列为必填 | 当前请求第几页，从0开始 |
| `params` | `{"description":"即席分析参数","originalRef":"AnalysisParam","$ref":"#/definitions/AnalysisParam"}`<br>模型：[AnalysisParam](../models/A.md#schema-9da36dd817f5) | 未列为必填 | 即席分析参数 |
| `queryParams` | `{"type":"object","description":"通用查询前端添加条件规则"}` | 未列为必填 | 通用查询前端添加条件规则 |
| `type` | `{"type":"integer","format":"int32","description":"请求来源类型"}` | 未列为必填 | 请求来源类型 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前请求第几页，从0开始"
    },
    "params": {
      "description": "即席分析参数",
      "originalRef": "AnalysisParam",
      "$ref": "#/definitions/AnalysisParam"
    },
    "queryParams": {
      "type": "object",
      "description": "通用查询前端添加条件规则"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "请求来源类型"
    }
  },
  "title": "AnalysisParamReq"
}
```

<a id="schema-a8a69b3e65ac"></a>
## AppAnalyzeCategory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryName` | `{"type":"string","description":"分类名称"}` | 未列为必填 | 分类名称 |
| `children` | `{"type":"array","items":{"originalRef":"AppAnalyzeCategory","$ref":"#/definitions/AppAnalyzeCategory"}}`<br>模型：[AppAnalyzeCategory](../models/A.md#schema-a8a69b3e65ac) | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `type` | `{"type":"integer","format":"int32","description":"类型（1 自助分析）"}` | 未列为必填 | 类型（1 自助分析） |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryName": {
      "type": "string",
      "description": "分类名称"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "AppAnalyzeCategory",
        "$ref": "#/definitions/AppAnalyzeCategory"
      }
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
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
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "类型（1 自助分析）"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppAnalyzeCategory"
}
```

<a id="schema-84b11d0eaf55"></a>
## AppApplicationTheme

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `children` | `{"type":"array","items":{"originalRef":"AppApplicationTheme","$ref":"#/definitions/AppApplicationTheme"}}`<br>模型：[AppApplicationTheme](../models/A.md#schema-84b11d0eaf55) | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `parentCodes` | `{"type":"string","description":"所有父级code，逗号分割"}` | 未列为必填 | 所有父级code，逗号分割 |
| `parentId` | `{"type":"integer","format":"int64","description":"直接父级id"}` | 未列为必填 | 直接父级id |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `rootThemeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `seqNoStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemType` | `{"type":"string","description":"BU 业务体系；BA 病案体系"}` | 未列为必填 | BU 业务体系；BA 病案体系 |
| `themeCode` | `{"type":"string","description":"主题编码"}` | 未列为必填 | 主题编码 |
| `themeName` | `{"type":"string","description":"主题名称"}` | 未列为必填 | 主题名称 |
| `themeType` | `{"type":"integer","format":"int32","description":"0 关联指标  1 URL配置"}` | 未列为必填 | 0 关联指标  1 URL配置 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `url` | `{"type":"string","description":"url地址"}` | 未列为必填 | url地址 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "children": {
      "type": "array",
      "items": {
        "originalRef": "AppApplicationTheme",
        "$ref": "#/definitions/AppApplicationTheme"
      }
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "icon": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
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
    "parentCodes": {
      "type": "string",
      "description": "所有父级code，逗号分割"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "直接父级id"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "rootThemeCode": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "seqNoStr": {
      "type": "string"
    },
    "systemType": {
      "type": "string",
      "description": "BU 业务体系；BA 病案体系"
    },
    "themeCode": {
      "type": "string",
      "description": "主题编码"
    },
    "themeName": {
      "type": "string",
      "description": "主题名称"
    },
    "themeType": {
      "type": "integer",
      "format": "int32",
      "description": "0 关联指标  1 URL配置"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "url": {
      "type": "string",
      "description": "url地址"
    }
  },
  "title": "AppApplicationTheme"
}
```

<a id="schema-49ed96375901"></a>
## AppBloodAnalysisLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataSql` | `{"type":"string","description":"步骤sql"}` | 未列为必填 | 步骤sql |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `errorReason` | `{"type":"string","description":"失败原因"}` | 未列为必填 | 失败原因 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `statusFlag` | `{"type":"integer","format":"int32","description":"1成功 2失败"}` | 未列为必填 | 1成功 2失败 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataSql": {
      "type": "string",
      "description": "步骤sql"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "errorReason": {
      "type": "string",
      "description": "失败原因"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "statusFlag": {
      "type": "integer",
      "format": "int32",
      "description": "1成功 2失败"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodAnalysisLog"
}
```

<a id="schema-ff13b05ba76e"></a>
## AppBloodAnalysisResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsCalSql` | `{"type":"string","description":"ADS表计算SQL脚本"}` | 未列为必填 | ADS表计算SQL脚本 |
| `adsConfigType` | `{"type":"string","description":"ADS表配置类型：可视化界面web、sql、perl"}` | 未列为必填 | ADS表配置类型：可视化界面web、sql、perl |
| `adsTableException` | `{"type":"string","description":"ADS表计算状态：异常信息"}` | 未列为必填 | ADS表计算状态：异常信息 |
| `adsTableMeasure` | `{"type":"string","description":"ADS表度量字段"}` | 未列为必填 | ADS表度量字段 |
| `adsTableName` | `{"type":"string","description":"ADS表名称"}` | 未列为必填 | ADS表名称 |
| `adsTableStatus` | `{"type":"integer","format":"int32","description":"ADS表计算状态：0正常 1异常"}` | 未列为必填 | ADS表计算状态：0正常 1异常 |
| `adsTableValue` | `{"type":"string","description":"ADS表结果值"}` | 未列为必填 | ADS表结果值 |
| `calculationType` | `{"type":"integer","format":"int32","description":"ADS表度量值计算方式：0计数去重 1 累加 -1默认"}` | 未列为必填 | ADS表度量值计算方式：0计数去重 1 累加 -1默认 |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberException` | `{"type":"string","description":"口径计算状态：异常信息"}` | 未列为必填 | 口径计算状态：异常信息 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberStatus` | `{"type":"integer","format":"int32","description":"口径计算状态：0正常 1异常"}` | 未列为必填 | 口径计算状态：0正常 1异常 |
| `caliberValue` | `{"type":"string","description":"口径结果值"}` | 未列为必填 | 口径结果值 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dwsCalSql` | `{"type":"string","description":"DWS表计算SQL脚本"}` | 未列为必填 | DWS表计算SQL脚本 |
| `dwsConfigType` | `{"type":"string","description":"DWS表配置类型：可视化界面web、sql、perl"}` | 未列为必填 | DWS表配置类型：可视化界面web、sql、perl |
| `dwsTableException` | `{"type":"string","description":"DWS表计算状态：异常信息"}` | 未列为必填 | DWS表计算状态：异常信息 |
| `dwsTableMeasure` | `{"type":"string","description":"ADS表度量值字段依赖的DWS表字段"}` | 未列为必填 | ADS表度量值字段依赖的DWS表字段 |
| `dwsTableName` | `{"type":"string","description":"DWS表名称"}` | 未列为必填 | DWS表名称 |
| `dwsTableStatus` | `{"type":"integer","format":"int32","description":"DWS表计算状态：0正常 1异常"}` | 未列为必填 | DWS表计算状态：0正常 1异常 |
| `dwsTableTimeField` | `{"type":"string","description":"DWS表业务日期字段"}` | 未列为必填 | DWS表业务日期字段 |
| `dwsTableValue` | `{"type":"string","description":"DWS表结果值"}` | 未列为必填 | DWS表结果值 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isAdsConfig` | `{"type":"integer","format":"int32","description":"ADS表是否配置"}` | 未列为必填 | ADS表是否配置 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isDwsConfig` | `{"type":"integer","format":"int32","description":"DWS表是否配置"}` | 未列为必填 | DWS表是否配置 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `queryEndTime` | `{"type":"string","description":"查询时间区间：结束时间"}` | 未列为必填 | 查询时间区间：结束时间 |
| `queryStartTime` | `{"type":"string","description":"查询时间区间：开始时间"}` | 未列为必填 | 查询时间区间：开始时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"产品编号：yyjc运营决策，zlzb质量指标，jxkh绩效考核，mobile移动端"}` | 未列为必填 | 产品编号：yyjc运营决策，zlzb质量指标，jxkh绩效考核，mobile移动端 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsCalSql": {
      "type": "string",
      "description": "ADS表计算SQL脚本"
    },
    "adsConfigType": {
      "type": "string",
      "description": "ADS表配置类型：可视化界面web、sql、perl"
    },
    "adsTableException": {
      "type": "string",
      "description": "ADS表计算状态：异常信息"
    },
    "adsTableMeasure": {
      "type": "string",
      "description": "ADS表度量字段"
    },
    "adsTableName": {
      "type": "string",
      "description": "ADS表名称"
    },
    "adsTableStatus": {
      "type": "integer",
      "format": "int32",
      "description": "ADS表计算状态：0正常 1异常"
    },
    "adsTableValue": {
      "type": "string",
      "description": "ADS表结果值"
    },
    "calculationType": {
      "type": "integer",
      "format": "int32",
      "description": "ADS表度量值计算方式：0计数去重 1 累加 -1默认"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberException": {
      "type": "string",
      "description": "口径计算状态：异常信息"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberStatus": {
      "type": "integer",
      "format": "int32",
      "description": "口径计算状态：0正常 1异常"
    },
    "caliberValue": {
      "type": "string",
      "description": "口径结果值"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dwsCalSql": {
      "type": "string",
      "description": "DWS表计算SQL脚本"
    },
    "dwsConfigType": {
      "type": "string",
      "description": "DWS表配置类型：可视化界面web、sql、perl"
    },
    "dwsTableException": {
      "type": "string",
      "description": "DWS表计算状态：异常信息"
    },
    "dwsTableMeasure": {
      "type": "string",
      "description": "ADS表度量值字段依赖的DWS表字段"
    },
    "dwsTableName": {
      "type": "string",
      "description": "DWS表名称"
    },
    "dwsTableStatus": {
      "type": "integer",
      "format": "int32",
      "description": "DWS表计算状态：0正常 1异常"
    },
    "dwsTableTimeField": {
      "type": "string",
      "description": "DWS表业务日期字段"
    },
    "dwsTableValue": {
      "type": "string",
      "description": "DWS表结果值"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
    },
    "isAdsConfig": {
      "type": "integer",
      "format": "int32",
      "description": "ADS表是否配置"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除"
    },
    "isDwsConfig": {
      "type": "integer",
      "format": "int32",
      "description": "DWS表是否配置"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "map": {
      "type": "object"
    },
    "queryEndTime": {
      "type": "string",
      "description": "查询时间区间：结束时间"
    },
    "queryStartTime": {
      "type": "string",
      "description": "查询时间区间：开始时间"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "产品编号：yyjc运营决策，zlzb质量指标，jxkh绩效考核，mobile移动端"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodAnalysisResult"
}
```

<a id="schema-cfc4b015af10"></a>
## AppBloodColumnFromRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceColumnName` | `{"type":"string","description":"来源字段名"}` | 未列为必填 | 来源字段名 |
| `sourceTableName` | `{"type":"string","description":"来源表名"}` | 未列为必填 | 来源表名 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `targetColumnName` | `{"type":"string","description":"目标字段名"}` | 未列为必填 | 目标字段名 |
| `targetTableId` | `{"type":"integer","format":"int64","description":"目标表ID"}` | 未列为必填 | 目标表ID |
| `targetTableName` | `{"type":"string","description":"目标表名"}` | 未列为必填 | 目标表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceColumnName": {
      "type": "string",
      "description": "来源字段名"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表名"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "targetColumnName": {
      "type": "string",
      "description": "目标字段名"
    },
    "targetTableId": {
      "type": "integer",
      "format": "int64",
      "description": "目标表ID"
    },
    "targetTableName": {
      "type": "string",
      "description": "目标表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodColumnFromRelation"
}
```

<a id="schema-444186d153d7"></a>
## AppBloodColumnRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceColumnName` | `{"type":"string","description":"来源字段名"}` | 未列为必填 | 来源字段名 |
| `sourceTableName` | `{"type":"string","description":"来源表名"}` | 未列为必填 | 来源表名 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `targetColumnName` | `{"type":"string","description":"目标字段名"}` | 未列为必填 | 目标字段名 |
| `targetTableId` | `{"type":"integer","format":"int64","description":"目标表ID"}` | 未列为必填 | 目标表ID |
| `targetTableName` | `{"type":"string","description":"目标表名"}` | 未列为必填 | 目标表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceColumnName": {
      "type": "string",
      "description": "来源字段名"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表名"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "targetColumnName": {
      "type": "string",
      "description": "目标字段名"
    },
    "targetTableId": {
      "type": "integer",
      "format": "int64",
      "description": "目标表ID"
    },
    "targetTableName": {
      "type": "string",
      "description": "目标表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodColumnRelation"
}
```

<a id="schema-ef1951c8441e"></a>
## AppBloodColumnWhereRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceColumnName` | `{"type":"string","description":"来源字段名"}` | 未列为必填 | 来源字段名 |
| `sourceTableName` | `{"type":"string","description":"来源表名"}` | 未列为必填 | 来源表名 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `targetColumnName` | `{"type":"string","description":"目标字段名"}` | 未列为必填 | 目标字段名 |
| `targetTableId` | `{"type":"integer","format":"int64","description":"目标表ID"}` | 未列为必填 | 目标表ID |
| `targetTableName` | `{"type":"string","description":"目标表名"}` | 未列为必填 | 目标表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceColumnName": {
      "type": "string",
      "description": "来源字段名"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表名"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "targetColumnName": {
      "type": "string",
      "description": "目标字段名"
    },
    "targetTableId": {
      "type": "integer",
      "format": "int64",
      "description": "目标表ID"
    },
    "targetTableName": {
      "type": "string",
      "description": "目标表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodColumnWhereRelation"
}
```

<a id="schema-41ea071609c5"></a>
## AppBloodTableColumn

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `colName` | `{"type":"string","description":"字段名"}` | 未列为必填 | 字段名 |
| `colType` | `{"type":"string","description":"字段类型"}` | 未列为必填 | 字段类型 |
| `columnDataSql` | `{"type":"string","description":"字段计算完整sql"}` | 未列为必填 | 字段计算完整sql |
| `columnSqlExpr` | `{"type":"string","description":"字段表达式"}` | 未列为必填 | 字段表达式 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCalibers` | `{"type":"string","description":"公共口径代码(多个逗号,分割)"}` | 未列为必填 | 公共口径代码(多个逗号,分割) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceDatabase` | `{"type":"string","description":"表字段来源库(依赖表schema前缀)"}` | 未列为必填 | 表字段来源库(依赖表schema前缀) |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tableId` | `{"type":"integer","format":"int64","description":"表ID"}` | 未列为必填 | 表ID |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `tableType` | `{"type":"string","description":"表类型(dws/ads/temp)"}` | 未列为必填 | 表类型(dws/ads/temp) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "colName": {
      "type": "string",
      "description": "字段名"
    },
    "colType": {
      "type": "string",
      "description": "字段类型"
    },
    "columnDataSql": {
      "type": "string",
      "description": "字段计算完整sql"
    },
    "columnSqlExpr": {
      "type": "string",
      "description": "字段表达式"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "pubCalibers": {
      "type": "string",
      "description": "公共口径代码(多个逗号,分割)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceDatabase": {
      "type": "string",
      "description": "表字段来源库(依赖表schema前缀)"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tableId": {
      "type": "integer",
      "format": "int64",
      "description": "表ID"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws/ads/temp)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodTableColumn"
}
```

<a id="schema-230dd001b612"></a>
## AppBloodTableInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTableSql` | `{"type":"string","description":"建表语句"}` | 未列为必填 | 建表语句 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tableDataSql` | `{"type":"string","description":"表的抽取完整sql"}` | 未列为必填 | 表的抽取完整sql |
| `tableFromSql` | `{"type":"string","description":"表的from往后sql"}` | 未列为必填 | 表的from往后sql |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `tableSchema` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dws/ads/temp)"}` | 未列为必填 | 表类型(dws/ads/temp) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTableSql": {
      "type": "string",
      "description": "建表语句"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tableDataSql": {
      "type": "string",
      "description": "表的抽取完整sql"
    },
    "tableFromSql": {
      "type": "string",
      "description": "表的from往后sql"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "tableSchema": {
      "type": "string",
      "description": "表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws/ads/temp)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodTableInfo"
}
```

<a id="schema-72332fc87d92"></a>
## AppBloodTableRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceTableName` | `{"type":"string","description":"来源表"}` | 未列为必填 | 来源表 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tablePlanStepId` | `{"type":"integer","format":"int64","description":"步骤ID"}` | 未列为必填 | 步骤ID |
| `targetTableId` | `{"type":"integer","format":"int64","description":"目标表ID"}` | 未列为必填 | 目标表ID |
| `targetTableName` | `{"type":"string","description":"目标表"}` | 未列为必填 | 目标表 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tablePlanStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤ID"
    },
    "targetTableId": {
      "type": "integer",
      "format": "int64",
      "description": "目标表ID"
    },
    "targetTableName": {
      "type": "string",
      "description": "目标表"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppBloodTableRelation"
}
```

<a id="schema-eac15cdfde8c"></a>
## AppCaliberGenerateAds

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsCondition` | `{"type":"string","description":"ads条件"}` | 未列为必填 | ads条件 |
| `adsTableDesc` | `{"type":"string","description":"ADS表备注"}` | 未列为必填 | ADS表备注 |
| `adsTableName` | `{"type":"string","description":"ADS表名"}` | 未列为必填 | ADS表名 |
| `adsTimekeySource` | `{"type":"string","description":"ADS timekey对应的dws业务时间"}` | 未列为必填 | ADS timekey对应的dws业务时间 |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalOrgName` | `{"type":"string","description":"医院机构(多个逗号分割)"}` | 未列为必填 | 医院机构(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"ads表节点Id"}` | 未列为必填 | ads表节点Id |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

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
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "ads表节点Id"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberGenerateAds"
}
```

<a id="schema-de69afdad86e"></a>
## AppCaliberGenerateDws

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsGenerateId` | `{"type":"integer","format":"int64","description":"ads生成表的主键"}` | 未列为必填 | ads生成表的主键 |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dwsColumnDesc` | `{"type":"string","description":"DWS字段备注"}` | 未列为必填 | DWS字段备注 |
| `dwsColumnName` | `{"type":"string","description":"DWS字段名"}` | 未列为必填 | DWS字段名 |
| `dwsCondition` | `{"type":"string","description":"ads条件"}` | 未列为必填 | ads条件 |
| `dwsTableDesc` | `{"type":"string","description":"DWS表备注"}` | 未列为必填 | DWS表备注 |
| `dwsTableName` | `{"type":"string","description":"DWS表名"}` | 未列为必填 | DWS表名 |
| `hospitalOrgName` | `{"type":"string","description":"医院机构(多个逗号分割)"}` | 未列为必填 | 医院机构(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberName` | `{"type":"string","description":"公共口径名称"}` | 未列为必填 | 公共口径名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"ads表节点Id"}` | 未列为必填 | ads表节点Id |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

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
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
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
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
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
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "ads表节点Id"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberGenerateDws"
}
```

<a id="schema-8100c812a676"></a>
## AppCaliberGenerateDwsCondition

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dwsColumnConditionDesc` | `{"type":"string","description":"DWS字段条件配置"}` | 未列为必填 | DWS字段条件配置 |
| `dwsGenerateId` | `{"type":"integer","format":"int64","description":"dws生成表的ID"}` | 未列为必填 | dws生成表的ID |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberName` | `{"type":"string","description":"公共口径名字"}` | 未列为必填 | 公共口径名字 |
| `publicCaliberId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"ads表节点Id"}` | 未列为必填 | ads表节点Id |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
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
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "ads表节点Id"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberGenerateDwsCondition"
}
```

<a id="schema-108127fe5b9f"></a>
## AppCaliberGenerateDwsHdw

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径ID"}` | 未列为必填 | 口径ID |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dwsGenerateId` | `{"type":"integer","format":"int64","description":"dws生成表的主键"}` | 未列为必填 | dws生成表的主键 |
| `hdwColumnDesc` | `{"type":"string","description":"hdw字段描述"}` | 未列为必填 | hdw字段描述 |
| `hdwColumnName` | `{"type":"string","description":"hdw字段名"}` | 未列为必填 | hdw字段名 |
| `hdwTableDesc` | `{"type":"string","description":"hdw表备注"}` | 未列为必填 | hdw表备注 |
| `hdwTableName` | `{"type":"string","description":"hdw表名"}` | 未列为必填 | hdw表名 |
| `hospitalOrgName` | `{"type":"string","description":"医院机构(多个逗号分割)"}` | 未列为必填 | 医院机构(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径ID"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dwsGenerateId": {
      "type": "integer",
      "format": "int64",
      "description": "dws生成表的主键"
    },
    "hdwColumnDesc": {
      "type": "string",
      "description": "hdw字段描述"
    },
    "hdwColumnName": {
      "type": "string",
      "description": "hdw字段名"
    },
    "hdwTableDesc": {
      "type": "string",
      "description": "hdw表备注"
    },
    "hdwTableName": {
      "type": "string",
      "description": "hdw表名"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberGenerateDwsHdw"
}
```

<a id="schema-e3c5e7fc9643"></a>
## AppCaliberGenerateDwsOds

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径ID"}` | 未列为必填 | 口径ID |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hdwGenerateId` | `{"type":"integer","format":"int64","description":"hdw生成表的主键"}` | 未列为必填 | hdw生成表的主键 |
| `hospitalOrgName` | `{"type":"string","description":"医院机构(多个逗号分割)"}` | 未列为必填 | 医院机构(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `odsColumnDesc` | `{"type":"string","description":"ods字段描述"}` | 未列为必填 | ods字段描述 |
| `odsColumnName` | `{"type":"string","description":"ods字段名"}` | 未列为必填 | ods字段名 |
| `odsTableDesc` | `{"type":"string","description":"ods表备注"}` | 未列为必填 | ods表备注 |
| `odsTableName` | `{"type":"string","description":"ods表名"}` | 未列为必填 | ods表名 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径ID"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hdwGenerateId": {
      "type": "integer",
      "format": "int64",
      "description": "hdw生成表的主键"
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
    "odsColumnDesc": {
      "type": "string",
      "description": "ods字段描述"
    },
    "odsColumnName": {
      "type": "string",
      "description": "ods字段名"
    },
    "odsTableDesc": {
      "type": "string",
      "description": "ods表备注"
    },
    "odsTableName": {
      "type": "string",
      "description": "ods表名"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberGenerateDwsOds"
}
```

<a id="schema-563299db12a3"></a>
## AppCaliberHdwTableColumnMetadata

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnDesc` | `{"type":"string","description":"字段描述"}` | 未列为必填 | 字段描述 |
| `columnLength` | `{"type":"string","description":"字段长度"}` | 未列为必填 | 字段长度 |
| `columnName` | `{"type":"string","description":"字段名"}` | 未列为必填 | 字段名 |
| `columnType` | `{"type":"string","description":"字段类型"}` | 未列为必填 | 字段类型 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `decimalDigits` | `{"type":"string","description":"小数位数"}` | 未列为必填 | 小数位数 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableDesc` | `{"type":"string","description":"表备注"}` | 未列为必填 | 表备注 |
| `tableName` | `{"type":"string","description":"表英文名"}` | 未列为必填 | 表英文名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnDesc": {
      "type": "string",
      "description": "字段描述"
    },
    "columnLength": {
      "type": "string",
      "description": "字段长度"
    },
    "columnName": {
      "type": "string",
      "description": "字段名"
    },
    "columnType": {
      "type": "string",
      "description": "字段类型"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "decimalDigits": {
      "type": "string",
      "description": "小数位数"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableDesc": {
      "type": "string",
      "description": "表备注"
    },
    "tableName": {
      "type": "string",
      "description": "表英文名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberHdwTableColumnMetadata"
}
```

<a id="schema-02aeb403bf56"></a>
## AppCaliberPublicLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名"}` | 未列为必填 | 口径名 |
| `caliberPublicExtendId` | `{"type":"integer","format":"int64","description":"app_caliber_public_extend表的主键"}` | 未列为必填 | app_caliber_public_extend表的主键 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"app_caliber_public表的主键"}` | 未列为必填 | app_caliber_public表的主键 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataJson` | `{"type":"string","description":"数据json"}` | 未列为必填 | 数据json |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `operationName` | `{"type":"string","description":"操作名"}` | 未列为必填 | 操作名 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string","description":"更新人账号"}` | 未列为必填 | 更新人账号 |
| `updateUserNickName` | `{"type":"string","description":"更新人昵称"}` | 未列为必填 | 更新人昵称 |
| `version` | `{"type":"integer","format":"int32","description":"版本号(从小到大递增)"}` | 未列为必填 | 版本号(从小到大递增) |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名"
    },
    "caliberPublicExtendId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_public_extend表的主键"
    },
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_public表的主键"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataJson": {
      "type": "string",
      "description": "数据json"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "operationName": {
      "type": "string",
      "description": "操作名"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string",
      "description": "更新人账号"
    },
    "updateUserNickName": {
      "type": "string",
      "description": "更新人昵称"
    },
    "version": {
      "type": "integer",
      "format": "int32",
      "description": "版本号(从小到大递增)"
    }
  },
  "title": "AppCaliberPublicLog"
}
```

<a id="schema-4c44a5faab12"></a>
## AppCaliberPublicRef

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `colDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `colName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `manualUpdateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `refId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `refModelType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `refType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "colDesc": {
      "type": "string"
    },
    "colName": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "manualUpdateTime": {
      "type": "string",
      "format": "date-time"
    },
    "refId": {
      "type": "integer",
      "format": "int64"
    },
    "refModelType": {
      "type": "string"
    },
    "refType": {
      "type": "string"
    },
    "tableDesc": {
      "type": "string"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "tableName": {
      "type": "string"
    }
  },
  "title": "AppCaliberPublicRef"
}
```

<a id="schema-b4b89e8c3fce"></a>
## AppCaliberTableChildItem

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `allDataSql` | `{"type":"string","description":"全量抽取sql"}` | 未列为必填 | 全量抽取sql |
| `caliberConfigType` | `{"type":"integer","format":"int32","description":"可视化配置类型(1 可视化配置 2 Sql配置)"}` | 未列为必填 | 可视化配置类型(1 可视化配置 2 Sql配置) |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataInsertSql` | `{"type":"string","description":"表insert语句"}` | 未列为必填 | 表insert语句 |
| `dataSelectSql` | `{"type":"string","description":"表select语句"}` | 未列为必填 | 表select语句 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hasSync` | `{"type":"integer","format":"int32","description":"0未同步 1已同步 2未创建"}` | 未列为必填 | 0未同步 1已同步 2未创建 |
| `hospitalOrgs` | `{"type":"string","description":"医院机构"}` | 未列为必填 | 医院机构 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `incrementSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `itemName` | `{"type":"string","description":"子口径名称"}` | 未列为必填 | 子口径名称 |
| `itemVersion` | `{"type":"string","description":"口径版本(区分公版、现场版本口径)"}` | 未列为必填 | 口径版本(区分公版、现场版本口径) |
| `lineFlag` | `{"type":"integer","format":"int32","description":"线路标识(1 dwd、2 hdw、3 ods、4 dws)"}` | 未列为必填 | 线路标识(1 dwd、2 hdw、3 ods、4 dws) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `nodeConfig` | `{"originalRef":"MultiNodeConfig_1","$ref":"#/definitions/MultiNodeConfig_1"}`<br>模型：[MultiNodeConfig_1](../models/M.md#schema-d6c5d31a08f6) | 未列为必填 | 未声明 |
| `pubCalibers` | `{"type":"string","description":"公共口径"}` | 未列为必填 | 公共口径 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceBy` | `{"type":"string","description":"数据来源(该口径走哪条链路,如医信、平台、三方)"}` | 未列为必填 | 数据来源(该口径走哪条链路,如医信、平台、三方) |
| `sqlAnalysisStatus` | `{"type":"integer","format":"int32","description":"sql解析结果(1成功 2失败)"}` | 未列为必填 | sql解析结果(1成功 2失败) |
| `tableDataSql` | `{"type":"string","description":"表数据sql"}` | 未列为必填 | 表数据sql |
| `tableDesc` | `{"type":"string","description":"表描述"}` | 未列为必填 | 表描述 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `tempGroupSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string","description":"更新人账号"}` | 未列为必填 | 更新人账号 |
| `updateUserNickName` | `{"type":"string","description":"更新人昵称"}` | 未列为必填 | 更新人昵称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "allDataSql": {
      "type": "string",
      "description": "全量抽取sql"
    },
    "caliberConfigType": {
      "type": "integer",
      "format": "int32",
      "description": "可视化配置类型(1 可视化配置 2 Sql配置)"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataInsertSql": {
      "type": "string",
      "description": "表insert语句"
    },
    "dataSelectSql": {
      "type": "string",
      "description": "表select语句"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "distinctFlag": {
      "type": "string"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32",
      "description": "0未同步 1已同步 2未创建"
    },
    "hospitalOrgs": {
      "type": "string",
      "description": "医院机构"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "incrementSql": {
      "type": "string"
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
    "itemName": {
      "type": "string",
      "description": "子口径名称"
    },
    "itemVersion": {
      "type": "string",
      "description": "口径版本(区分公版、现场版本口径)"
    },
    "lineFlag": {
      "type": "integer",
      "format": "int32",
      "description": "线路标识(1 dwd、2 hdw、3 ods、4 dws)"
    },
    "map": {
      "type": "object"
    },
    "nodeConfig": {
      "originalRef": "MultiNodeConfig_1",
      "$ref": "#/definitions/MultiNodeConfig_1"
    },
    "pubCalibers": {
      "type": "string",
      "description": "公共口径"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceBy": {
      "type": "string",
      "description": "数据来源(该口径走哪条链路,如医信、平台、三方)"
    },
    "sqlAnalysisStatus": {
      "type": "integer",
      "format": "int32",
      "description": "sql解析结果(1成功 2失败)"
    },
    "tableDataSql": {
      "type": "string",
      "description": "表数据sql"
    },
    "tableDesc": {
      "type": "string",
      "description": "表描述"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws、ads)"
    },
    "tempGroupSql": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string",
      "description": "更新人账号"
    },
    "updateUserNickName": {
      "type": "string",
      "description": "更新人昵称"
    }
  },
  "title": "AppCaliberTableChildItem"
}
```

<a id="schema-d71cc713ed69"></a>
## AppCaliberTableChildItem_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `allDataSql` | `{"type":"string","description":"全量抽取sql"}` | 未列为必填 | 全量抽取sql |
| `caliberConfigType` | `{"type":"integer","format":"int32","description":"可视化配置类型(1 可视化配置 2 Sql配置)"}` | 未列为必填 | 可视化配置类型(1 可视化配置 2 Sql配置) |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataInsertSql` | `{"type":"string","description":"表insert语句"}` | 未列为必填 | 表insert语句 |
| `dataSelectSql` | `{"type":"string","description":"表select语句"}` | 未列为必填 | 表select语句 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hasSync` | `{"type":"integer","format":"int32","description":"0未同步 1已同步 2未创建"}` | 未列为必填 | 0未同步 1已同步 2未创建 |
| `hospitalOrgs` | `{"type":"string","description":"医院机构"}` | 未列为必填 | 医院机构 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `incrementSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `itemName` | `{"type":"string","description":"子口径名称"}` | 未列为必填 | 子口径名称 |
| `itemVersion` | `{"type":"string","description":"口径版本(区分公版、现场版本口径)"}` | 未列为必填 | 口径版本(区分公版、现场版本口径) |
| `lineFlag` | `{"type":"integer","format":"int32","description":"线路标识(1 dwd、2 hdw、3 ods、4 dws)"}` | 未列为必填 | 线路标识(1 dwd、2 hdw、3 ods、4 dws) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `nodeConfig` | `{"originalRef":"MultiNodeConfig_1","$ref":"#/definitions/MultiNodeConfig_1"}`<br>模型：[MultiNodeConfig_1](../models/M.md#schema-d6c5d31a08f6) | 未列为必填 | 未声明 |
| `pubCalibers` | `{"type":"string","description":"公共口径"}` | 未列为必填 | 公共口径 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceBy` | `{"type":"string","description":"数据来源(该口径走哪条链路,如医信、平台、三方)"}` | 未列为必填 | 数据来源(该口径走哪条链路,如医信、平台、三方) |
| `sqlAnalysisStatus` | `{"type":"integer","format":"int32","description":"sql解析结果(1成功 2失败)"}` | 未列为必填 | sql解析结果(1成功 2失败) |
| `tableDataSql` | `{"type":"string","description":"表数据sql"}` | 未列为必填 | 表数据sql |
| `tableDesc` | `{"type":"string","description":"表描述"}` | 未列为必填 | 表描述 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `tempGroupSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string","description":"更新人账号"}` | 未列为必填 | 更新人账号 |
| `updateUserNickName` | `{"type":"string","description":"更新人昵称"}` | 未列为必填 | 更新人昵称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "allDataSql": {
      "type": "string",
      "description": "全量抽取sql"
    },
    "caliberConfigType": {
      "type": "integer",
      "format": "int32",
      "description": "可视化配置类型(1 可视化配置 2 Sql配置)"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataInsertSql": {
      "type": "string",
      "description": "表insert语句"
    },
    "dataSelectSql": {
      "type": "string",
      "description": "表select语句"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "distinctFlag": {
      "type": "string"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32",
      "description": "0未同步 1已同步 2未创建"
    },
    "hospitalOrgs": {
      "type": "string",
      "description": "医院机构"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "incrementSql": {
      "type": "string"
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
    "itemName": {
      "type": "string",
      "description": "子口径名称"
    },
    "itemVersion": {
      "type": "string",
      "description": "口径版本(区分公版、现场版本口径)"
    },
    "lineFlag": {
      "type": "integer",
      "format": "int32",
      "description": "线路标识(1 dwd、2 hdw、3 ods、4 dws)"
    },
    "map": {
      "type": "object"
    },
    "nodeConfig": {
      "originalRef": "MultiNodeConfig_1",
      "$ref": "#/definitions/MultiNodeConfig_1"
    },
    "pubCalibers": {
      "type": "string",
      "description": "公共口径"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceBy": {
      "type": "string",
      "description": "数据来源(该口径走哪条链路,如医信、平台、三方)"
    },
    "sqlAnalysisStatus": {
      "type": "integer",
      "format": "int32",
      "description": "sql解析结果(1成功 2失败)"
    },
    "tableDataSql": {
      "type": "string",
      "description": "表数据sql"
    },
    "tableDesc": {
      "type": "string",
      "description": "表描述"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws、ads)"
    },
    "tempGroupSql": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string",
      "description": "更新人账号"
    },
    "updateUserNickName": {
      "type": "string",
      "description": "更新人昵称"
    }
  },
  "title": "AppCaliberTableChildItem_1"
}
```

<a id="schema-4ea4fdf1c74c"></a>
## AppCaliberTableColumnCondition

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string","description":"条件值"}` | 未列为必填 | 条件值 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `customerSql` | `{"type":"string","description":"自定义sql"}` | 未列为必填 | 自定义sql |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `depends` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expressionField` | `{"type":"string","description":"表达式字段sql (a.ghrc-b.ghrc)"}` | 未列为必填 | 表达式字段sql (a.ghrc-b.ghrc) |
| `expressionFieldDesc` | `{"type":"string","description":"表达式字段描述"}` | 未列为必填 | 表达式字段描述 |
| `groupNo` | `{"type":"integer","format":"int32","description":"组号（一组下对应多个条件，组号先排序，然后order_no后排序）"}` | 未列为必填 | 组号（一组下对应多个条件，组号先排序，然后order_no后排序） |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isPublicCaliber` | `{"type":"integer","format":"int32","description":"是否公用口径"}` | 未列为必填 | 是否公用口径 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string","description":"运费符(大于、等于、小于等等)"}` | 未列为必填 | 运费符(大于、等于、小于等等) |
| `publicCaliberId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultValue` | `{"type":"string","description":"结果值(满足条件的结果值)"}` | 未列为必填 | 结果值(满足条件的结果值) |
| `selectPublicCaliberField` | `{"type":"string","description":"选择的公共口径字段"}` | 未列为必填 | 选择的公共口径字段 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableColId` | `{"type":"integer","format":"int64","description":"表列"}` | 未列为必填 | 表列 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"表id"}` | 未列为必填 | 表id |
| `tableType` | `{"type":"string","description":"表类型(dws/ads)"}` | 未列为必填 | 表类型(dws/ads) |
| `targetValue` | `{"type":"string","description":"目标值"}` | 未列为必填 | 目标值 |
| `type` | `{"type":"string","description":"类型"}` | 未列为必填 | 类型 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string",
      "description": "条件值"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "customerSql": {
      "type": "string",
      "description": "自定义sql"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "depends": {
      "type": "string"
    },
    "expressionField": {
      "type": "string",
      "description": "表达式字段sql (a.ghrc-b.ghrc)"
    },
    "expressionFieldDesc": {
      "type": "string",
      "description": "表达式字段描述"
    },
    "groupNo": {
      "type": "integer",
      "format": "int32",
      "description": "组号（一组下对应多个条件，组号先排序，然后order_no后排序）"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "isPublicCaliber": {
      "type": "integer",
      "format": "int32",
      "description": "是否公用口径"
    },
    "map": {
      "type": "object"
    },
    "operator": {
      "type": "string",
      "description": "运费符(大于、等于、小于等等)"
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
    "resultValue": {
      "type": "string",
      "description": "结果值(满足条件的结果值)"
    },
    "selectPublicCaliberField": {
      "type": "string",
      "description": "选择的公共口径字段"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableColId": {
      "type": "integer",
      "format": "int64",
      "description": "表列"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "表id"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws/ads)"
    },
    "targetValue": {
      "type": "string",
      "description": "目标值"
    },
    "type": {
      "type": "string",
      "description": "类型"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberTableColumnCondition"
}
```

<a id="schema-d65fe235244c"></a>
## AppCaliberTableColumnGroupMapping

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `groupNo` | `{"type":"integer","format":"int32","description":"组号(一组对应一个子查询)"}` | 未列为必填 | 组号(一组对应一个子查询) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceTableCol` | `{"type":"string","description":"来源表列"}` | 未列为必填 | 来源表列 |
| `sourceTableColDesc` | `{"type":"string","description":"来源表列备注"}` | 未列为必填 | 来源表列备注 |
| `sourceTableDesc` | `{"type":"string","description":"来源表备注"}` | 未列为必填 | 来源表备注 |
| `sourceTableName` | `{"type":"string","description":"来源表名(dwd、dws)"}` | 未列为必填 | 来源表名(dwd、dws) |
| `tableCol` | `{"type":"string","description":"dws/ads表字段"}` | 未列为必填 | dws/ads表字段 |
| `tableColId` | `{"type":"string","description":"app_caliber_table_column表主键"}` | 未列为必填 | app_caliber_table_column表主键 |
| `tableInfoId` | `{"type":"string","description":"app_caliber_table_info表主键"}` | 未列为必填 | app_caliber_table_info表主键 |
| `tableName` | `{"type":"string","description":"表名(dws/ads表)"}` | 未列为必填 | 表名(dws/ads表) |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "groupNo": {
      "type": "integer",
      "format": "int32",
      "description": "组号(一组对应一个子查询)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceTableCol": {
      "type": "string",
      "description": "来源表列"
    },
    "sourceTableColDesc": {
      "type": "string",
      "description": "来源表列备注"
    },
    "sourceTableDesc": {
      "type": "string",
      "description": "来源表备注"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表名(dwd、dws)"
    },
    "tableCol": {
      "type": "string",
      "description": "dws/ads表字段"
    },
    "tableColId": {
      "type": "string",
      "description": "app_caliber_table_column表主键"
    },
    "tableInfoId": {
      "type": "string",
      "description": "app_caliber_table_info表主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名(dws/ads表)"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws、ads)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberTableColumnGroupMapping"
}
```

<a id="schema-19e03309af42"></a>
## AppCaliberTableColumnLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `colDesc` | `{"type":"string","description":"字段描述"}` | 未列为必填 | 字段描述 |
| `colLength` | `{"type":"string","description":"字段长度"}` | 未列为必填 | 字段长度 |
| `colName` | `{"type":"string","description":"字段名"}` | 未列为必填 | 字段名 |
| `colType` | `{"type":"string","description":"字段类型"}` | 未列为必填 | 字段类型 |
| `conditionJson` | `{"type":"string","description":"条件明细json"}` | 未列为必填 | 条件明细json |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `decimalDigits` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `defaultValue` | `{"type":"string","description":"字段默认值"}` | 未列为必填 | 字段默认值 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hasSync` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isDynamic` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isMultiple` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPrimary` | `{"type":"integer","format":"int32","description":"是否主键(1是 0否)"}` | 未列为必填 | 是否主键(1是 0否) |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `masterCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nullAble` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableColumnId` | `{"type":"integer","format":"int64","description":"app_caliber_table_column表主键"}` | 未列为必填 | app_caliber_table_column表主键 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"app_caliber_table_info表的主键"}` | 未列为必填 | app_caliber_table_info表的主键 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tempCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempGroupSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string","description":"更新人账号"}` | 未列为必填 | 更新人账号 |
| `updateUserNickName` | `{"type":"string","description":"更新人昵称"}` | 未列为必填 | 更新人昵称 |
| `valueFormula` | `{"type":"string","description":"字段取值"}` | 未列为必填 | 字段取值 |
| `version` | `{"type":"integer","format":"int32","description":"版本号"}` | 未列为必填 | 版本号 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "colDesc": {
      "type": "string",
      "description": "字段描述"
    },
    "colLength": {
      "type": "string",
      "description": "字段长度"
    },
    "colName": {
      "type": "string",
      "description": "字段名"
    },
    "colType": {
      "type": "string",
      "description": "字段类型"
    },
    "conditionJson": {
      "type": "string",
      "description": "条件明细json"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "decimalDigits": {
      "type": "integer",
      "format": "int32"
    },
    "defaultValue": {
      "type": "string",
      "description": "字段默认值"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除"
    },
    "isDynamic": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "isMultiple": {
      "type": "integer",
      "format": "int32"
    },
    "isPrimary": {
      "type": "integer",
      "format": "int32",
      "description": "是否主键(1是 0否)"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "map": {
      "type": "object"
    },
    "masterCalculateMethod": {
      "type": "string"
    },
    "nullAble": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableColumnId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_table_column表主键"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_table_info表的主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tempCalculateMethod": {
      "type": "string"
    },
    "tempGroupSql": {
      "type": "string"
    },
    "tempTableId": {
      "type": "integer",
      "format": "int64"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string",
      "description": "更新人账号"
    },
    "updateUserNickName": {
      "type": "string",
      "description": "更新人昵称"
    },
    "valueFormula": {
      "type": "string",
      "description": "字段取值"
    },
    "version": {
      "type": "integer",
      "format": "int32",
      "description": "版本号"
    }
  },
  "title": "AppCaliberTableColumnLog"
}
```

<a id="schema-b6ee84b88fbb"></a>
## AppCaliberTableColumnMapping

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceTableCol` | `{"type":"string","description":"来源表列"}` | 未列为必填 | 来源表列 |
| `sourceTableColDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceTableDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sourceTableName` | `{"type":"string","description":"来源表名(dwd、dws)"}` | 未列为必填 | 来源表名(dwd、dws) |
| `tableCol` | `{"type":"string","description":"dws/ads表字段"}` | 未列为必填 | dws/ads表字段 |
| `tableColId` | `{"type":"integer","format":"int64","description":"列主键"}` | 未列为必填 | 列主键 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"表主键"}` | 未列为必填 | 表主键 |
| `tableName` | `{"type":"string","description":"表名(dws/ads表)"}` | 未列为必填 | 表名(dws/ads表) |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sourceTableCol": {
      "type": "string",
      "description": "来源表列"
    },
    "sourceTableColDesc": {
      "type": "string"
    },
    "sourceTableDesc": {
      "type": "string"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表名(dwd、dws)"
    },
    "tableCol": {
      "type": "string",
      "description": "dws/ads表字段"
    },
    "tableColId": {
      "type": "integer",
      "format": "int64",
      "description": "列主键"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "表主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名(dws/ads表)"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws、ads)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberTableColumnMapping"
}
```

<a id="schema-42214badea8e"></a>
## AppCaliberTableGroupField

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `colName` | `{"type":"string","description":"字段名"}` | 未列为必填 | 字段名 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableGroupId` | `{"type":"integer","format":"int64","description":"app_caliber_table_group表主键"}` | 未列为必填 | app_caliber_table_group表主键 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "colName": {
      "type": "string",
      "description": "字段名"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableGroupId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_table_group表主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberTableGroupField"
}
```

<a id="schema-e9e651868008"></a>
## AppCaliberTableLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTableSql` | `{"type":"string","description":"建表sql"}` | 未列为必填 | 建表sql |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hasSync` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `incrementSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableDataInsertSql` | `{"type":"string","description":"表数据insert sql"}` | 未列为必填 | 表数据insert sql |
| `tableDataSelectSql` | `{"type":"string","description":"表数据select sql"}` | 未列为必填 | 表数据select sql |
| `tableDataSql` | `{"type":"string","description":"数据sql"}` | 未列为必填 | 数据sql |
| `tableDesc` | `{"type":"string","description":"表描述"}` | 未列为必填 | 表描述 |
| `tableGroupId` | `{"type":"integer","format":"int64","description":"表所属组"}` | 未列为必填 | 表所属组 |
| `tableGroupName` | `{"type":"string","description":"表所属组"}` | 未列为必填 | 表所属组 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"app_caliber_table_info表的主键"}` | 未列为必填 | app_caliber_table_info表的主键 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string","description":"更新人账号"}` | 未列为必填 | 更新人账号 |
| `updateUserNickName` | `{"type":"string","description":"更新人昵称"}` | 未列为必填 | 更新人昵称 |
| `version` | `{"type":"integer","format":"int32","description":"版本号(从小到大递增)"}` | 未列为必填 | 版本号(从小到大递增) |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTableSql": {
      "type": "string",
      "description": "建表sql"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "incrementSql": {
      "type": "string"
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
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "map": {
      "type": "object"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableDataInsertSql": {
      "type": "string",
      "description": "表数据insert sql"
    },
    "tableDataSelectSql": {
      "type": "string",
      "description": "表数据select sql"
    },
    "tableDataSql": {
      "type": "string",
      "description": "数据sql"
    },
    "tableDesc": {
      "type": "string",
      "description": "表描述"
    },
    "tableGroupId": {
      "type": "integer",
      "format": "int64",
      "description": "表所属组"
    },
    "tableGroupName": {
      "type": "string",
      "description": "表所属组"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_table_info表的主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string",
      "description": "更新人账号"
    },
    "updateUserNickName": {
      "type": "string",
      "description": "更新人昵称"
    },
    "version": {
      "type": "integer",
      "format": "int32",
      "description": "版本号(从小到大递增)"
    }
  },
  "title": "AppCaliberTableLog"
}
```

<a id="schema-baea5d10b015"></a>
## AppCaliberTableScript

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `fullScriptCommand` | `{"type":"string","description":"全量命令"}` | 未列为必填 | 全量命令 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `incScriptCommand` | `{"type":"string","description":"增量命令"}` | 未列为必填 | 增量命令 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `lastExecBy` | `{"type":"string","description":"上次执行名称"}` | 未列为必填 | 上次执行名称 |
| `lastExecTime` | `{"type":"string","format":"date-time","description":"上次执行时间"}` | 未列为必填 | 上次执行时间 |
| `lastStatus` | `{"type":"integer","format":"int32","description":"上次执状态 （未知0、成功1、失败2、执行中3）"}` | 未列为必填 | 上次执状态 （未知0、成功1、失败2、执行中3） |
| `logPath` | `{"type":"string","description":"日志路径"}` | 未列为必填 | 日志路径 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `relationTables` | `{"type":"array","items":{"originalRef":"AppCaliberTableScript","$ref":"#/definitions/AppCaliberTableScript"}}`<br>模型：[AppCaliberTableScript](../models/A.md#schema-baea5d10b015) | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "fullScriptCommand": {
      "type": "string",
      "description": "全量命令"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "incScriptCommand": {
      "type": "string",
      "description": "增量命令"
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
    "lastExecBy": {
      "type": "string",
      "description": "上次执行名称"
    },
    "lastExecTime": {
      "type": "string",
      "format": "date-time",
      "description": "上次执行时间"
    },
    "lastStatus": {
      "type": "integer",
      "format": "int32",
      "description": "上次执状态 （未知0、成功1、失败2、执行中3）"
    },
    "logPath": {
      "type": "string",
      "description": "日志路径"
    },
    "map": {
      "type": "object"
    },
    "relationTables": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberTableScript",
        "$ref": "#/definitions/AppCaliberTableScript"
      }
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCaliberTableScript"
}
```

<a id="schema-a4ebaff8a860"></a>
## AppCustomAnalyzeInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryId` | `{"type":"integer","format":"int64","description":"分类id"}` | 未列为必填 | 分类id |
| `createName` | `{"type":"string","description":"创建人名称"}` | 未列为必填 | 创建人名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `createdBy` | `{"type":"string","description":"创建人"}` | 未列为必填 | 创建人 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptId` | `{"type":"string","description":"负责部门id（管理域）"}` | 未列为必填 | 负责部门id（管理域） |
| `evaluationId` | `{"type":"integer","format":"int64","description":"评价标准字典id"}` | 未列为必填 | 评价标准字典id |
| `id` | `{"type":"integer","format":"int64","description":"id主键"}` | 未列为必填 | id主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuPath` | `{"type":"string","description":"菜单路径"}` | 未列为必填 | 菜单路径 |
| `minioUrl` | `{"type":"string","description":"minio目录"}` | 未列为必填 | minio目录 |
| `modifiedBy` | `{"type":"string","description":"更新人"}` | 未列为必填 | 更新人 |
| `modifiyName` | `{"type":"string","description":"更新人名称"}` | 未列为必填 | 更新人名称 |
| `prevId` | `{"type":"integer","format":"int64","description":"原有id"}` | 未列为必填 | 原有id |
| `raisedName` | `{"type":"string","description":"提出人名称"}` | 未列为必填 | 提出人名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportDesc` | `{"type":"string","description":"分析描述"}` | 未列为必填 | 分析描述 |
| `reportName` | `{"type":"string","description":"分析名称"}` | 未列为必填 | 分析名称 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"状态（1发布，2未发布）"}` | 未列为必填 | 状态（1发布，2未发布） |
| `sysMenu` | `{"type":"string","description":"系统菜单配置"}` | 未列为必填 | 系统菜单配置 |
| `type` | `{"type":"integer","format":"int32","description":"类型（1  sql类型，2 指标类型）"}` | 未列为必填 | 类型（1  sql类型，2 指标类型） |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryId": {
      "type": "integer",
      "format": "int64",
      "description": "分类id"
    },
    "createName": {
      "type": "string",
      "description": "创建人名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "createdBy": {
      "type": "string",
      "description": "创建人"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptId": {
      "type": "string",
      "description": "负责部门id（管理域）"
    },
    "evaluationId": {
      "type": "integer",
      "format": "int64",
      "description": "评价标准字典id"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id主键"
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
    "menuPath": {
      "type": "string",
      "description": "菜单路径"
    },
    "minioUrl": {
      "type": "string",
      "description": "minio目录"
    },
    "modifiedBy": {
      "type": "string",
      "description": "更新人"
    },
    "modifiyName": {
      "type": "string",
      "description": "更新人名称"
    },
    "prevId": {
      "type": "integer",
      "format": "int64",
      "description": "原有id"
    },
    "raisedName": {
      "type": "string",
      "description": "提出人名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportDesc": {
      "type": "string",
      "description": "分析描述"
    },
    "reportName": {
      "type": "string",
      "description": "分析名称"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "状态（1发布，2未发布）"
    },
    "sysMenu": {
      "type": "string",
      "description": "系统菜单配置"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "类型（1  sql类型，2 指标类型）"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppCustomAnalyzeInfo"
}
```

<a id="schema-04ceab7b6bef"></a>
## AppDecisionFactorIndicator

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `factorIndicatorId` | `{"type":"string","description":"因素指标ID"}` | 未列为必填 | 因素指标ID |
| `factorIndicatorName` | `{"type":"string","description":"因素指标名称"}` | 未列为必填 | 因素指标名称 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sceneConfigId` | `{"type":"integer","format":"int64","description":"场景配置ID"}` | 未列为必填 | 场景配置ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "factorIndicatorId": {
      "type": "string",
      "description": "因素指标ID"
    },
    "factorIndicatorName": {
      "type": "string",
      "description": "因素指标名称"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sceneConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "场景配置ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDecisionFactorIndicator"
}
```

<a id="schema-82a144c77629"></a>
## AppDecisionInfluenceIndicator

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `influenceIndicatorId` | `{"type":"string","description":"影响指标ID"}` | 未列为必填 | 影响指标ID |
| `influenceIndicatorName` | `{"type":"string","description":"影响指标名称"}` | 未列为必填 | 影响指标名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sceneConfigId` | `{"type":"integer","format":"int64","description":"场景配置ID"}` | 未列为必填 | 场景配置ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "influenceIndicatorId": {
      "type": "string",
      "description": "影响指标ID"
    },
    "influenceIndicatorName": {
      "type": "string",
      "description": "影响指标名称"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sceneConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "场景配置ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDecisionInfluenceIndicator"
}
```

<a id="schema-f34ffbcbd765"></a>
## AppDecisionSceneConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `factorIndicatorId` | `{"type":"string","description":"因素指标ID(多个逗号分割)"}` | 未列为必填 | 因素指标ID(多个逗号分割) |
| `factorIndicatorName` | `{"type":"string","description":"因素指标名称(多个逗号分割)"}` | 未列为必填 | 因素指标名称(多个逗号分割) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `influenceIndicatorId` | `{"type":"string","description":"影响指标ID(多个逗号分割)"}` | 未列为必填 | 影响指标ID(多个逗号分割) |
| `influenceIndicatorName` | `{"type":"string","description":"影响指标名称(多个逗号分割)"}` | 未列为必填 | 影响指标名称(多个逗号分割) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sceneName` | `{"type":"string","description":"场景名称"}` | 未列为必填 | 场景名称 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "factorIndicatorId": {
      "type": "string",
      "description": "因素指标ID(多个逗号分割)"
    },
    "factorIndicatorName": {
      "type": "string",
      "description": "因素指标名称(多个逗号分割)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "influenceIndicatorId": {
      "type": "string",
      "description": "影响指标ID(多个逗号分割)"
    },
    "influenceIndicatorName": {
      "type": "string",
      "description": "影响指标名称(多个逗号分割)"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sceneName": {
      "type": "string",
      "description": "场景名称"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDecisionSceneConfig"
}
```

<a id="schema-9f18e9a97a39"></a>
## AppDeliverCaliberConfirmLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberConfirmContent` | `{"type":"string","description":"口径确认内容详情json(固化数据)"}` | 未列为必填 | 口径确认内容详情json(固化数据) |
| `caliberConfirmStatus` | `{"type":"integer","format":"int32","description":"口径确认状态（1确认 0取消确认）"}` | 未列为必填 | 口径确认状态（1确认 0取消确认） |
| `caliberConfirmUser` | `{"type":"string","description":"口径确认人"}` | 未列为必填 | 口径确认人 |
| `confirmDept` | `{"type":"string","description":"确认部门"}` | 未列为必填 | 确认部门 |
| `confirmResult` | `{"type":"integer","format":"int32","description":"确认结果（1 口径无误  2口径需调整）"}` | 未列为必填 | 确认结果（1 口径无误  2口径需调整） |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataChainFlow` | `{"type":"string","description":"数据链路流程"}` | 未列为必填 | 数据链路流程 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalConfirmUser` | `{"type":"string","description":"院方确认人"}` | 未列为必填 | 院方确认人 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"口径类型(0原子、2复合)"}` | 未列为必填 | 口径类型(0原子、2复合) |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isSegmentCaliber` | `{"type":"integer","format":"int32","description":"是否多段子口径(1是 0否)"}` | 未列为必填 | 是否多段子口径(1是 0否) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberConfirmContent": {
      "type": "string",
      "description": "口径确认内容详情json(固化数据)"
    },
    "caliberConfirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "口径确认状态（1确认 0取消确认）"
    },
    "caliberConfirmUser": {
      "type": "string",
      "description": "口径确认人"
    },
    "confirmDept": {
      "type": "string",
      "description": "确认部门"
    },
    "confirmResult": {
      "type": "integer",
      "format": "int32",
      "description": "确认结果（1 口径无误  2口径需调整）"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataChainFlow": {
      "type": "string",
      "description": "数据链路流程"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hospitalConfirmUser": {
      "type": "string",
      "description": "院方确认人"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "口径类型(0原子、2复合)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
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
    "isSegmentCaliber": {
      "type": "integer",
      "format": "int32",
      "description": "是否多段子口径(1是 0否)"
    },
    "map": {
      "type": "object"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportId": {
      "type": "integer",
      "format": "int64",
      "description": "菜单ID"
    },
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "画布ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "系统代码"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDeliverCaliberConfirmLog"
}
```

<a id="schema-1f1207074eea"></a>
## AppDeliverChainConfirmLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `calculateErrorReason` | `{"type":"string","description":"计算失败原因"}` | 未列为必填 | 计算失败原因 |
| `calculateStatus` | `{"type":"integer","format":"int32","description":"计算状态(1正常 2异常 )"}` | 未列为必填 | 计算状态(1正常 2异常 ) |
| `calculateType` | `{"type":"integer","format":"int32","description":"计算类型(1首页指标计算、2下钻计算 3明细计算)"}` | 未列为必填 | 计算类型(1首页指标计算、2下钻计算 3明细计算) |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `chainConfirmContent` | `{"type":"string","description":"链路确认内容详情json(固化数据)"}` | 未列为必填 | 链路确认内容详情json(固化数据) |
| `chainConfirmStatus` | `{"type":"integer","format":"int32","description":"链路确认状态（1确认 0取消确认）"}` | 未列为必填 | 链路确认状态（1确认 0取消确认） |
| `chainConfirmUser` | `{"type":"string","description":"链路确认人"}` | 未列为必填 | 链路确认人 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"口径类型(0原子、2复合)"}` | 未列为必填 | 口径类型(0原子、2复合) |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorValue` | `{"type":"string","description":"指标值(只有首页的全院维度展示值)"}` | 未列为必填 | 指标值(只有首页的全院维度展示值) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `queryDataEndTime` | `{"type":"string","description":"查询数据的结束时间"}` | 未列为必填 | 查询数据的结束时间 |
| `queryDataStartTime` | `{"type":"string","description":"查询数据的开始时间"}` | 未列为必填 | 查询数据的开始时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "calculateErrorReason": {
      "type": "string",
      "description": "计算失败原因"
    },
    "calculateStatus": {
      "type": "integer",
      "format": "int32",
      "description": "计算状态(1正常 2异常 )"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32",
      "description": "计算类型(1首页指标计算、2下钻计算 3明细计算)"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "chainConfirmContent": {
      "type": "string",
      "description": "链路确认内容详情json(固化数据)"
    },
    "chainConfirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "链路确认状态（1确认 0取消确认）"
    },
    "chainConfirmUser": {
      "type": "string",
      "description": "链路确认人"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "口径类型(0原子、2复合)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorValue": {
      "type": "string",
      "description": "指标值(只有首页的全院维度展示值)"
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
    "queryDataEndTime": {
      "type": "string",
      "description": "查询数据的结束时间"
    },
    "queryDataStartTime": {
      "type": "string",
      "description": "查询数据的开始时间"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportId": {
      "type": "integer",
      "format": "int64",
      "description": "菜单ID"
    },
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "画布ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "系统代码"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDeliverChainConfirmLog"
}
```

<a id="schema-95fb41250264"></a>
## AppDeliverFlowProcessDetailLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `processErrorLog` | `{"type":"string","description":"异常信息"}` | 未列为必填 | 异常信息 |
| `processNodeId` | `{"type":"integer","format":"int64","description":"流程处理节点ID"}` | 未列为必填 | 流程处理节点ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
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
    "processErrorLog": {
      "type": "string",
      "description": "异常信息"
    },
    "processNodeId": {
      "type": "integer",
      "format": "int64",
      "description": "流程处理节点ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDeliverFlowProcessDetailLog"
}
```

<a id="schema-af9dc0056f77"></a>
## AppDeliverFlowProcessLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `batchNo` | `{"type":"integer","format":"int64","description":"批次号"}` | 未列为必填 | 批次号 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `processEndTime` | `{"type":"string","format":"date-time","description":"处理结束时间"}` | 未列为必填 | 处理结束时间 |
| `processErrorLog` | `{"type":"string","description":"错误信息"}` | 未列为必填 | 错误信息 |
| `processNodeType` | `{"type":"string","description":"流程处理节点（解析权限菜单、初始化系统代码、解析画布指标、推送数据到ODR、跑链路确认指标、解析指标引用的公共口径和模型、DF数据处理）"}` | 未列为必填 | 流程处理节点（解析权限菜单、初始化系统代码、解析画布指标、推送数据到ODR、跑链路确认指标、解析指标引用的公共口径和模型、DF数据处理） |
| `processNodeTypeStr` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processStartTime` | `{"type":"string","format":"date-time","description":"处理开始时间"}` | 未列为必填 | 处理开始时间 |
| `processStatus` | `{"type":"string","description":"1处理中 2成功 3失败"}` | 未列为必填 | 1处理中 2成功 3失败 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "batchNo": {
      "type": "integer",
      "format": "int64",
      "description": "批次号"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "processEndTime": {
      "type": "string",
      "format": "date-time",
      "description": "处理结束时间"
    },
    "processErrorLog": {
      "type": "string",
      "description": "错误信息"
    },
    "processNodeType": {
      "type": "string",
      "description": "流程处理节点（解析权限菜单、初始化系统代码、解析画布指标、推送数据到ODR、跑链路确认指标、解析指标引用的公共口径和模型、DF数据处理）"
    },
    "processNodeTypeStr": {
      "type": "string"
    },
    "processStartTime": {
      "type": "string",
      "format": "date-time",
      "description": "处理开始时间"
    },
    "processStatus": {
      "type": "string",
      "description": "1处理中 2成功 3失败"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDeliverFlowProcessLog"
}
```

<a id="schema-1a96682c6cdf"></a>
## AppDeliverMenuProgress

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberConfirmNum` | `{"type":"integer","format":"int32","description":"口径确认数量"}` | 未列为必填 | 口径确认数量 |
| `checkConfirmNum` | `{"type":"integer","format":"int32","description":"口径核对数量"}` | 未列为必填 | 口径核对数量 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"报表ID"}` | 未列为必填 | 报表ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `totalIndicatorNum` | `{"type":"integer","format":"int32","description":"总的指标口径数量"}` | 未列为必填 | 总的指标口径数量 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberConfirmNum": {
      "type": "integer",
      "format": "int32",
      "description": "口径确认数量"
    },
    "checkConfirmNum": {
      "type": "integer",
      "format": "int32",
      "description": "口径核对数量"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportId": {
      "type": "integer",
      "format": "int64",
      "description": "报表ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "系统代码"
    },
    "totalIndicatorNum": {
      "type": "integer",
      "format": "int32",
      "description": "总的指标口径数量"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDeliverMenuProgress"
}
```

<a id="schema-d9a5a0a12396"></a>
## AppDeliverPlatMenuReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `deletedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `platMenuId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `platMenuUrl` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createdAt": {
      "type": "string",
      "format": "date-time"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time"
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
    "menuName": {
      "type": "string"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "platMenuId": {
      "type": "string"
    },
    "platMenuUrl": {
      "type": "string"
    },
    "remark": {
      "type": "string"
    },
    "reportId": {
      "type": "integer",
      "format": "int64"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "sysCode": {
      "type": "string"
    }
  },
  "title": "AppDeliverPlatMenuReqVo"
}
```

<a id="schema-290a1208169d"></a>
## AppDeliverPublicConfirmReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `keyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `reportIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `screenId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "keyWord": {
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
    "screenId": {
      "type": "integer",
      "format": "int64"
    },
    "sysCode": {
      "type": "string"
    }
  },
  "title": "AppDeliverPublicConfirmReq"
}
```

<a id="schema-9b3f7b08ce60"></a>
## AppDeliverScreenIndicatorRelationReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `deletedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `screenId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "reportId": {
      "type": "integer",
      "format": "int64"
    },
    "screenId": {
      "type": "integer",
      "format": "int64"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "sysCode": {
      "type": "string"
    }
  },
  "title": "AppDeliverScreenIndicatorRelationReqVo"
}
```

<a id="schema-cd264ae68973"></a>
## AppDeliverSysOverviewConfigReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `deletedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sysCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sysMenuId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createdAt": {
      "type": "string",
      "format": "date-time"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time"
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
    "menuName": {
      "type": "string"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "sysCode": {
      "type": "string"
    },
    "sysMenuId": {
      "type": "string"
    }
  },
  "title": "AppDeliverSysOverviewConfigReqVo"
}
```

<a id="schema-e7c6370f0c98"></a>
## AppDeliverTagSpecialtyScope

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `bulkFill` | `{"type":"integer","format":"int32","description":"批量填报开关（门禁：仅'要交付'可开，读侧校验）"}` | 未列为必填 | 批量填报开关（门禁：仅'要交付'可开，读侧校验） |
| `confirm` | `{"type":"string","description":"范围确认结论：要交付 / 不交付"}` | 未列为必填 | 范围确认结论：要交付 / 不交付 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键（雪花）"}` | 未列为必填 | 主键（雪花） |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string","description":"专业名称（上游 report 表的菜单名；本库无 report 主表，需经 platform API 或导入时由前端提供）"}` | 未列为必填 | 专业名称（上游 report 表的菜单名；本库无 report 主表，需经 platform API 或导入时由前端提供） |
| `name` | `{"type":"string","description":"专业展示名（可与菜单名微调，缺省取 menu_name）"}` | 未列为必填 | 专业展示名（可与菜单名微调，缺省取 menu_name） |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"业务唯一键之一：现网画布/专业ID（-> app_deliver_screen_indicator_relation.report_id，实测72个唯一值）。指向 screen_indicator_relation，不是 plat_menu（后者是V2功能菜单树）"}` | 未列为必填 | 业务唯一键之一：现网画布/专业ID（-> app_deliver_screen_indicator_relation.report_id，实测72个唯一值）。指向 screen_indicator_relation，不是 plat_menu（后者是V2功能菜单树） |
| `scope` | `{"type":"string","description":"交付范围说明"}` | 未列为必填 | 交付范围说明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `spec` | `{"type":"string","description":"专业说明"}` | 未列为必填 | 专业说明 |
| `sysCode` | `{"type":"string","description":"所属系统：yyjc 运营决策 / jxkh 绩效考核 / zlzb 质量指标（现网 app_deliver_sys_overview_config 权威枚举，实为3个系统）。与 report_id 组成业务唯一键"}` | 未列为必填 | 所属系统：yyjc 运营决策 / jxkh 绩效考核 / zlzb 质量指标（现网 app_deliver_sys_overview_config 权威枚举，实为3个系统）。与 report_id 组成业务唯一键 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "bulkFill": {
      "type": "integer",
      "format": "int32",
      "description": "批量填报开关（门禁：仅'要交付'可开，读侧校验）"
    },
    "confirm": {
      "type": "string",
      "description": "范围确认结论：要交付 / 不交付"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键（雪花）"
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
    "menuName": {
      "type": "string",
      "description": "专业名称（上游 report 表的菜单名；本库无 report 主表，需经 platform API 或导入时由前端提供）"
    },
    "name": {
      "type": "string",
      "description": "专业展示名（可与菜单名微调，缺省取 menu_name）"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportId": {
      "type": "integer",
      "format": "int64",
      "description": "业务唯一键之一：现网画布/专业ID（-> app_deliver_screen_indicator_relation.report_id，实测72个唯一值）。指向 screen_indicator_relation，不是 plat_menu（后者是V2功能菜单树）"
    },
    "scope": {
      "type": "string",
      "description": "交付范围说明"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "spec": {
      "type": "string",
      "description": "专业说明"
    },
    "sysCode": {
      "type": "string",
      "description": "所属系统：yyjc 运营决策 / jxkh 绩效考核 / zlzb 质量指标（现网 app_deliver_sys_overview_config 权威枚举，实为3个系统）。与 report_id 组成业务唯一键"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppDeliverTagSpecialtyScope"
}
```

<a id="schema-3149261ea004"></a>
## AppDimMapping

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `charType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `chartType` | `{"type":"string","description":"chartType"}` | 未列为必填 | chartType |
| `checked` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"originalRef":"AppDimMapping","$ref":"#/definitions/AppDimMapping"}}`<br>模型：[AppDimMapping](../models/A.md#schema-3149261ea004) | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimCode` | `{"type":"string","description":"dimCode"}` | 未列为必填 | dimCode |
| `dimKey` | `{"type":"string","description":"事实表维度key"}` | 未列为必填 | 事实表维度key |
| `dimMemo` | `{"type":"string","description":"维度描述"}` | 未列为必填 | 维度描述 |
| `dimName` | `{"type":"string","description":"维度名称"}` | 未列为必填 | 维度名称 |
| `dimTable` | `{"type":"string","description":"维度表"}` | 未列为必填 | 维度表 |
| `extendColumns` | `{"type":"string","description":"extendColumns"}` | 未列为必填 | extendColumns |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `nextDimKey` | `{"type":"string","description":"维度表对应key"}` | 未列为必填 | 维度表对应key |
| `nextKzKey` | `{"type":"string","description":"nextKzKey"}` | 未列为必填 | nextKzKey |
| `nextKzValue` | `{"type":"string","description":"nextKzValue"}` | 未列为必填 | nextKzValue |
| `parentId` | `{"type":"integer","format":"int64","description":"parentId"}` | 未列为必填 | parentId |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `restrictFlag` | `{"type":"integer","format":"int32","description":"restrictFlag"}` | 未列为必填 | restrictFlag |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `wdkzKey` | `{"type":"string","description":"wdkzKey"}` | 未列为必填 | wdkzKey |
| `wdkzLb` | `{"type":"string","description":"wdkzLb"}` | 未列为必填 | wdkzLb |
| `wdkzName` | `{"type":"string","description":"wdkzName"}` | 未列为必填 | wdkzName |
| `wdkzTable` | `{"type":"string","description":"wdkzTable"}` | 未列为必填 | wdkzTable |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "charType": {
      "type": "string"
    },
    "chartType": {
      "type": "string",
      "description": "chartType"
    },
    "checked": {
      "type": "integer",
      "format": "int32"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "AppDimMapping",
        "$ref": "#/definitions/AppDimMapping"
      }
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dimCode": {
      "type": "string",
      "description": "dimCode"
    },
    "dimKey": {
      "type": "string",
      "description": "事实表维度key"
    },
    "dimMemo": {
      "type": "string",
      "description": "维度描述"
    },
    "dimName": {
      "type": "string",
      "description": "维度名称"
    },
    "dimTable": {
      "type": "string",
      "description": "维度表"
    },
    "extendColumns": {
      "type": "string",
      "description": "extendColumns"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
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
    "nextDimKey": {
      "type": "string",
      "description": "维度表对应key"
    },
    "nextKzKey": {
      "type": "string",
      "description": "nextKzKey"
    },
    "nextKzValue": {
      "type": "string",
      "description": "nextKzValue"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "parentId"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "restrictFlag": {
      "type": "integer",
      "format": "int32",
      "description": "restrictFlag"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "wdkzKey": {
      "type": "string",
      "description": "wdkzKey"
    },
    "wdkzLb": {
      "type": "string",
      "description": "wdkzLb"
    },
    "wdkzName": {
      "type": "string",
      "description": "wdkzName"
    },
    "wdkzTable": {
      "type": "string",
      "description": "wdkzTable"
    }
  },
  "title": "AppDimMapping"
}
```

<a id="schema-1f4795e54a65"></a>
## AppIndicatorAdsRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `atomAdsTableName` | `{"type":"string","description":"原子ads表名"}` | 未列为必填 | 原子ads表名 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deriveAdsTableName` | `{"type":"string","description":"派生ads表名"}` | 未列为必填 | 派生ads表名 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorBusinessCode` | `{"type":"string","description":"指标代码(新指标体系外码)"}` | 未列为必填 | 指标代码(新指标体系外码) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "atomAdsTableName": {
      "type": "string",
      "description": "原子ads表名"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deriveAdsTableName": {
      "type": "string",
      "description": "派生ads表名"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorBusinessCode": {
      "type": "string",
      "description": "指标代码(新指标体系外码)"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorAdsRelation"
}
```

<a id="schema-8ac177fbddb7"></a>
## AppIndicatorApplyInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `additionalComment` | `{"type":"string","description":"补充说明"}` | 未列为必填 | 补充说明 |
| `busiDesc` | `{"type":"string","description":"指标口径定义"}` | 未列为必填 | 指标口径定义 |
| `caliberCode` | `{"type":"string","description":"口径id"}` | 未列为必填 | 口径id |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `createUser` | `{"type":"string","description":"创建人"}` | 未列为必填 | 创建人 |
| `createUserName` | `{"type":"string","description":"创建人名称"}` | 未列为必填 | 创建人名称 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dependIndexJson` | `{"type":"string","description":"指标计算表达式"}` | 未列为必填 | 指标计算表达式 |
| `deptId` | `{"type":"string","description":"负责部门id（管理域）"}` | 未列为必填 | 负责部门id（管理域） |
| `evaluationId` | `{"type":"integer","format":"int64","description":"评价标准字典id"}` | 未列为必填 | 评价标准字典id |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"指标口径类型  0原子、1衍生、2复合)"}` | 未列为必填 | 指标口径类型  0原子、1衍生、2复合) |
| `indicatorClass` | `{"type":"integer","format":"int32","description":"指标分级（1 公开，2 受控）"}` | 未列为必填 | 指标分级（1 公开，2 受控） |
| `indicatorClassificationId` | `{"type":"string","description":"指标分类"}` | 未列为必填 | 指标分类 |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `indicatorUnitDictId` | `{"type":"string","description":"指标单位"}` | 未列为必填 | 指标单位 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `itemName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `publishStatus` | `{"type":"integer","format":"int32","description":"发布状态(1 已发布、2 待定、3 作废、4 待审核、5 审核不通过、6 待配置、7 待上线、8 已上线、9 暂存"}` | 未列为必填 | 发布状态(1 已发布、2 待定、3 作废、4 待审核、5 审核不通过、6 待配置、7 待上线、8 已上线、9 暂存 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `verifyOpinion` | `{"type":"string","description":"审核意见"}` | 未列为必填 | 审核意见 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "additionalComment": {
      "type": "string",
      "description": "补充说明"
    },
    "busiDesc": {
      "type": "string",
      "description": "指标口径定义"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径id"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "createUser": {
      "type": "string",
      "description": "创建人"
    },
    "createUserName": {
      "type": "string",
      "description": "创建人名称"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dependIndexJson": {
      "type": "string",
      "description": "指标计算表达式"
    },
    "deptId": {
      "type": "string",
      "description": "负责部门id（管理域）"
    },
    "evaluationId": {
      "type": "integer",
      "format": "int64",
      "description": "评价标准字典id"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "指标口径类型  0原子、1衍生、2复合)"
    },
    "indicatorClass": {
      "type": "integer",
      "format": "int32",
      "description": "指标分级（1 公开，2 受控）"
    },
    "indicatorClassificationId": {
      "type": "string",
      "description": "指标分类"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
    },
    "indicatorUnitDictId": {
      "type": "string",
      "description": "指标单位"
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
    "itemName": {
      "type": "string",
      "description": "指标名称"
    },
    "map": {
      "type": "object"
    },
    "publishStatus": {
      "type": "integer",
      "format": "int32",
      "description": "发布状态(1 已发布、2 待定、3 作废、4 待审核、5 审核不通过、6 待配置、7 待上线、8 已上线、9 暂存"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "verifyOpinion": {
      "type": "string",
      "description": "审核意见"
    }
  },
  "title": "AppIndicatorApplyInfo"
}
```

<a id="schema-377f7f166d41"></a>
## AppIndicatorApplyLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径id"}` | 未列为必填 | 口径id |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `operateType` | `{"type":"integer","format":"int32","description":"操作类型（1 总览页点击）"}` | 未列为必填 | 操作类型（1 总览页点击） |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `userId` | `{"type":"string","description":"创建人"}` | 未列为必填 | 创建人 |
| `userName` | `{"type":"string","description":"创建人名称"}` | 未列为必填 | 创建人名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径id"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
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
    "operateType": {
      "type": "integer",
      "format": "int32",
      "description": "操作类型（1 总览页点击）"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "userId": {
      "type": "string",
      "description": "创建人"
    },
    "userName": {
      "type": "string",
      "description": "创建人名称"
    }
  },
  "title": "AppIndicatorApplyLog"
}
```

<a id="schema-38244f27a8f9"></a>
## AppIndicatorCalculateMapping

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `newMeasureCode` | `{"type":"string","description":"新体系度量编码"}` | 未列为必填 | 新体系度量编码 |
| `newMeasureFunction` | `{"type":"string","description":"新体系度量函数"}` | 未列为必填 | 新体系度量函数 |
| `newMeasureName` | `{"type":"string","description":"新体系度量名称"}` | 未列为必填 | 新体系度量名称 |
| `oldCalculationType` | `{"type":"integer","format":"int32","description":"老体系计算方式(0计数去重 1累加 2计数 3最大值 -1默认)"}` | 未列为必填 | 老体系计算方式(0计数去重 1累加 2计数 3最大值 -1默认) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "newMeasureCode": {
      "type": "string",
      "description": "新体系度量编码"
    },
    "newMeasureFunction": {
      "type": "string",
      "description": "新体系度量函数"
    },
    "newMeasureName": {
      "type": "string",
      "description": "新体系度量名称"
    },
    "oldCalculationType": {
      "type": "integer",
      "format": "int32",
      "description": "老体系计算方式(0计数去重 1累加 2计数 3最大值 -1默认)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorCalculateMapping"
}
```

<a id="schema-752a834b25a3"></a>
## AppIndicatorCaliberChain

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsColumn` | `{"type":"string","description":"ads字段"}` | 未列为必填 | ads字段 |
| `adsColumnDesc` | `{"type":"string","description":"ads字段描述"}` | 未列为必填 | ads字段描述 |
| `adsTableDesc` | `{"type":"string","description":"ads表描述"}` | 未列为必填 | ads表描述 |
| `adsTableName` | `{"type":"string","description":"ads表名"}` | 未列为必填 | ads表名 |
| `calExpression` | `{"type":"string","description":"复合指标计算口径"}` | 未列为必填 | 复合指标计算口径 |
| `caliberCode` | `{"type":"string","description":"口径ID"}` | 未列为必填 | 口径ID |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dwsColumn` | `{"type":"string","description":"dws字段"}` | 未列为必填 | dws字段 |
| `dwsColumnDesc` | `{"type":"string","description":"dws字段描述"}` | 未列为必填 | dws字段描述 |
| `dwsTableDesc` | `{"type":"string","description":"dws表描述"}` | 未列为必填 | dws表描述 |
| `dwsTableName` | `{"type":"string","description":"dws表名"}` | 未列为必填 | dws表名 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isComposite` | `{"type":"string","description":"是否符合指标口径(复合 、原子)"}` | 未列为必填 | 是否符合指标口径(复合 、原子) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isSupplement` | `{"type":"string","description":"是否补录"}` | 未列为必填 | 是否补录 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsColumn": {
      "type": "string",
      "description": "ads字段"
    },
    "adsColumnDesc": {
      "type": "string",
      "description": "ads字段描述"
    },
    "adsTableDesc": {
      "type": "string",
      "description": "ads表描述"
    },
    "adsTableName": {
      "type": "string",
      "description": "ads表名"
    },
    "calExpression": {
      "type": "string",
      "description": "复合指标计算口径"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径ID"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dwsColumn": {
      "type": "string",
      "description": "dws字段"
    },
    "dwsColumnDesc": {
      "type": "string",
      "description": "dws字段描述"
    },
    "dwsTableDesc": {
      "type": "string",
      "description": "dws表描述"
    },
    "dwsTableName": {
      "type": "string",
      "description": "dws表名"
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
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
    },
    "isComposite": {
      "type": "string",
      "description": "是否符合指标口径(复合 、原子)"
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
    "isSupplement": {
      "type": "string",
      "description": "是否补录"
    },
    "map": {
      "type": "object"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorCaliberChain"
}
```

<a id="schema-45a9dc418465"></a>
## AppIndicatorCaliberDefine

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsTable` | `{"type":"string","description":"口径生成：ads表"}` | 未列为必填 | 口径生成：ads表 |
| `areaFlag` | `{"type":"integer","format":"int32","description":"区域指标标志"}` | 未列为必填 | 区域指标标志 |
| `businessCaliberCode` | `{"type":"string","description":"业务上口径代码"}` | 未列为必填 | 业务上口径代码 |
| `businessDomainFullName` | `{"type":"string","description":"业务域全路径名称"}` | 未列为必填 | 业务域全路径名称 |
| `businessDomainId` | `{"type":"integer","format":"int64","description":"业务域ID"}` | 未列为必填 | 业务域ID |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberDefineDesc` | `{"type":"string","description":"口径定义描述"}` | 未列为必填 | 口径定义描述 |
| `caliberEndTime` | `{"type":"string","format":"date-time","description":"口径结束时间"}` | 未列为必填 | 口径结束时间 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberStartTime` | `{"type":"string","format":"date-time","description":"口径开始时间"}` | 未列为必填 | 口径开始时间 |
| `compositeType` | `{"type":"integer","format":"int32","description":"1 常规复合类型，2 增幅类型"}` | 未列为必填 | 1 常规复合类型，2 增幅类型 |
| `createSource` | `{"type":"string","description":"创建来源（系统，skills_麻醉）"}` | 未列为必填 | 创建来源（系统，skills_麻醉） |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `defineDate` | `{"type":"string","description":"定义日期"}` | 未列为必填 | 定义日期 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deliverCaliberConfirmStatus` | `{"type":"integer","format":"int32","description":"交付确认状态"}` | 未列为必填 | 交付确认状态 |
| `deliverCaliberSource` | `{"type":"string","description":"数据来源(引导式交付使用)"}` | 未列为必填 | 数据来源(引导式交付使用) |
| `deliverDataChainFlow` | `{"type":"string","description":"数据链路(ads-dws-hdw-ods)"}` | 未列为必填 | 数据链路(ads-dws-hdw-ods) |
| `dimDrillDownSeq` | `{"type":"string","description":"维度下钻顺序"}` | 未列为必填 | 维度下钻顺序 |
| `dimension` | `{"type":"string","description":"可选维度"}` | 未列为必填 | 可选维度 |
| `director` | `{"type":"string","description":"负责人"}` | 未列为必填 | 负责人 |
| `dwsSourceColumn` | `{"type":"string","description":"口径生成：ads的timekey对应的dws业务字段"}` | 未列为必填 | 口径生成：ads的timekey对应的dws业务字段 |
| `dwsTable` | `{"type":"string","description":"口径生成：dws表"}` | 未列为必填 | 口径生成：dws表 |
| `factMeasure` | `{"type":"string","description":"口径生成：ads度量值"}` | 未列为必填 | 口径生成：ads度量值 |
| `generateCaliberDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorBusinessCode` | `{"type":"string","description":"指标代码(新指标体系外码)"}` | 未列为必填 | 指标代码(新指标体系外码) |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"指标口径类型  0原子、1衍生、2复合"}` | 未列为必填 | 指标口径类型  0原子、1衍生、2复合 |
| `indicatorCaliberTypeSkill` | `{"type":"integer","format":"int32","description":"指标口径类型  0原子、1派生、2复合)"}` | 未列为必填 | 指标口径类型  0原子、1派生、2复合) |
| `indicatorCategoryId` | `{"type":"integer","format":"int64","description":"分类id(domain表类型4)"}` | 未列为必填 | 分类id(domain表类型4) |
| `indicatorConditionDesc` | `{"type":"string","description":"口径生成：指标口径的条件描述"}` | 未列为必填 | 口径生成：指标口径的条件描述 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `indicatorOrgId` | `{"type":"integer","format":"int64","description":"归属机构id(domain表类型5)"}` | 未列为必填 | 归属机构id(domain表类型5) |
| `isCheck` | `{"type":"integer","format":"int32","description":"口径确认"}` | 未列为必填 | 口径确认 |
| `isDefaultCaliber` | `{"type":"integer","format":"int32","description":"是否默认口径(1是 0否)"}` | 未列为必填 | 是否默认口径(1是 0否) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isSceneFlag` | `{"type":"integer","format":"int32","description":"是否现场新增口径(1是 0否)"}` | 未列为必填 | 是否现场新增口径(1是 0否) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `mergeComputeMode` | `{"type":"integer","format":"int32","description":"多口径合并计算方式"}` | 未列为必填 | 多口径合并计算方式 |
| `oldIndicatorId` | `{"type":"string","description":"老的指标代码"}` | 未列为必填 | 老的指标代码 |
| `publishStatus` | `{"type":"integer","format":"int32","description":"发布状态(1 发版，2 待定，3 作废，4 上线)"}` | 未列为必填 | 发布状态(1 发版，2 待定，3 作废，4 上线) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统码"}` | 未列为必填 | 系统码 |
| `type` | `{"type":"integer","format":"int32","description":"类别(1 当前生效指标  2 待上线指标)"}` | 未列为必填 | 类别(1 当前生效指标  2 待上线指标) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `yearonyearAlgorithm` | `{"type":"integer","format":"int32","description":"同比算法 0 bq-tq/tq  1bq-tq"}` | 未列为必填 | 同比算法 0 bq-tq/tq  1bq-tq |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsTable": {
      "type": "string",
      "description": "口径生成：ads表"
    },
    "areaFlag": {
      "type": "integer",
      "format": "int32",
      "description": "区域指标标志"
    },
    "businessCaliberCode": {
      "type": "string",
      "description": "业务上口径代码"
    },
    "businessDomainFullName": {
      "type": "string",
      "description": "业务域全路径名称"
    },
    "businessDomainId": {
      "type": "integer",
      "format": "int64",
      "description": "业务域ID"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberDefineDesc": {
      "type": "string",
      "description": "口径定义描述"
    },
    "caliberEndTime": {
      "type": "string",
      "format": "date-time",
      "description": "口径结束时间"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberStartTime": {
      "type": "string",
      "format": "date-time",
      "description": "口径开始时间"
    },
    "compositeType": {
      "type": "integer",
      "format": "int32",
      "description": "1 常规复合类型，2 增幅类型"
    },
    "createSource": {
      "type": "string",
      "description": "创建来源（系统，skills_麻醉）"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "defineDate": {
      "type": "string",
      "description": "定义日期"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deliverCaliberConfirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "交付确认状态"
    },
    "deliverCaliberSource": {
      "type": "string",
      "description": "数据来源(引导式交付使用)"
    },
    "deliverDataChainFlow": {
      "type": "string",
      "description": "数据链路(ads-dws-hdw-ods)"
    },
    "dimDrillDownSeq": {
      "type": "string",
      "description": "维度下钻顺序"
    },
    "dimension": {
      "type": "string",
      "description": "可选维度"
    },
    "director": {
      "type": "string",
      "description": "负责人"
    },
    "dwsSourceColumn": {
      "type": "string",
      "description": "口径生成：ads的timekey对应的dws业务字段"
    },
    "dwsTable": {
      "type": "string",
      "description": "口径生成：dws表"
    },
    "factMeasure": {
      "type": "string",
      "description": "口径生成：ads度量值"
    },
    "generateCaliberDesc": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorBusinessCode": {
      "type": "string",
      "description": "指标代码(新指标体系外码)"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "指标口径类型  0原子、1衍生、2复合"
    },
    "indicatorCaliberTypeSkill": {
      "type": "integer",
      "format": "int32",
      "description": "指标口径类型  0原子、1派生、2复合)"
    },
    "indicatorCategoryId": {
      "type": "integer",
      "format": "int64",
      "description": "分类id(domain表类型4)"
    },
    "indicatorConditionDesc": {
      "type": "string",
      "description": "口径生成：指标口径的条件描述"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
    },
    "indicatorOrgId": {
      "type": "integer",
      "format": "int64",
      "description": "归属机构id(domain表类型5)"
    },
    "isCheck": {
      "type": "integer",
      "format": "int32",
      "description": "口径确认"
    },
    "isDefaultCaliber": {
      "type": "integer",
      "format": "int32",
      "description": "是否默认口径(1是 0否)"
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
    "isSceneFlag": {
      "type": "integer",
      "format": "int32",
      "description": "是否现场新增口径(1是 0否)"
    },
    "map": {
      "type": "object"
    },
    "mergeComputeMode": {
      "type": "integer",
      "format": "int32",
      "description": "多口径合并计算方式"
    },
    "oldIndicatorId": {
      "type": "string",
      "description": "老的指标代码"
    },
    "publishStatus": {
      "type": "integer",
      "format": "int32",
      "description": "发布状态(1 发版，2 待定，3 作废，4 上线)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "系统码"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "类别(1 当前生效指标  2 待上线指标)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "yearonyearAlgorithm": {
      "type": "integer",
      "format": "int32",
      "description": "同比算法 0 bq-tq/tq  1bq-tq"
    }
  },
  "title": "AppIndicatorCaliberDefine"
}
```

<a id="schema-d13f9aaaadc0"></a>
## AppIndicatorDimensionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dimKey": {
      "type": "string"
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "AppIndicatorDimensionReq"
}
```

<a id="schema-0bbcdf68fb8f"></a>
## AppIndicatorDomainReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `level` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `zbtx` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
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
    "name": {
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
    },
    "zbtx": {
      "type": "string"
    }
  },
  "title": "AppIndicatorDomainReq"
}
```

<a id="schema-9912e2c3158b"></a>
## AppIndicatorDrillDownConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `adsTableName` | `{"type":"string","description":"指标依赖的ads表"}` | 未列为必填 | 指标依赖的ads表 |
| `allColumns` | `{"type":"array","items":{"originalRef":"IndicatorDrillDownConfig","$ref":"#/definitions/IndicatorDrillDownConfig"}}`<br>模型：[IndicatorDrillDownConfig](../models/I.md#schema-1a5b85e3ddcd) | 未列为必填 | 未声明 |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `checkedColumns` | `{"type":"array","items":{"originalRef":"columnConfig","$ref":"#/definitions/columnConfig"}}`<br>模型：[columnConfig](../models/C.md#schema-ec0607e3503e) | 未列为必填 | 未声明 |
| `config` | `{"type":"string","description":"指标下钻明细列配置"}` | 未列为必填 | 指标下钻明细列配置 |
| `configType` | `{"type":"integer","format":"int32","description":"配置类型(单节点: 0或空 模型配置模式; 1 自定义sql; 多节点 : 2 [后续解析config再去区分模型和自定义sql])"}` | 未列为必填 | 配置类型(单节点: 0或空 模型配置模式; 1 自定义sql; 多节点 : 2 [后续解析config再去区分模型和自定义sql]) |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `customSql` | `{"type":"string","description":"自定义sql"}` | 未列为必填 | 自定义sql |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `distinctFlag` | `{"type":"string","description":"计数去重标识"}` | 未列为必填 | 计数去重标识 |
| `drillDownDetails` | `{"type":"array","items":{"originalRef":"DrillDownDetail","$ref":"#/definitions/DrillDownDetail"}}`<br>模型：[DrillDownDetail](../models/D.md#schema-3a9fe3d31ac9) | 未列为必填 | 未声明 |
| `factTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorBusinessCode` | `{"type":"string","description":"指标代码(新指标体系外码)"}` | 未列为必填 | 指标代码(新指标体系外码) |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `nodeType` | `{"type":"integer","format":"int32","description":"节点类型;[1单节点; 2 多节点, 3 实时]"}` | 未列为必填 | 节点类型;[1单节点; 2 多节点, 3 实时] |
| `notExist` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "adsTableName": {
      "type": "string",
      "description": "指标依赖的ads表"
    },
    "allColumns": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorDrillDownConfig",
        "$ref": "#/definitions/IndicatorDrillDownConfig"
      }
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "checkedColumns": {
      "type": "array",
      "items": {
        "originalRef": "columnConfig",
        "$ref": "#/definitions/columnConfig"
      }
    },
    "config": {
      "type": "string",
      "description": "指标下钻明细列配置"
    },
    "configType": {
      "type": "integer",
      "format": "int32",
      "description": "配置类型(单节点: 0或空 模型配置模式; 1 自定义sql; 多节点 : 2 [后续解析config再去区分模型和自定义sql])"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "customSql": {
      "type": "string",
      "description": "自定义sql"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "distinctFlag": {
      "type": "string",
      "description": "计数去重标识"
    },
    "drillDownDetails": {
      "type": "array",
      "items": {
        "originalRef": "DrillDownDetail",
        "$ref": "#/definitions/DrillDownDetail"
      }
    },
    "factTable": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorBusinessCode": {
      "type": "string",
      "description": "指标代码(新指标体系外码)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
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
    "nodeType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型;[1单节点; 2 多节点, 3 实时]"
    },
    "notExist": {
      "type": "boolean"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorDrillDownConfig"
}
```

<a id="schema-73a64fb63588"></a>
## AppIndicatorException

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `checkType` | `{"type":"integer","format":"int32","description":"0 规则检测  1手动添加"}` | 未列为必填 | 0 规则检测  1手动添加 |
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `endDate` | `{"type":"string","format":"date-time","description":"异常结束时间"}` | 未列为必填 | 异常结束时间 |
| `exceptionMsg` | `{"type":"string","description":"错误原因"}` | 未列为必填 | 错误原因 |
| `exceptionStatus` | `{"type":"integer","format":"int32","description":"1异常  2疑似异常"}` | 未列为必填 | 1异常  2疑似异常 |
| `handleStatus` | `{"type":"integer","format":"int32","description":"0未处理  1已处理"}` | 未列为必填 | 0未处理  1已处理 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `reason` | `{"type":"string","description":"发生原因"}` | 未列为必填 | 发生原因 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `scopeDept` | `{"type":"string","description":"指标范围-科室"}` | 未列为必填 | 指标范围-科室 |
| `scopeHospital` | `{"type":"string","description":"指标范围-院区"}` | 未列为必填 | 指标范围-院区 |
| `scopeName` | `{"type":"string","description":"指标范围中文描述"}` | 未列为必填 | 指标范围中文描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `showConfig` | `{"type":"integer","format":"int32","description":"异常显示 0使用默认  1自定义"}` | 未列为必填 | 异常显示 0使用默认  1自定义 |
| `showMsg` | `{"type":"string","description":"自定义错误显示"}` | 未列为必填 | 自定义错误显示 |
| `startDate` | `{"type":"string","format":"date-time","description":"异常开始时间"}` | 未列为必填 | 异常开始时间 |
| `unit` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string","description":"updateBy"}` | 未列为必填 | updateBy |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `value` | `{"type":"string","description":"指标值"}` | 未列为必填 | 指标值 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "checkType": {
      "type": "integer",
      "format": "int32",
      "description": "0 规则检测  1手动添加"
    },
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "endDate": {
      "type": "string",
      "format": "date-time",
      "description": "异常结束时间"
    },
    "exceptionMsg": {
      "type": "string",
      "description": "错误原因"
    },
    "exceptionStatus": {
      "type": "integer",
      "format": "int32",
      "description": "1异常  2疑似异常"
    },
    "handleStatus": {
      "type": "integer",
      "format": "int32",
      "description": "0未处理  1已处理"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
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
    "reason": {
      "type": "string",
      "description": "发生原因"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "scopeDept": {
      "type": "string",
      "description": "指标范围-科室"
    },
    "scopeHospital": {
      "type": "string",
      "description": "指标范围-院区"
    },
    "scopeName": {
      "type": "string",
      "description": "指标范围中文描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "showConfig": {
      "type": "integer",
      "format": "int32",
      "description": "异常显示 0使用默认  1自定义"
    },
    "showMsg": {
      "type": "string",
      "description": "自定义错误显示"
    },
    "startDate": {
      "type": "string",
      "format": "date-time",
      "description": "异常开始时间"
    },
    "unit": {
      "type": "string"
    },
    "updateBy": {
      "type": "string",
      "description": "updateBy"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "value": {
      "type": "string",
      "description": "指标值"
    }
  },
  "title": "AppIndicatorException"
}
```

<a id="schema-79712f7bdfb3"></a>
## AppIndicatorExceptionConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `exceptionStatus` | `{"type":"integer","format":"int32","description":"1异常  2疑似异常"}` | 未列为必填 | 1异常  2疑似异常 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pcImage` | `{"type":"string","description":"pc端图片路径"}` | 未列为必填 | pc端图片路径 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `screenImage` | `{"type":"string","description":"大屏图片路径"}` | 未列为必填 | 大屏图片路径 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `showMsg` | `{"type":"string","description":"自定义错误显示"}` | 未列为必填 | 自定义错误显示 |
| `showType` | `{"type":"integer","format":"int32","description":"0显示水印  1显示图片   2显示当前值+水印   3显示当前值"}` | 未列为必填 | 0显示水印  1显示图片   2显示当前值+水印   3显示当前值 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "exceptionStatus": {
      "type": "integer",
      "format": "int32",
      "description": "1异常  2疑似异常"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "pcImage": {
      "type": "string",
      "description": "pc端图片路径"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "screenImage": {
      "type": "string",
      "description": "大屏图片路径"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "showMsg": {
      "type": "string",
      "description": "自定义错误显示"
    },
    "showType": {
      "type": "integer",
      "format": "int32",
      "description": "0显示水印  1显示图片   2显示当前值+水印   3显示当前值"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorExceptionConfig"
}
```

<a id="schema-8cb346065507"></a>
## AppIndicatorLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberStatusDesc` | `{"type":"string","description":"口径状态"}` | 未列为必填 | 口径状态 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataId` | `{"type":"string","description":"指标id  or 域ID"}` | 未列为必填 | 指标id  or 域ID |
| `dataJson` | `{"type":"string","description":"数据内容"}` | 未列为必填 | 数据内容 |
| `dataName` | `{"type":"string","description":"指标名称 or 域名称"}` | 未列为必填 | 指标名称 or 域名称 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorDetailJson` | `{"type":"string","description":"指标数据详情json"}` | 未列为必填 | 指标数据详情json |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `newConfig` | `{"type":"string","description":"新配置"}` | 未列为必填 | 新配置 |
| `oldConfig` | `{"type":"string","description":"旧配置"}` | 未列为必填 | 旧配置 |
| `operMenu` | `{"type":"string","description":"操作菜单"}` | 未列为必填 | 操作菜单 |
| `operationContent` | `{"type":"string","description":"操作内容"}` | 未列为必填 | 操作内容 |
| `operationName` | `{"type":"string","description":"操作名"}` | 未列为必填 | 操作名 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `total` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32","description":"类型(1指标 2域)"}` | 未列为必填 | 类型(1指标 2域) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string","description":"操作人账号"}` | 未列为必填 | 操作人账号 |
| `updateUserNickName` | `{"type":"string","description":"操作人昵称"}` | 未列为必填 | 操作人昵称 |
| `version` | `{"type":"integer","format":"int32","description":"版本号"}` | 未列为必填 | 版本号 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberStatusDesc": {
      "type": "string",
      "description": "口径状态"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataId": {
      "type": "string",
      "description": "指标id  or 域ID"
    },
    "dataJson": {
      "type": "string",
      "description": "数据内容"
    },
    "dataName": {
      "type": "string",
      "description": "指标名称 or 域名称"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorDetailJson": {
      "type": "string",
      "description": "指标数据详情json"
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
    "newConfig": {
      "type": "string",
      "description": "新配置"
    },
    "oldConfig": {
      "type": "string",
      "description": "旧配置"
    },
    "operMenu": {
      "type": "string",
      "description": "操作菜单"
    },
    "operationContent": {
      "type": "string",
      "description": "操作内容"
    },
    "operationName": {
      "type": "string",
      "description": "操作名"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "total": {
      "type": "integer",
      "format": "int32"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "类型(1指标 2域)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string",
      "description": "操作人账号"
    },
    "updateUserNickName": {
      "type": "string",
      "description": "操作人昵称"
    },
    "version": {
      "type": "integer",
      "format": "int32",
      "description": "版本号"
    }
  },
  "title": "AppIndicatorLog"
}
```

<a id="schema-c501fa662fe9"></a>
## AppIndicatorOverviewConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `condition` | `{"type":"string","description":"条件"}` | 未列为必填 | 条件 |
| `configCode` | `{"type":"string","description":"编码"}` | 未列为必填 | 编码 |
| `configName` | `{"type":"string","description":"名称"}` | 未列为必填 | 名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `groupCode` | `{"type":"string","description":"分组编码"}` | 未列为必填 | 分组编码 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorID` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `indicatorMark` | `{"type":"string","description":"指标标识名称"}` | 未列为必填 | 指标标识名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isDirectory` | `{"type":"integer","format":"int32","description":"是否是目录"}` | 未列为必填 | 是否是目录 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modelConfig` | `{"type":"string","description":"模型配置"}` | 未列为必填 | 模型配置 |
| `modelId` | `{"type":"integer","format":"int64","description":"模型id"}` | 未列为必填 | 模型id |
| `parentCode` | `{"type":"string","description":"父节点编码"}` | 未列为必填 | 父节点编码 |
| `parentName` | `{"type":"string","description":"父节点名称"}` | 未列为必填 | 父节点名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `themeType` | `{"type":"string","description":"主题id，1 指标总览，2 三级绩效"}` | 未列为必填 | 主题id，1 指标总览，2 三级绩效 |
| `type` | `{"type":"string","description":"类型"}` | 未列为必填 | 类型 |
| `unit` | `{"type":"string","description":"单位"}` | 未列为必填 | 单位 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
    },
    "condition": {
      "type": "string",
      "description": "条件"
    },
    "configCode": {
      "type": "string",
      "description": "编码"
    },
    "configName": {
      "type": "string",
      "description": "名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "groupCode": {
      "type": "string",
      "description": "分组编码"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorID": {
      "type": "string",
      "description": "指标编码"
    },
    "indicatorMark": {
      "type": "string",
      "description": "指标标识名称"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除"
    },
    "isDirectory": {
      "type": "integer",
      "format": "int32",
      "description": "是否是目录"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "map": {
      "type": "object"
    },
    "modelConfig": {
      "type": "string",
      "description": "模型配置"
    },
    "modelId": {
      "type": "integer",
      "format": "int64",
      "description": "模型id"
    },
    "parentCode": {
      "type": "string",
      "description": "父节点编码"
    },
    "parentName": {
      "type": "string",
      "description": "父节点名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "themeType": {
      "type": "string",
      "description": "主题id，1 指标总览，2 三级绩效"
    },
    "type": {
      "type": "string",
      "description": "类型"
    },
    "unit": {
      "type": "string",
      "description": "单位"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorOverviewConfig"
}
```

<a id="schema-f07e5b237f42"></a>
## AppIndicatorOverviewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `keyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "keyWord": {
      "type": "string"
    },
    "menuCode": {
      "type": "string"
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "AppIndicatorOverviewReq"
}
```

<a id="schema-58eca9098476"></a>
## AppIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorClassificationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statusList` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "statusList": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    }
  },
  "title": "AppIndicatorReq"
}
```

<a id="schema-a742a599ed00"></a>
## AppIndicatorRole

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `filterDeptFlag` | `{"type":"integer","format":"int32","description":"是否过滤科室标识"}` | 未列为必填 | 是否过滤科室标识 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleId` | `{"type":"string","description":"角色编码"}` | 未列为必填 | 角色编码 |
| `roleName` | `{"type":"string","description":"roleName"}` | 未列为必填 | roleName |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `type` | `{"type":"integer","format":"int32","description":"type"}` | 未列为必填 | type |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "filterDeptFlag": {
      "type": "integer",
      "format": "int32",
      "description": "是否过滤科室标识"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleId": {
      "type": "string",
      "description": "角色编码"
    },
    "roleName": {
      "type": "string",
      "description": "roleName"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "type"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorRole"
}
```

<a id="schema-18eaa0c177ef"></a>
## AppIndicatorServerLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessType` | `{"type":"integer","format":"int32","description":"业务类型（0查询 1新增 2修改 3删除 4其他）"}` | 未列为必填 | 业务类型（0查询 1新增 2修改 3删除 4其他） |
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `callerId` | `{"type":"string","description":"调用者ID"}` | 未列为必填 | 调用者ID |
| `code` | `{"type":"string","description":"状态"}` | 未列为必填 | 状态 |
| `costTime` | `{"type":"integer","format":"int64","description":"耗时(毫秒)"}` | 未列为必填 | 耗时(毫秒) |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptId` | `{"type":"string","description":"科室id"}` | 未列为必填 | 科室id |
| `eventName` | `{"type":"string","description":"事件名称"}` | 未列为必填 | 事件名称 |
| `hospitalId` | `{"type":"string","description":"医院id"}` | 未列为必填 | 医院id |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string","description":"消息"}` | 未列为必填 | 消息 |
| `methodType` | `{"type":"string","description":"请求方式"}` | 未列为必填 | 请求方式 |
| `param` | `{"type":"string","description":"请求参数内容"}` | 未列为必填 | 请求参数内容 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `requestIp` | `{"type":"string","description":"请求ip"}` | 未列为必填 | 请求ip |
| `requestUrl` | `{"type":"string","description":"请求路径"}` | 未列为必填 | 请求路径 |
| `result` | `{"type":"string","description":"响应参数内容"}` | 未列为必填 | 响应参数内容 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统编码"}` | 未列为必填 | 系统编码 |
| `traceId` | `{"type":"string","description":"追踪ID"}` | 未列为必填 | 追踪ID |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `userId` | `{"type":"string","description":"用户id"}` | 未列为必填 | 用户id |
| `userName` | `{"type":"string","description":"用户名称"}` | 未列为必填 | 用户名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessType": {
      "type": "integer",
      "format": "int32",
      "description": "业务类型（0查询 1新增 2修改 3删除 4其他）"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "callerId": {
      "type": "string",
      "description": "调用者ID"
    },
    "code": {
      "type": "string",
      "description": "状态"
    },
    "costTime": {
      "type": "integer",
      "format": "int64",
      "description": "耗时(毫秒)"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptId": {
      "type": "string",
      "description": "科室id"
    },
    "eventName": {
      "type": "string",
      "description": "事件名称"
    },
    "hospitalId": {
      "type": "string",
      "description": "医院id"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "message": {
      "type": "string",
      "description": "消息"
    },
    "methodType": {
      "type": "string",
      "description": "请求方式"
    },
    "param": {
      "type": "string",
      "description": "请求参数内容"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "requestIp": {
      "type": "string",
      "description": "请求ip"
    },
    "requestUrl": {
      "type": "string",
      "description": "请求路径"
    },
    "result": {
      "type": "string",
      "description": "响应参数内容"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "系统编码"
    },
    "traceId": {
      "type": "string",
      "description": "追踪ID"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "userId": {
      "type": "string",
      "description": "用户id"
    },
    "userName": {
      "type": "string",
      "description": "用户名称"
    }
  },
  "title": "AppIndicatorServerLog"
}
```

<a id="schema-5c2cd7fe470d"></a>
## AppIndicatorServerLogReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `caliberId` | `{"type":"string","description":"三方callerID"}` | 未列为必填 | 三方callerID |
| `code` | `{"type":"string","description":"状态"}` | 未列为必填 | 状态 |
| `endDate` | `{"type":"string","description":"结束时间"}` | 未列为必填 | 结束时间 |
| `requestType` | `{"type":"string","description":"请求类型"}` | 未列为必填 | 请求类型 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string","description":"开始时间"}` | 未列为必填 | 开始时间 |
| `url` | `{"type":"string","description":"请求地址"}` | 未列为必填 | 请求地址 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
    },
    "caliberId": {
      "type": "string",
      "description": "三方callerID"
    },
    "code": {
      "type": "string",
      "description": "状态"
    },
    "endDate": {
      "type": "string",
      "description": "结束时间"
    },
    "requestType": {
      "type": "string",
      "description": "请求类型"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "startDate": {
      "type": "string",
      "description": "开始时间"
    },
    "url": {
      "type": "string",
      "description": "请求地址"
    }
  },
  "title": "AppIndicatorServerLogReq"
}
```

<a id="schema-e10b4e5c1421"></a>
## AppIndicatorStatusReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorStatus` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorStatus": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "AppIndicatorStatusReq"
}
```

<a id="schema-affe2012fcaf"></a>
## AppIndicatorSumWayMapping

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `newIndicatorNatureCode` | `{"type":"string","description":"新体系指标性质(对应是否状态指标)"}` | 未列为必填 | 新体系指标性质(对应是否状态指标) |
| `newIndicatorSumWayCode` | `{"type":"string","description":"新体系汇总方式"}` | 未列为必填 | 新体系汇总方式 |
| `oldIsStateIndicator` | `{"type":"integer","format":"int32","description":"是否状态指标 -查询当天数据(0非 1是)"}` | 未列为必填 | 是否状态指标 -查询当天数据(0非 1是) |
| `oldStateType` | `{"type":"integer","format":"int32","description":"如果是状态指标，数据类型：1平均值，2最后一天"}` | 未列为必填 | 如果是状态指标，数据类型：1平均值，2最后一天 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "newIndicatorNatureCode": {
      "type": "string",
      "description": "新体系指标性质(对应是否状态指标)"
    },
    "newIndicatorSumWayCode": {
      "type": "string",
      "description": "新体系汇总方式"
    },
    "oldIsStateIndicator": {
      "type": "integer",
      "format": "int32",
      "description": "是否状态指标 -查询当天数据(0非 1是)"
    },
    "oldStateType": {
      "type": "integer",
      "format": "int32",
      "description": "如果是状态指标，数据类型：1平均值，2最后一天"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorSumWayMapping"
}
```

<a id="schema-7473e6192880"></a>
## AppIndicatorTheme

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `chapterCode` | `{"type":"string","description":"章节code"}` | 未列为必填 | 章节code |
| `chapterName` | `{"type":"string","description":"章节name"}` | 未列为必填 | 章节name |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `themeId` | `{"type":"integer","format":"int64","description":"规范域id"}` | 未列为必填 | 规范域id |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "chapterCode": {
      "type": "string",
      "description": "章节code"
    },
    "chapterName": {
      "type": "string",
      "description": "章节name"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "themeId": {
      "type": "integer",
      "format": "int64",
      "description": "规范域id"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppIndicatorTheme"
}
```

<a id="schema-a322ae29503a"></a>
## AppReleaseRelationReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `ids` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `versionType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "ids": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "versionType": {
      "type": "string"
    }
  },
  "title": "AppReleaseRelationReq"
}
```

<a id="schema-8b6daff208a3"></a>
## AppReleaseUpgradeArchive

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `bakupEndTime` | `{"type":"string","format":"date-time","description":"备份结束时间"}` | 未列为必填 | 备份结束时间 |
| `bakupFileName` | `{"type":"string","description":"备份文件名称"}` | 未列为必填 | 备份文件名称 |
| `bakupFilePath` | `{"type":"string","description":"备份文件路径"}` | 未列为必填 | 备份文件路径 |
| `bakupStartTime` | `{"type":"string","format":"date-time","description":"备份开始时间"}` | 未列为必填 | 备份开始时间 |
| `contrastEndTime` | `{"type":"string","format":"date-time","description":"比对结束时间"}` | 未列为必填 | 比对结束时间 |
| `contrastStartTime` | `{"type":"string","format":"date-time","description":"比对开始时间"}` | 未列为必填 | 比对开始时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `currentStatus` | `{"type":"integer","format":"int32","description":"当前状态(0 正常，1 正在备份，2 正在比对，3 正在还原)"}` | 未列为必填 | 当前状态(0 正常，1 正在备份，2 正在比对，3 正在还原) |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `fileUploadEndTime` | `{"type":"string","format":"date-time","description":"文件上传结束时间"}` | 未列为必填 | 文件上传结束时间 |
| `fileUploadStartTime` | `{"type":"string","format":"date-time","description":"文件上传开始时间"}` | 未列为必填 | 文件上传开始时间 |
| `id` | `{"type":"integer","format":"int64","description":"id主键"}` | 未列为必填 | id主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `releaseSummary` | `{"type":"string","description":"概要信息"}` | 未列为必填 | 概要信息 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"状态  0 完成，1 进行中"}` | 未列为必填 | 状态  0 完成，1 进行中 |
| `total` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `upgradeDesc` | `{"type":"string","description":"描述"}` | 未列为必填 | 描述 |
| `upgradeFileName` | `{"type":"string","description":"升级文件名称"}` | 未列为必填 | 升级文件名称 |
| `upgradeFilePath` | `{"type":"string","description":"升级文件路径"}` | 未列为必填 | 升级文件路径 |
| `version` | `{"type":"string","description":"版本"}` | 未列为必填 | 版本 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "bakupEndTime": {
      "type": "string",
      "format": "date-time",
      "description": "备份结束时间"
    },
    "bakupFileName": {
      "type": "string",
      "description": "备份文件名称"
    },
    "bakupFilePath": {
      "type": "string",
      "description": "备份文件路径"
    },
    "bakupStartTime": {
      "type": "string",
      "format": "date-time",
      "description": "备份开始时间"
    },
    "contrastEndTime": {
      "type": "string",
      "format": "date-time",
      "description": "比对结束时间"
    },
    "contrastStartTime": {
      "type": "string",
      "format": "date-time",
      "description": "比对开始时间"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "currentStatus": {
      "type": "integer",
      "format": "int32",
      "description": "当前状态(0 正常，1 正在备份，2 正在比对，3 正在还原)"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "fileUploadEndTime": {
      "type": "string",
      "format": "date-time",
      "description": "文件上传结束时间"
    },
    "fileUploadStartTime": {
      "type": "string",
      "format": "date-time",
      "description": "文件上传开始时间"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id主键"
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
    "releaseSummary": {
      "type": "string",
      "description": "概要信息"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "状态  0 完成，1 进行中"
    },
    "total": {
      "type": "integer",
      "format": "int32"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "upgradeDesc": {
      "type": "string",
      "description": "描述"
    },
    "upgradeFileName": {
      "type": "string",
      "description": "升级文件名称"
    },
    "upgradeFilePath": {
      "type": "string",
      "description": "升级文件路径"
    },
    "version": {
      "type": "string",
      "description": "版本"
    }
  },
  "title": "AppReleaseUpgradeArchive"
}
```

<a id="schema-0c0e60b9bbce"></a>
## AppReleaseVersionPackageReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `relationSourceCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `relationSourceName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `relationTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `relationTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `relationType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "relationSourceCode": {
      "type": "string"
    },
    "relationSourceName": {
      "type": "string"
    },
    "relationTableId": {
      "type": "integer",
      "format": "int64"
    },
    "relationTableName": {
      "type": "string"
    },
    "relationType": {
      "type": "string"
    }
  },
  "title": "AppReleaseVersionPackageReq"
}
```

<a id="schema-c13e4d918ff9"></a>
## AppReleaseVersionReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `packageReqList` | `{"type":"array","items":{"originalRef":"AppReleaseVersionPackageReq","$ref":"#/definitions/AppReleaseVersionPackageReq"}}`<br>模型：[AppReleaseVersionPackageReq](../models/A.md#schema-0c0e60b9bbce) | 未列为必填 | 未声明 |
| `versionPackagePath` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionRemark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionText` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionType` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "packageReqList": {
      "type": "array",
      "items": {
        "originalRef": "AppReleaseVersionPackageReq",
        "$ref": "#/definitions/AppReleaseVersionPackageReq"
      }
    },
    "versionPackagePath": {
      "type": "string"
    },
    "versionRemark": {
      "type": "string"
    },
    "versionText": {
      "type": "string"
    },
    "versionType": {
      "type": "string"
    }
  },
  "title": "AppReleaseVersionReq"
}
```

<a id="schema-00823ffdfb37"></a>
## AppSupplementDimConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"string","description":"按该维度配置的口径列表"}` | 未列为必填 | 按该维度配置的口径列表 |
| `caliberNames` | `{"type":"string","description":"按该维度配置的口径名称（显示用）"}` | 未列为必填 | 按该维度配置的口径名称（显示用） |
| `configName` | `{"type":"string","description":"配置名称"}` | 未列为必填 | 配置名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dim1DataKeys` | `{"type":"string","description":"补录维度1选择的数据keys"}` | 未列为必填 | 补录维度1选择的数据keys |
| `dim1DataNames` | `{"type":"string","description":"补录维度1选择的数据名称（显示用）"}` | 未列为必填 | 补录维度1选择的数据名称（显示用） |
| `dim1Key` | `{"type":"string","description":"补录维度1key"}` | 未列为必填 | 补录维度1key |
| `dim1Name` | `{"type":"string","description":"补录维度1名称"}` | 未列为必填 | 补录维度1名称 |
| `dim2DataKeys` | `{"type":"string","description":"补录维度2选择的数据keys"}` | 未列为必填 | 补录维度2选择的数据keys |
| `dim2DataNames` | `{"type":"string","description":"补录维度2选择的数据名称（显示用）"}` | 未列为必填 | 补录维度2选择的数据名称（显示用） |
| `dim2Key` | `{"type":"string","description":"补录维度2key"}` | 未列为必填 | 补录维度2key |
| `dim2Name` | `{"type":"string","description":"补录维度2名称"}` | 未列为必填 | 补录维度2名称 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorIds` | `{"type":"string","description":"按该维度配置的指标列表"}` | 未列为必填 | 按该维度配置的指标列表 |
| `indicatorNames` | `{"type":"string","description":"按该维度配置的指标名称（显示用）"}` | 未列为必填 | 按该维度配置的指标名称（显示用） |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCodes": {
      "type": "string",
      "description": "按该维度配置的口径列表"
    },
    "caliberNames": {
      "type": "string",
      "description": "按该维度配置的口径名称（显示用）"
    },
    "configName": {
      "type": "string",
      "description": "配置名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dim1DataKeys": {
      "type": "string",
      "description": "补录维度1选择的数据keys"
    },
    "dim1DataNames": {
      "type": "string",
      "description": "补录维度1选择的数据名称（显示用）"
    },
    "dim1Key": {
      "type": "string",
      "description": "补录维度1key"
    },
    "dim1Name": {
      "type": "string",
      "description": "补录维度1名称"
    },
    "dim2DataKeys": {
      "type": "string",
      "description": "补录维度2选择的数据keys"
    },
    "dim2DataNames": {
      "type": "string",
      "description": "补录维度2选择的数据名称（显示用）"
    },
    "dim2Key": {
      "type": "string",
      "description": "补录维度2key"
    },
    "dim2Name": {
      "type": "string",
      "description": "补录维度2名称"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorIds": {
      "type": "string",
      "description": "按该维度配置的指标列表"
    },
    "indicatorNames": {
      "type": "string",
      "description": "按该维度配置的指标名称（显示用）"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppSupplementDimConfig"
}
```

<a id="schema-78d7d1f993b2"></a>
## AppSupplementDimIndicator

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimConfigId` | `{"type":"integer","format":"int64","description":"关联的维度配置id"}` | 未列为必填 | 关联的维度配置id |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `relationIds` | `{"type":"string","description":"限定可用的维度关系id集合，多个以逗号分隔；为空表示适用全部维度关系"}` | 未列为必填 | 限定可用的维度关系id集合，多个以逗号分隔；为空表示适用全部维度关系 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度配置id"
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
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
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
    "relationIds": {
      "type": "string",
      "description": "限定可用的维度关系id集合，多个以逗号分隔；为空表示适用全部维度关系"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppSupplementDimIndicator"
}
```

<a id="schema-7aec572dd65f"></a>
## AppSupplementDimRelation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrl` | `{"type":"string","description":"附件url"}` | 未列为必填 | 附件url |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dim1Key` | `{"type":"string","description":"补录维度1key"}` | 未列为必填 | 补录维度1key |
| `dim1Name` | `{"type":"string","description":"补录维度1名称"}` | 未列为必填 | 补录维度1名称 |
| `dim1Value` | `{"type":"integer","format":"int64","description":"补录维度1选择的值"}` | 未列为必填 | 补录维度1选择的值 |
| `dim1ValueName` | `{"type":"string","description":"补录维度1选择的值名称"}` | 未列为必填 | 补录维度1选择的值名称 |
| `dim2Key` | `{"type":"string","description":"补录维度2key"}` | 未列为必填 | 补录维度2key |
| `dim2Name` | `{"type":"string","description":"补录维度2名称"}` | 未列为必填 | 补录维度2名称 |
| `dim2Value` | `{"type":"integer","format":"int64","description":"补录维度2选择的值"}` | 未列为必填 | 补录维度2选择的值 |
| `dim2ValueName` | `{"type":"string","description":"补录维度2名称的值名称"}` | 未列为必填 | 补录维度2名称的值名称 |
| `dimConfigId` | `{"type":"integer","format":"int64","description":"关联的维度配置id"}` | 未列为必填 | 关联的维度配置id |
| `enableSupplement` | `{"type":"integer","format":"int32","description":"开启补录1开启 0 关闭"}` | 未列为必填 | 开启补录1开启 0 关闭 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrl": {
      "type": "string",
      "description": "附件url"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dim1Key": {
      "type": "string",
      "description": "补录维度1key"
    },
    "dim1Name": {
      "type": "string",
      "description": "补录维度1名称"
    },
    "dim1Value": {
      "type": "integer",
      "format": "int64",
      "description": "补录维度1选择的值"
    },
    "dim1ValueName": {
      "type": "string",
      "description": "补录维度1选择的值名称"
    },
    "dim2Key": {
      "type": "string",
      "description": "补录维度2key"
    },
    "dim2Name": {
      "type": "string",
      "description": "补录维度2名称"
    },
    "dim2Value": {
      "type": "integer",
      "format": "int64",
      "description": "补录维度2选择的值"
    },
    "dim2ValueName": {
      "type": "string",
      "description": "补录维度2名称的值名称"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度配置id"
    },
    "enableSupplement": {
      "type": "integer",
      "format": "int32",
      "description": "开启补录1开启 0 关闭"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppSupplementDimRelation"
}
```

<a id="schema-ac5704d45be8"></a>
## AppSupplementDimValueMAttach

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrl` | `{"type":"string","description":"附件urls"}` | 未列为必填 | 附件urls |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"integer","format":"int64","description":"科室代理键"}` | 未列为必填 | 科室代理键 |
| `dimConfigId` | `{"type":"integer","format":"int64","description":"关联的维度配置id"}` | 未列为必填 | 关联的维度配置id |
| `dimMonth` | `{"type":"string","format":"date-time","description":"月份(YYYY-MM-01)"}` | 未列为必填 | 月份(YYYY-MM-01) |
| `dimRelationId` | `{"type":"integer","format":"int64","description":"关联的维度明细id"}` | 未列为必填 | 关联的维度明细id |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `supplementMId` | `{"type":"integer","format":"int64","description":"月度补录数据ID"}` | 未列为必填 | 月度补录数据ID |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrl": {
      "type": "string",
      "description": "附件urls"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptKey": {
      "type": "integer",
      "format": "int64",
      "description": "科室代理键"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度配置id"
    },
    "dimMonth": {
      "type": "string",
      "format": "date-time",
      "description": "月份(YYYY-MM-01)"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度明细id"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院代理键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "supplementMId": {
      "type": "integer",
      "format": "int64",
      "description": "月度补录数据ID"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppSupplementDimValueMAttach"
}
```

<a id="schema-d5c979cdb832"></a>
## AppSupplementDimValueQAttach

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrl` | `{"type":"string","description":"附件urls"}` | 未列为必填 | 附件urls |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"integer","format":"int64","description":"科室代理键"}` | 未列为必填 | 科室代理键 |
| `dimConfigId` | `{"type":"integer","format":"int64","description":"关联的维度配置id"}` | 未列为必填 | 关联的维度配置id |
| `dimQuarter` | `{"type":"string","format":"date-time","description":"季度(YYYY-MM-01)"}` | 未列为必填 | 季度(YYYY-MM-01) |
| `dimRelationId` | `{"type":"integer","format":"int64","description":"关联的维度明细id"}` | 未列为必填 | 关联的维度明细id |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `supplementQId` | `{"type":"integer","format":"int64","description":"季度补录数据ID"}` | 未列为必填 | 季度补录数据ID |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrl": {
      "type": "string",
      "description": "附件urls"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptKey": {
      "type": "integer",
      "format": "int64",
      "description": "科室代理键"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度配置id"
    },
    "dimQuarter": {
      "type": "string",
      "format": "date-time",
      "description": "季度(YYYY-MM-01)"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度明细id"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院代理键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "supplementQId": {
      "type": "integer",
      "format": "int64",
      "description": "季度补录数据ID"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppSupplementDimValueQAttach"
}
```

<a id="schema-b8a4c5e72487"></a>
## AppSupplementDimValueYAttach

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrl` | `{"type":"string","description":"附件urls"}` | 未列为必填 | 附件urls |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"integer","format":"int64","description":"科室代理键"}` | 未列为必填 | 科室代理键 |
| `dimConfigId` | `{"type":"integer","format":"int64","description":"关联的维度配置id"}` | 未列为必填 | 关联的维度配置id |
| `dimRelationId` | `{"type":"integer","format":"int64","description":"关联的维度明细id"}` | 未列为必填 | 关联的维度明细id |
| `dimYear` | `{"type":"string","format":"date-time","description":"年度(YYYY-MM-01)"}` | 未列为必填 | 年度(YYYY-MM-01) |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `supplementYId` | `{"type":"integer","format":"int64","description":"年度补录数据ID"}` | 未列为必填 | 年度补录数据ID |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrl": {
      "type": "string",
      "description": "附件urls"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptKey": {
      "type": "integer",
      "format": "int64",
      "description": "科室代理键"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度配置id"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的维度明细id"
    },
    "dimYear": {
      "type": "string",
      "format": "date-time",
      "description": "年度(YYYY-MM-01)"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院代理键"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "supplementYId": {
      "type": "integer",
      "format": "int64",
      "description": "年度补录数据ID"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "AppSupplementDimValueYAttach"
}
```

<a id="schema-07fc552ac54e"></a>
## AppSystemConfigReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `configId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `configKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `configType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `configValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `deletedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isHidden` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "configId": {
      "type": "integer",
      "format": "int64"
    },
    "configKey": {
      "type": "string"
    },
    "configName": {
      "type": "string"
    },
    "configType": {
      "type": "integer",
      "format": "int32"
    },
    "configValue": {
      "type": "string"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isHidden": {
      "type": "integer",
      "format": "int32"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "AppSystemConfigReqVo"
}
```

<a id="schema-7ec00a48b855"></a>
## ApplicationThemeIndicatorListReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `busiZbRuleCode` | `{"type":"string","description":"业务域znRuleCode"}` | 未列为必填 | 业务域znRuleCode |
| `dimYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainType` | `{"type":"integer","format":"int32","description":"0业务域 1规范域 2管理域"}` | 未列为必填 | 0业务域 1规范域 2管理域 |
| `isSupplement` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isSupplementFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string","description":" 指标代码/名称"}` | 未列为必填 |  指标代码/名称 |
| `themeCode` | `{"type":"string","description":"themeCode"}` | 未列为必填 | themeCode |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `zbRuleCode` | `{"type":"string","description":"要添加指标的规范域或者管理域的znRuleCode"}` | 未列为必填 | 要添加指标的规范域或者管理域的znRuleCode |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "busiZbRuleCode": {
      "type": "string",
      "description": "业务域znRuleCode"
    },
    "dimYear": {
      "type": "string"
    },
    "domainType": {
      "type": "integer",
      "format": "int32",
      "description": "0业务域 1规范域 2管理域"
    },
    "isSupplement": {
      "type": "integer",
      "format": "int32"
    },
    "isSupplementFlag": {
      "type": "integer",
      "format": "int32"
    },
    "roleId": {
      "type": "string"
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
      "description": "要添加指标的规范域或者管理域的znRuleCode"
    }
  },
  "title": "ApplicationThemeIndicatorListReq"
}
```

<a id="schema-eca45a22a1d0"></a>
## ApplicationThemeReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `themeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "icon": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "themeCode": {
      "type": "string"
    }
  },
  "title": "ApplicationThemeReq"
}
```

<a id="schema-e96098edfd8d"></a>
## appIndicatorSystemConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `configId` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `configKey` | `{"type":"string","description":"参数键名"}` | 未列为必填 | 参数键名 |
| `configName` | `{"type":"string","description":"参数名称"}` | 未列为必填 | 参数名称 |
| `configType` | `{"type":"integer","format":"int32","description":"参数类型"}` | 未列为必填 | 参数类型 |
| `configValue` | `{"type":"string","description":"参数键值"}` | 未列为必填 | 参数键值 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isHidden` | `{"type":"integer","format":"int32","description":"是否隐藏"}` | 未列为必填 | 是否隐藏 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "configId": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "configKey": {
      "type": "string",
      "description": "参数键名"
    },
    "configName": {
      "type": "string",
      "description": "参数名称"
    },
    "configType": {
      "type": "integer",
      "format": "int32",
      "description": "参数类型"
    },
    "configValue": {
      "type": "string",
      "description": "参数键值"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deletedTime": {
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
    "isHidden": {
      "type": "integer",
      "format": "int32",
      "description": "是否隐藏"
    },
    "map": {
      "type": "object"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "appIndicatorSystemConfig"
}
```
