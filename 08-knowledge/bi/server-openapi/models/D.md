# Schema 模型：D

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-63b7995e7e9c"></a>
## DataModelCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `cacheKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `cacheTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `editMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `exportMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `extFunctions` | `{"type":"array","items":{"originalRef":"ExtFunction","$ref":"#/definitions/ExtFunction"}}`<br>模型：[ExtFunction](../models/E.md#schema-78b8250293cf) | 未列为必填 | 未声明 |
| `hiddenCols` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `isOpenCache` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `modelId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `params` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `reqShowNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `token` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `useAuth` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "cacheKey": {
      "type": "string"
    },
    "cacheTime": {
      "type": "integer",
      "format": "int32"
    },
    "editMode": {
      "type": "boolean"
    },
    "exportMode": {
      "type": "boolean"
    },
    "extFunctions": {
      "type": "array",
      "items": {
        "originalRef": "ExtFunction",
        "$ref": "#/definitions/ExtFunction"
      }
    },
    "hiddenCols": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "isOpenCache": {
      "type": "boolean"
    },
    "modelId": {
      "type": "integer",
      "format": "int64"
    },
    "params": {
      "type": "object"
    },
    "reqShowNum": {
      "type": "integer",
      "format": "int32"
    },
    "token": {
      "type": "string"
    },
    "useAuth": {
      "type": "boolean"
    }
  },
  "title": "DataModelCalDto"
}
```

<a id="schema-25b6119f99b1"></a>
## DeliverConfirmUser

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `userId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "userId": {
      "type": "string"
    },
    "userName": {
      "type": "string"
    }
  },
  "title": "DeliverConfirmUser"
}
```

<a id="schema-627de9a8d62c"></a>
## DeliverIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `confirmInfo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `confirmUserList` | `{"type":"array","items":{"originalRef":"DeliverConfirmUser","$ref":"#/definitions/DeliverConfirmUser"}}`<br>模型：[DeliverConfirmUser](../models/D.md#schema-25b6119f99b1) | 未列为必填 | 未声明 |
| `firstMenuCodeList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuCodeList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `userIdList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "confirmInfo": {
      "type": "integer",
      "format": "int32"
    },
    "confirmUserList": {
      "type": "array",
      "items": {
        "originalRef": "DeliverConfirmUser",
        "$ref": "#/definitions/DeliverConfirmUser"
      }
    },
    "firstMenuCodeList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorName": {
      "type": "string"
    },
    "menuCodeList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "userIdList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "DeliverIndicatorReq"
}
```

<a id="schema-74317af4c25a"></a>
## DemoProcForExportDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `modelId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `procList` | `{"type":"array","items":{"originalRef":"DvProcedureItemVo","$ref":"#/definitions/DvProcedureItemVo"}}`<br>模型：[DvProcedureItemVo](../models/D.md#schema-c91eaa0bb5fd) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "modelId": {
      "type": "integer",
      "format": "int64"
    },
    "procList": {
      "type": "array",
      "items": {
        "originalRef": "DvProcedureItemVo",
        "$ref": "#/definitions/DvProcedureItemVo"
      }
    }
  },
  "title": "DemoProcForExportDto"
}
```

<a id="schema-f1798819d252"></a>
## DemoProcForGeneDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `procDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `procList` | `{"type":"array","items":{"originalRef":"DvProcedureItemVo","$ref":"#/definitions/DvProcedureItemVo"}}`<br>模型：[DvProcedureItemVo](../models/D.md#schema-c91eaa0bb5fd) | 未列为必填 | 未声明 |
| `procName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `screenId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "procDesc": {
      "type": "string"
    },
    "procList": {
      "type": "array",
      "items": {
        "originalRef": "DvProcedureItemVo",
        "$ref": "#/definitions/DvProcedureItemVo"
      }
    },
    "procName": {
      "type": "string"
    },
    "screenId": {
      "type": "integer",
      "format": "int64"
    },
    "sourceId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "DemoProcForGeneDto"
}
```

<a id="schema-011870124838"></a>
## DeptSetDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `flag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isVisual` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dimKey": {
      "type": "string"
    },
    "dimName": {
      "type": "string"
    },
    "flag": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isVisual": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "DeptSetDetailReq"
}
```

<a id="schema-0e1f4e458161"></a>
## DownFields

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `aliasName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimSummaryFieldId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factSummaryFieldId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "aliasName": {
      "type": "string"
    },
    "dimSummaryFieldId": {
      "type": "string"
    },
    "factSummaryFieldId": {
      "type": "string"
    }
  },
  "title": "DownFields"
}
```

<a id="schema-8bd8a40e4923"></a>
## DownFields_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `aliasName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimSummaryFieldId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factSummaryFieldId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "aliasName": {
      "type": "string"
    },
    "dimSummaryFieldId": {
      "type": "string"
    },
    "factSummaryFieldId": {
      "type": "string"
    }
  },
  "title": "DownFields_1"
}
```

<a id="schema-8b53257c0922"></a>
## DrillDown

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `downFields` | `{"type":"array","items":{"originalRef":"DownFields","$ref":"#/definitions/DownFields"}}`<br>模型：[DownFields](../models/D.md#schema-0e1f4e458161) | 未列为必填 | 未声明 |
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "downFields": {
      "type": "array",
      "items": {
        "originalRef": "DownFields",
        "$ref": "#/definitions/DownFields"
      }
    },
    "fieldName": {
      "type": "string"
    }
  },
  "title": "DrillDown"
}
```

<a id="schema-6f7a667d5591"></a>
## DrillDown_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `downFields` | `{"type":"array","items":{"originalRef":"DownFields_1","$ref":"#/definitions/DownFields_1"}}`<br>模型：[DownFields_1](../models/D.md#schema-8bd8a40e4923) | 未列为必填 | 未声明 |
| `fieldName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "downFields": {
      "type": "array",
      "items": {
        "originalRef": "DownFields_1",
        "$ref": "#/definitions/DownFields_1"
      }
    },
    "fieldName": {
      "type": "string"
    }
  },
  "title": "DrillDown_1"
}
```

<a id="schema-dcc1094e46bf"></a>
## DvAnalysisConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string","description":"生成的图表类型"}` | 未列为必填 | 生成的图表类型 |
| `bostonZb` | `{"type":"string","description":"波士顿矩阵涉及的关联指标（只能有一个）"}` | 未列为必填 | 波士顿矩阵涉及的关联指标（只能有一个） |
| `causeDims` | `{"type":"string","description":"影响因素的分析涉及的维度"}` | 未列为必填 | 影响因素的分析涉及的维度 |
| `configId` | `{"type":"integer","format":"int64","description":"配置ID，主键"}` | 未列为必填 | 配置ID，主键 |
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `cretrerion` | `{"type":"string","description":"指标好坏判断的标准"}` | 未列为必填 | 指标好坏判断的标准 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `relevanceZb` | `{"type":"string","description":"与表关联的分析指标（存在多个）"}` | 未列为必填 | 与表关联的分析指标（存在多个） |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `specialZb` | `{"type":"string","description":"专项分析指标代码（只能有一个）"}` | 未列为必填 | 专项分析指标代码（只能有一个） |
| `specialZbCond` | `{"type":"string","description":"指标需要重点分析的范围，如 超长住院日：住院天数>25"}` | 未列为必填 | 指标需要重点分析的范围，如 超长住院日：住院天数>25 |
| `updateBy` | `{"type":"string","format":"date-time","description":"updateBy"}` | 未列为必填 | updateBy |
| `zbId` | `{"type":"string","description":"需分析的指标"}` | 未列为必填 | 需分析的指标 |
| `zbName` | `{"type":"string","description":"需分析的指标对应名称"}` | 未列为必填 | 需分析的指标对应名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "analysisType": {
      "type": "string",
      "description": "生成的图表类型"
    },
    "bostonZb": {
      "type": "string",
      "description": "波士顿矩阵涉及的关联指标（只能有一个）"
    },
    "causeDims": {
      "type": "string",
      "description": "影响因素的分析涉及的维度"
    },
    "configId": {
      "type": "integer",
      "format": "int64",
      "description": "配置ID，主键"
    },
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "cretrerion": {
      "type": "string",
      "description": "指标好坏判断的标准"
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
    "relevanceZb": {
      "type": "string",
      "description": "与表关联的分析指标（存在多个）"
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
    "specialZb": {
      "type": "string",
      "description": "专项分析指标代码（只能有一个）"
    },
    "specialZbCond": {
      "type": "string",
      "description": "指标需要重点分析的范围，如 超长住院日：住院天数>25"
    },
    "updateBy": {
      "type": "string",
      "format": "date-time",
      "description": "updateBy"
    },
    "zbId": {
      "type": "string",
      "description": "需分析的指标"
    },
    "zbName": {
      "type": "string",
      "description": "需分析的指标对应名称"
    }
  },
  "title": "DvAnalysisConfig"
}
```

<a id="schema-3ada9e7b4a84"></a>
## DvDataExportLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `exportFileName` | `{"type":"string","description":"导出文件名"}` | 未列为必填 | 导出文件名 |
| `exportPath` | `{"type":"string","description":"导出路径"}` | 未列为必填 | 导出路径 |
| `exportUser` | `{"type":"string","description":"导出人"}` | 未列为必填 | 导出人 |
| `exportUserName` | `{"type":"string","description":"导出人名称"}` | 未列为必填 | 导出人名称 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"状态"}` | 未列为必填 | 状态 |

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
    "exportFileName": {
      "type": "string",
      "description": "导出文件名"
    },
    "exportPath": {
      "type": "string",
      "description": "导出路径"
    },
    "exportUser": {
      "type": "string",
      "description": "导出人"
    },
    "exportUserName": {
      "type": "string",
      "description": "导出人名称"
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
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "状态"
    }
  },
  "title": "DvDataExportLog"
}
```

<a id="schema-9ec2b4a45cf8"></a>
## DvDataModel

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string","description":"智能分析类型"}` | 未列为必填 | 智能分析类型 |
| `apiBody` | `{"type":"string","description":"接口请求BODY参数"}` | 未列为必填 | 接口请求BODY参数 |
| `apiHeaders` | `{"type":"string","description":"请求头"}` | 未列为必填 | 请求头 |
| `apiParams` | `{"type":"string","description":"接口请求URL参数"}` | 未列为必填 | 接口请求URL参数 |
| `apiType` | `{"type":"string","description":"接口请求类型：POST,GET"}` | 未列为必填 | 接口请求类型：POST,GET |
| `apiUrl` | `{"type":"string","description":"接口地址"}` | 未列为必填 | 接口地址 |
| `biToken` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `defaultResult` | `{"type":"string","description":"默认结果"}` | 未列为必填 | 默认结果 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dvDataModelCategory` | `{"description":"dvDataModelCategory","originalRef":"DvDataModelCategory","$ref":"#/definitions/DvDataModelCategory"}`<br>模型：[DvDataModelCategory](../models/D.md#schema-0a97b47647e9) | 未列为必填 | dvDataModelCategory |
| `dvDataModelSqlConfig` | `{"description":"dvDataModelSqlConfig","originalRef":"DvDataModelSqlConfig","$ref":"#/definitions/DvDataModelSqlConfig"}`<br>模型：[DvDataModelSqlConfig](../models/D.md#schema-c7d50f25905b) | 未列为必填 | dvDataModelSqlConfig |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isFilter` | `{"type":"integer","format":"int32","description":"是否是过滤器，0:不是 1是"}` | 未列为必填 | 是否是过滤器，0:不是 1是 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modelCode` | `{"type":"string","description":"模型编码"}` | 未列为必填 | 模型编码 |
| `modelId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `name` | `{"type":"string","description":"模型名称"}` | 未列为必填 | 模型名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `script` | `{"type":"string","description":"script"}` | 未列为必填 | script |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `staticData` | `{"type":"string","description":"静态JSON数据"}` | 未列为必填 | 静态JSON数据 |
| `type` | `{"type":"string","description":"数据模型类型：DB,THIRD_DB,API,THIRD_API,STATIC"}` | 未列为必填 | 数据模型类型：DB,THIRD_DB,API,THIRD_API,STATIC |
| `updateBy` | `{"type":"string","description":"updateBy"}` | 未列为必填 | updateBy |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "analysisType": {
      "type": "string",
      "description": "智能分析类型"
    },
    "apiBody": {
      "type": "string",
      "description": "接口请求BODY参数"
    },
    "apiHeaders": {
      "type": "string",
      "description": "请求头"
    },
    "apiParams": {
      "type": "string",
      "description": "接口请求URL参数"
    },
    "apiType": {
      "type": "string",
      "description": "接口请求类型：POST,GET"
    },
    "apiUrl": {
      "type": "string",
      "description": "接口地址"
    },
    "biToken": {
      "type": "string"
    },
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "defaultResult": {
      "type": "string",
      "description": "默认结果"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dvDataModelCategory": {
      "description": "dvDataModelCategory",
      "originalRef": "DvDataModelCategory",
      "$ref": "#/definitions/DvDataModelCategory"
    },
    "dvDataModelSqlConfig": {
      "description": "dvDataModelSqlConfig",
      "originalRef": "DvDataModelSqlConfig",
      "$ref": "#/definitions/DvDataModelSqlConfig"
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
    "isFilter": {
      "type": "integer",
      "format": "int32",
      "description": "是否是过滤器，0:不是 1是"
    },
    "map": {
      "type": "object"
    },
    "modelCode": {
      "type": "string",
      "description": "模型编码"
    },
    "modelId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "name": {
      "type": "string",
      "description": "模型名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "script": {
      "type": "string",
      "description": "script"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "staticData": {
      "type": "string",
      "description": "静态JSON数据"
    },
    "type": {
      "type": "string",
      "description": "数据模型类型：DB,THIRD_DB,API,THIRD_API,STATIC"
    },
    "updateBy": {
      "type": "string",
      "description": "updateBy"
    }
  },
  "title": "DvDataModel"
}
```

<a id="schema-0a97b47647e9"></a>
## DvDataModelCategory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `cateId` | `{"type":"integer","format":"int64","description":"分类编码"}` | 未列为必填 | 分类编码 |
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `name` | `{"type":"string","description":"分类名称"}` | 未列为必填 | 分类名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateBy` | `{"type":"string","description":"updateBy"}` | 未列为必填 | updateBy |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "cateId": {
      "type": "integer",
      "format": "int64",
      "description": "分类编码"
    },
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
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
    "name": {
      "type": "string",
      "description": "分类名称"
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
    "updateBy": {
      "type": "string",
      "description": "updateBy"
    }
  },
  "title": "DvDataModelCategory"
}
```

<a id="schema-c7d50f25905b"></a>
## DvDataModelSqlConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `cols` | `{"type":"string","description":"sql返回列"}` | 未列为必填 | sql返回列 |
| `configId` | `{"type":"integer","format":"int64","description":"配置编码"}` | 未列为必填 | 配置编码 |
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dsId` | `{"type":"integer","format":"int64","description":"数据源编码"}` | 未列为必填 | 数据源编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isForcePage` | `{"type":"integer","format":"int32","description":"是否强制分页，0:不是 1是"}` | 未列为必填 | 是否强制分页，0:不是 1是 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modelId` | `{"type":"integer","format":"int64","description":"模型编码"}` | 未列为必填 | 模型编码 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `objNum` | `{"type":"integer","format":"int64","description":"最大记录数,默认4000"}` | 未列为必填 | 最大记录数,默认4000 |
| `procName` | `{"type":"string","description":"存储过程"}` | 未列为必填 | 存储过程 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sqlDameng` | `{"type":"string","description":"dameng"}` | 未列为必填 | dameng |
| `sqlMssql` | `{"type":"string","description":"sql server"}` | 未列为必填 | sql server |
| `sqlMysql` | `{"type":"string","description":"mysql"}` | 未列为必填 | mysql |
| `sqlOracle` | `{"type":"string","description":"oracle"}` | 未列为必填 | oracle |
| `sqlParams` | `{"type":"string","description":"sql参数、存储过程参数"}` | 未列为必填 | sql参数、存储过程参数 |
| `sqlPg` | `{"type":"string","description":"sqlPg"}` | 未列为必填 | sqlPg |
| `sqlType` | `{"type":"string","description":"SQL,PROCEDURE"}` | 未列为必填 | SQL,PROCEDURE |
| `updateBy` | `{"type":"string","description":"updateBy"}` | 未列为必填 | updateBy |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "cols": {
      "type": "string",
      "description": "sql返回列"
    },
    "configId": {
      "type": "integer",
      "format": "int64",
      "description": "配置编码"
    },
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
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
    "dsId": {
      "type": "integer",
      "format": "int64",
      "description": "数据源编码"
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
    "isForcePage": {
      "type": "integer",
      "format": "int32",
      "description": "是否强制分页，0:不是 1是"
    },
    "map": {
      "type": "object"
    },
    "modelId": {
      "type": "integer",
      "format": "int64",
      "description": "模型编码"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "objNum": {
      "type": "integer",
      "format": "int64",
      "description": "最大记录数,默认4000"
    },
    "procName": {
      "type": "string",
      "description": "存储过程"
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
    "sqlDameng": {
      "type": "string",
      "description": "dameng"
    },
    "sqlMssql": {
      "type": "string",
      "description": "sql server"
    },
    "sqlMysql": {
      "type": "string",
      "description": "mysql"
    },
    "sqlOracle": {
      "type": "string",
      "description": "oracle"
    },
    "sqlParams": {
      "type": "string",
      "description": "sql参数、存储过程参数"
    },
    "sqlPg": {
      "type": "string",
      "description": "sqlPg"
    },
    "sqlType": {
      "type": "string",
      "description": "SQL,PROCEDURE"
    },
    "updateBy": {
      "type": "string",
      "description": "updateBy"
    }
  },
  "title": "DvDataModelSqlConfig"
}
```

<a id="schema-291d4ad39367"></a>
## DvDataSource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `alias` | `{"type":"string","description":"数据源别名"}` | 未列为必填 | 数据源别名 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dbName` | `{"type":"string","description":"数据库名称"}` | 未列为必填 | 数据库名称 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dsId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `ip` | `{"type":"string","description":"数据库主机名、ip地址(sql server包含实例名)"}` | 未列为必填 | 数据库主机名、ip地址(sql server包含实例名) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `name` | `{"type":"string","description":"数据源名称"}` | 未列为必填 | 数据源名称 |
| `password` | `{"type":"string","description":"数据库密码"}` | 未列为必填 | 数据库密码 |
| `port` | `{"type":"integer","format":"int32","description":"数据库端口"}` | 未列为必填 | 数据库端口 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `serviceType` | `{"type":"string","description":"服务类型"}` | 未列为必填 | 服务类型 |
| `type` | `{"type":"string","description":"数据源类型：SQL_SERVER,MY_SQL,ORACLE,DAMENG"}` | 未列为必填 | 数据源类型：SQL_SERVER,MY_SQL,ORACLE,DAMENG |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `username` | `{"type":"string","description":"数据库用户名"}` | 未列为必填 | 数据库用户名 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "alias": {
      "type": "string",
      "description": "数据源别名"
    },
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dbName": {
      "type": "string",
      "description": "数据库名称"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dsId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "ip": {
      "type": "string",
      "description": "数据库主机名、ip地址(sql server包含实例名)"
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
    "name": {
      "type": "string",
      "description": "数据源名称"
    },
    "password": {
      "type": "string",
      "description": "数据库密码"
    },
    "port": {
      "type": "integer",
      "format": "int32",
      "description": "数据库端口"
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
    "serviceType": {
      "type": "string",
      "description": "服务类型"
    },
    "type": {
      "type": "string",
      "description": "数据源类型：SQL_SERVER,MY_SQL,ORACLE,DAMENG"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "username": {
      "type": "string",
      "description": "数据库用户名"
    }
  },
  "title": "DvDataSource"
}
```

<a id="schema-5c6bb23f140b"></a>
## DvDemoProcedure

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `demoId` | `{"type":"integer","format":"int64","description":"Demo存储ID，主键"}` | 未列为必填 | Demo存储ID，主键 |
| `dsId` | `{"type":"integer","format":"int64","description":"数据源ID"}` | 未列为必填 | 数据源ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modelId` | `{"type":"integer","format":"int64","description":"数据模型ID"}` | 未列为必填 | 数据模型ID |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `procName` | `{"type":"string","description":"存储过程名称"}` | 未列为必填 | 存储过程名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `screenId` | `{"type":"integer","format":"int64","description":"大屏ID"}` | 未列为必填 | 大屏ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateBy` | `{"type":"string","format":"date-time","description":"updateBy"}` | 未列为必填 | updateBy |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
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
    "demoId": {
      "type": "integer",
      "format": "int64",
      "description": "Demo存储ID，主键"
    },
    "dsId": {
      "type": "integer",
      "format": "int64",
      "description": "数据源ID"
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
    "modelId": {
      "type": "integer",
      "format": "int64",
      "description": "数据模型ID"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "procName": {
      "type": "string",
      "description": "存储过程名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "大屏ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateBy": {
      "type": "string",
      "format": "date-time",
      "description": "updateBy"
    }
  },
  "title": "DvDemoProcedure"
}
```

<a id="schema-c927bd26e2c7"></a>
## DvDemoProcedureData

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chartType` | `{"type":"string","description":"存储过程chart_type"}` | 未列为必填 | 存储过程chart_type |
| `code` | `{"type":"string","description":"存储过程code"}` | 未列为必填 | 存储过程code |
| `createBy` | `{"type":"string","description":"createBy"}` | 未列为必填 | createBy |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataId` | `{"type":"integer","format":"int64","description":"Demo存储数据ID，主键"}` | 未列为必填 | Demo存储数据ID，主键 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `demoId` | `{"type":"integer","format":"int64","description":"关联的存储demo ID"}` | 未列为必填 | 关联的存储demo ID |
| `fieldName` | `{"type":"string","description":"字段name"}` | 未列为必填 | 字段name |
| `fieldTitle` | `{"type":"string","description":"字段title"}` | 未列为必填 | 字段title |
| `fieldUnit` | `{"type":"string","description":"字段Unit"}` | 未列为必填 | 字段Unit |
| `fieldValue` | `{"type":"string","description":"字段Value"}` | 未列为必填 | 字段Value |
| `groupName` | `{"type":"string","description":"分组"}` | 未列为必填 | 分组 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableData` | `{"type":"string","description":"表格数据"}` | 未列为必填 | 表格数据 |
| `updateBy` | `{"type":"string","format":"date-time","description":"updateBy"}` | 未列为必填 | updateBy |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "chartType": {
      "type": "string",
      "description": "存储过程chart_type"
    },
    "code": {
      "type": "string",
      "description": "存储过程code"
    },
    "createBy": {
      "type": "string",
      "description": "createBy"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataId": {
      "type": "integer",
      "format": "int64",
      "description": "Demo存储数据ID，主键"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "demoId": {
      "type": "integer",
      "format": "int64",
      "description": "关联的存储demo ID"
    },
    "fieldName": {
      "type": "string",
      "description": "字段name"
    },
    "fieldTitle": {
      "type": "string",
      "description": "字段title"
    },
    "fieldUnit": {
      "type": "string",
      "description": "字段Unit"
    },
    "fieldValue": {
      "type": "string",
      "description": "字段Value"
    },
    "groupName": {
      "type": "string",
      "description": "分组"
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
    },
    "tableData": {
      "type": "string",
      "description": "表格数据"
    },
    "updateBy": {
      "type": "string",
      "format": "date-time",
      "description": "updateBy"
    }
  },
  "title": "DvDemoProcedureData"
}
```

<a id="schema-13356050d6dd"></a>
## DvDict

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryCode` | `{"type":"string","description":"分类code"}` | 未列为必填 | 分类code |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dictId` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `dictName` | `{"type":"string","description":"字典名称"}` | 未列为必填 | 字典名称 |
| `dictValue` | `{"type":"string","description":"字典值"}` | 未列为必填 | 字典值 |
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
    "categoryCode": {
      "type": "string",
      "description": "分类code"
    },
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
    "dictId": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "dictName": {
      "type": "string",
      "description": "字典名称"
    },
    "dictValue": {
      "type": "string",
      "description": "字典值"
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
  "title": "DvDict"
}
```

<a id="schema-30a413eb3555"></a>
## DvDictCategory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryCode` | `{"type":"string","description":"字典分类代码"}` | 未列为必填 | 字典分类代码 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dictCategoryId` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `dictCategoryName` | `{"type":"string","description":"字典分类名称"}` | 未列为必填 | 字典分类名称 |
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
    "categoryCode": {
      "type": "string",
      "description": "字典分类代码"
    },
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
    "dictCategoryId": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "dictCategoryName": {
      "type": "string",
      "description": "字典分类名称"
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
  "title": "DvDictCategory"
}
```

<a id="schema-ef0db16581d2"></a>
## DvFilter

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `config` | `{"type":"string","description":"配置，json"}` | 未列为必填 | 配置，json |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimens` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `filterCode` | `{"type":"string","description":"过滤器编码"}` | 未列为必填 | 过滤器编码 |
| `filterId` | `{"type":"integer","format":"int64","description":"filterId"}` | 未列为必填 | filterId |
| `filterName` | `{"type":"string","description":"过滤器名称"}` | 未列为必填 | 过滤器名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isLock` | `{"type":"integer","format":"int32","description":"是否锁定"}` | 未列为必填 | 是否锁定 |
| `isRealTime` | `{"type":"integer","format":"int32","description":"是否实时数据过滤器 0非 1 是"}` | 未列为必填 | 是否实时数据过滤器 0非 1 是 |
| `isTemplate` | `{"type":"integer","format":"int32","description":"是否是模板，0:不是 1是"}` | 未列为必填 | 是否是模板，0:不是 1是 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "config": {
      "type": "string",
      "description": "配置，json"
    },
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
    "dimens": {
      "type": "string"
    },
    "filterCode": {
      "type": "string",
      "description": "过滤器编码"
    },
    "filterId": {
      "type": "integer",
      "format": "int64",
      "description": "filterId"
    },
    "filterName": {
      "type": "string",
      "description": "过滤器名称"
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
    "isLock": {
      "type": "integer",
      "format": "int32",
      "description": "是否锁定"
    },
    "isRealTime": {
      "type": "integer",
      "format": "int32",
      "description": "是否实时数据过滤器 0非 1 是"
    },
    "isTemplate": {
      "type": "integer",
      "format": "int32",
      "description": "是否是模板，0:不是 1是"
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
  "title": "DvFilter"
}
```

<a id="schema-bf6b757fa8f6"></a>
## DvFilterItem

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `allOption` | `{"type":"integer","format":"int32","description":"是否添加全部选项 0 否 1 是"}` | 未列为必填 | 是否添加全部选项 0 否 1 是 |
| `complexDatas` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `config` | `{"type":"string","description":"配置，json"}` | 未列为必填 | 配置，json |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `dateType` | `{"type":"integer","format":"int32","description":"日期选择类型 "}` | 未列为必填 | 日期选择类型  |
| `dateTypeModel` | `{"type":"integer","format":"int32","description":"日期选择模式，0 单项；1 多项； 2 截止；3 起始；"}` | 未列为必填 | 日期选择模式，0 单项；1 多项； 2 截止；3 起始； |
| `dayEndDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dayRangeDate` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `dayStartDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `defaultValue` | `{"type":"string","description":"默认值"}` | 未列为必填 | 默认值 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimKey` | `{"type":"string","description":"维度key"}` | 未列为必填 | 维度key |
| `dimName` | `{"type":"string","description":"维度名称"}` | 未列为必填 | 维度名称 |
| `dimSource` | `{"type":"string","description":"维度来源，dict:字典 customize:自定义"}` | 未列为必填 | 维度来源，dict:字典 customize:自定义 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `filterCode` | `{"type":"string","description":"过滤器编码"}` | 未列为必填 | 过滤器编码 |
| `filterFunction` | `{"type":"string","description":"过滤器函数"}` | 未列为必填 | 过滤器函数 |
| `filterItemCode` | `{"type":"string","description":"过滤器项CODE"}` | 未列为必填 | 过滤器项CODE |
| `filterItemId` | `{"type":"integer","format":"int64","description":"filterItemId"}` | 未列为必填 | filterItemId |
| `filterItemName` | `{"type":"string","description":"过滤项名称"}` | 未列为必填 | 过滤项名称 |
| `filterItemType` | `{"type":"string","description":"过滤项类型"}` | 未列为必填 | 过滤项类型 |
| `halfyearEndDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `halfyearRangeDate` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `halfyearStartDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modelCode` | `{"type":"string","description":"模型编码"}` | 未列为必填 | 模型编码 |
| `modelName` | `{"type":"string","description":"模型名称"}` | 未列为必填 | 模型名称 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `monthRangeDate` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `parentItemCode` | `{"type":"string","description":"父级过滤项编码"}` | 未列为必填 | 父级过滤项编码 |
| `quarterEndDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `quarterRangeDate` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `quarterStartDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `timeOffset` | `{"type":"integer","format":"int32","description":"选择年时偏移量单位为年，选季度时偏移量单位为季度，同理月和日"}` | 未列为必填 | 选择年时偏移量单位为年，选季度时偏移量单位为季度，同理月和日 |
| `timeOffsetEnd` | `{"type":"integer","format":"int32","description":"选择年时偏移量单位为年，选季度时偏移量单位为季度，同理月和日"}` | 未列为必填 | 选择年时偏移量单位为年，选季度时偏移量单位为季度，同理月和日 |
| `timeTypeOffset` | `{"type":"integer","format":"int32","description":"偏移量单位默认和偏移单位一致"}` | 未列为必填 | 偏移量单位默认和偏移单位一致 |
| `timeTypes` | `{"type":"string","description":"时间选择类型列表，多个标识用,隔开"}` | 未列为必填 | 时间选择类型列表，多个标识用,隔开 |
| `weekEndDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `weekRangeDate` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `weekStartDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `yearEndDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `yearRangeDate` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `yearStartDate` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "allOption": {
      "type": "integer",
      "format": "int32",
      "description": "是否添加全部选项 0 否 1 是"
    },
    "complexDatas": {
      "type": "object"
    },
    "config": {
      "type": "string",
      "description": "配置，json"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "data": {
      "type": "object"
    },
    "dateType": {
      "type": "integer",
      "format": "int32",
      "description": "日期选择类型 "
    },
    "dateTypeModel": {
      "type": "integer",
      "format": "int32",
      "description": "日期选择模式，0 单项；1 多项； 2 截止；3 起始；"
    },
    "dayEndDate": {
      "type": "string"
    },
    "dayRangeDate": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "dayStartDate": {
      "type": "string"
    },
    "defaultValue": {
      "type": "string",
      "description": "默认值"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dimKey": {
      "type": "string",
      "description": "维度key"
    },
    "dimName": {
      "type": "string",
      "description": "维度名称"
    },
    "dimSource": {
      "type": "string",
      "description": "维度来源，dict:字典 customize:自定义"
    },
    "endDate": {
      "type": "string"
    },
    "filterCode": {
      "type": "string",
      "description": "过滤器编码"
    },
    "filterFunction": {
      "type": "string",
      "description": "过滤器函数"
    },
    "filterItemCode": {
      "type": "string",
      "description": "过滤器项CODE"
    },
    "filterItemId": {
      "type": "integer",
      "format": "int64",
      "description": "filterItemId"
    },
    "filterItemName": {
      "type": "string",
      "description": "过滤项名称"
    },
    "filterItemType": {
      "type": "string",
      "description": "过滤项类型"
    },
    "halfyearEndDate": {
      "type": "string"
    },
    "halfyearRangeDate": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "halfyearStartDate": {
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
    "map": {
      "type": "object"
    },
    "modelCode": {
      "type": "string",
      "description": "模型编码"
    },
    "modelName": {
      "type": "string",
      "description": "模型名称"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "monthRangeDate": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "parentItemCode": {
      "type": "string",
      "description": "父级过滤项编码"
    },
    "quarterEndDate": {
      "type": "string"
    },
    "quarterRangeDate": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "quarterStartDate": {
      "type": "string"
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
    "startDate": {
      "type": "string"
    },
    "timeOffset": {
      "type": "integer",
      "format": "int32",
      "description": "选择年时偏移量单位为年，选季度时偏移量单位为季度，同理月和日"
    },
    "timeOffsetEnd": {
      "type": "integer",
      "format": "int32",
      "description": "选择年时偏移量单位为年，选季度时偏移量单位为季度，同理月和日"
    },
    "timeTypeOffset": {
      "type": "integer",
      "format": "int32",
      "description": "偏移量单位默认和偏移单位一致"
    },
    "timeTypes": {
      "type": "string",
      "description": "时间选择类型列表，多个标识用,隔开"
    },
    "weekEndDate": {
      "type": "string"
    },
    "weekRangeDate": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "weekStartDate": {
      "type": "string"
    },
    "yearEndDate": {
      "type": "string"
    },
    "yearRangeDate": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "yearStartDate": {
      "type": "string"
    }
  },
  "title": "DvFilterItem"
}
```

<a id="schema-ff694331b12f"></a>
## DvGraphsCategory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryCode` | `{"type":"string","description":"CATEGORY_CODE"}` | 未列为必填 | CATEGORY_CODE |
| `categoryId` | `{"type":"integer","format":"int64","description":"ID"}` | 未列为必填 | ID |
| `categoryName` | `{"type":"string","description":"图形分类名称"}` | 未列为必填 | 图形分类名称 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hasChildren` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `icon` | `{"type":"string","description":"图标"}` | 未列为必填 | 图标 |
| `iconPath` | `{"type":"string","description":"图标地址"}` | 未列为必填 | 图标地址 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `parentId` | `{"type":"integer","format":"int64","description":"父类id"}` | 未列为必填 | 父类id |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `typeSettingMode` | `{"type":"string","description":"TYPESETTING_MODE"}` | 未列为必填 | TYPESETTING_MODE |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryCode": {
      "type": "string",
      "description": "CATEGORY_CODE"
    },
    "categoryId": {
      "type": "integer",
      "format": "int64",
      "description": "ID"
    },
    "categoryName": {
      "type": "string",
      "description": "图形分类名称"
    },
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
    "hasChildren": {
      "type": "boolean"
    },
    "icon": {
      "type": "string",
      "description": "图标"
    },
    "iconPath": {
      "type": "string",
      "description": "图标地址"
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
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父类id"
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
    "typeSettingMode": {
      "type": "string",
      "description": "TYPESETTING_MODE"
    }
  },
  "title": "DvGraphsCategory"
}
```

<a id="schema-847670721f70"></a>
## DvGraphsChart

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryCode` | `{"type":"string","description":"组件分类code，组合组件：type_grouping"}` | 未列为必填 | 组件分类code，组合组件：type_grouping |
| `categoryId` | `{"type":"integer","format":"int64","description":"分类代码"}` | 未列为必填 | 分类代码 |
| `chartCategory` | `{"type":"string","description":"组件分类 卡片类 echart类 自定义类"}` | 未列为必填 | 组件分类 卡片类 echart类 自定义类 |
| `chartCode` | `{"type":"string","description":"图表保存的代码"}` | 未列为必填 | 图表保存的代码 |
| `chartId` | `{"type":"integer","format":"int64","description":"组件ID"}` | 未列为必填 | 组件ID |
| `chartName` | `{"type":"string","description":"组件名称"}` | 未列为必填 | 组件名称 |
| `chartOwner` | `{"type":"integer","format":"int64","description":"组件拥有者"}` | 未列为必填 | 组件拥有者 |
| `chartOwnerType` | `{"type":"integer","format":"int32","description":"组件归属类型 1、公共组件 2、个人所有"}` | 未列为必填 | 组件归属类型 1、公共组件 2、个人所有 |
| `chartType` | `{"type":"integer","format":"int32","description":"组件类型 1、原子组件 2、组合组件 3、CODE组件"}` | 未列为必填 | 组件类型 1、原子组件 2、组合组件 3、CODE组件 |
| `chartVersion` | `{"type":"integer","format":"int32","description":"组件的版本 递增的方式"}` | 未列为必填 | 组件的版本 递增的方式 |
| `comCode` | `{"type":"string","description":"组件映射的code"}` | 未列为必填 | 组件映射的code |
| `compilerCode` | `{"type":"string","description":"编译后的代码"}` | 未列为必填 | 编译后的代码 |
| `config` | `{"type":"string","description":"组件配置，json"}` | 未列为必填 | 组件配置，json |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `iconPath` | `{"type":"string","description":"图标地址"}` | 未列为必填 | 图标地址 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isEnableComb` | `{"type":"integer","format":"int32","description":"是否可以参与组合"}` | 未列为必填 | 是否可以参与组合 |
| `isEnableDrillDown` | `{"type":"integer","format":"int32","description":"是否开启下钻"}` | 未列为必填 | 是否开启下钻 |
| `isEnableTheme` | `{"type":"integer","format":"int32","description":"是否开启皮肤包"}` | 未列为必填 | 是否开启皮肤包 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `renderType` | `{"type":"string","description":"所属渲染类型"}` | 未列为必填 | 所属渲染类型 |
| `renderTypes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryCode": {
      "type": "string",
      "description": "组件分类code，组合组件：type_grouping"
    },
    "categoryId": {
      "type": "integer",
      "format": "int64",
      "description": "分类代码"
    },
    "chartCategory": {
      "type": "string",
      "description": "组件分类 卡片类 echart类 自定义类"
    },
    "chartCode": {
      "type": "string",
      "description": "图表保存的代码"
    },
    "chartId": {
      "type": "integer",
      "format": "int64",
      "description": "组件ID"
    },
    "chartName": {
      "type": "string",
      "description": "组件名称"
    },
    "chartOwner": {
      "type": "integer",
      "format": "int64",
      "description": "组件拥有者"
    },
    "chartOwnerType": {
      "type": "integer",
      "format": "int32",
      "description": "组件归属类型 1、公共组件 2、个人所有"
    },
    "chartType": {
      "type": "integer",
      "format": "int32",
      "description": "组件类型 1、原子组件 2、组合组件 3、CODE组件"
    },
    "chartVersion": {
      "type": "integer",
      "format": "int32",
      "description": "组件的版本 递增的方式"
    },
    "comCode": {
      "type": "string",
      "description": "组件映射的code"
    },
    "compilerCode": {
      "type": "string",
      "description": "编译后的代码"
    },
    "config": {
      "type": "string",
      "description": "组件配置，json"
    },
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
    "iconPath": {
      "type": "string",
      "description": "图标地址"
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
    "isEnableComb": {
      "type": "integer",
      "format": "int32",
      "description": "是否可以参与组合"
    },
    "isEnableDrillDown": {
      "type": "integer",
      "format": "int32",
      "description": "是否开启下钻"
    },
    "isEnableTheme": {
      "type": "integer",
      "format": "int32",
      "description": "是否开启皮肤包"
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
    "renderType": {
      "type": "string",
      "description": "所属渲染类型"
    },
    "renderTypes": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "DvGraphsChart"
}
```

<a id="schema-308a0397e00f"></a>
## DvGraphsChartCodeHistory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chartCode` | `{"type":"string","description":"图表保存的代码"}` | 未列为必填 | 图表保存的代码 |
| `chartId` | `{"type":"integer","format":"int64","description":"图表ID"}` | 未列为必填 | 图表ID |
| `chartName` | `{"type":"string","description":"组件名称"}` | 未列为必填 | 组件名称 |
| `chartVersion` | `{"type":"integer","format":"int32","description":"组件的版本"}` | 未列为必填 | 组件的版本 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `historyId` | `{"type":"integer","format":"int64","description":"CODEID"}` | 未列为必填 | CODEID |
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
    "chartCode": {
      "type": "string",
      "description": "图表保存的代码"
    },
    "chartId": {
      "type": "integer",
      "format": "int64",
      "description": "图表ID"
    },
    "chartName": {
      "type": "string",
      "description": "组件名称"
    },
    "chartVersion": {
      "type": "integer",
      "format": "int32",
      "description": "组件的版本"
    },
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
    "historyId": {
      "type": "integer",
      "format": "int64",
      "description": "CODEID"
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
  "title": "DvGraphsChartCodeHistory"
}
```

<a id="schema-399e598fdd76"></a>
## DvGraphsChartConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chartConfig` | `{"type":"string","description":"配置信息"}` | 未列为必填 | 配置信息 |
| `chartId` | `{"type":"integer","format":"int64","description":"关联组件ID"}` | 未列为必填 | 关联组件ID |
| `configId` | `{"type":"integer","format":"int64","description":"ID"}` | 未列为必填 | ID |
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
    "chartConfig": {
      "type": "string",
      "description": "配置信息"
    },
    "chartId": {
      "type": "integer",
      "format": "int64",
      "description": "关联组件ID"
    },
    "configId": {
      "type": "integer",
      "format": "int64",
      "description": "ID"
    },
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
  "title": "DvGraphsChartConfig"
}
```

<a id="schema-76edd7e3800e"></a>
## DvMap

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `mapConfig` | `{"type":"string","description":"地图配置"}` | 未列为必填 | 地图配置 |
| `mapId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `mapImage` | `{"type":"string","description":"地图底图"}` | 未列为必填 | 地图底图 |
| `mapName` | `{"type":"string","description":"过滤器名称"}` | 未列为必填 | 过滤器名称 |
| `mapType` | `{"type":"integer","format":"int32","description":"地图类型"}` | 未列为必填 | 地图类型 |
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
    "mapConfig": {
      "type": "string",
      "description": "地图配置"
    },
    "mapId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "mapImage": {
      "type": "string",
      "description": "地图底图"
    },
    "mapName": {
      "type": "string",
      "description": "过滤器名称"
    },
    "mapType": {
      "type": "integer",
      "format": "int32",
      "description": "地图类型"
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
  "title": "DvMap"
}
```

<a id="schema-7fa7f5f98b0a"></a>
## DvPageConfigSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `moduleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `moduleConfig` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `moduleName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `moduleType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `renderType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "moduleCode": {
      "type": "string"
    },
    "moduleConfig": {
      "type": "string"
    },
    "moduleName": {
      "type": "string"
    },
    "moduleType": {
      "type": "integer",
      "format": "int32"
    },
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "remark": {
      "type": "string"
    },
    "renderType": {
      "type": "integer",
      "format": "int32"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "DvPageConfigSaveReq"
}
```

<a id="schema-87f631e6f894"></a>
## DvPageConfigSortReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `ids` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `renderType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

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
    "parentId": {
      "type": "integer",
      "format": "int64"
    },
    "renderType": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "DvPageConfigSortReq"
}
```

<a id="schema-fa60f29d70b6"></a>
## DvPageConfigStatusReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "DvPageConfigStatusReq"
}
```

<a id="schema-c91eaa0bb5fd"></a>
## DvProcedureItemVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chartType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataList` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "chartType": {
      "type": "string"
    },
    "code": {
      "type": "string"
    },
    "dataList": {
      "type": "string"
    }
  },
  "title": "DvProcedureItemVo"
}
```

<a id="schema-ba44b899c195"></a>
## DvReport

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `changeTime` | `{"type":"integer","format":"int32","description":"切换时间"}` | 未列为必填 | 切换时间 |
| `changeType` | `{"type":"integer","format":"int32","description":"0 手动切换 1自动切换"}` | 未列为必填 | 0 手动切换 1自动切换 |
| `component` | `{"type":"string","description":"前台vueRouter"}` | 未列为必填 | 前台vueRouter |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deviceContr` | `{"type":"integer","format":"int32","description":"是否发布，0:控制;1不控制"}` | 未列为必填 | 是否发布，0:控制;1不控制 |
| `filterType` | `{"type":"integer","format":"int32","description":"查询条件类型"}` | 未列为必填 | 查询条件类型 |
| `hasChildren` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `icon` | `{"type":"string","description":"图标"}` | 未列为必填 | 图标 |
| `indicatorTemplateNo` | `{"type":"integer","format":"int32","description":"指标详情模版序号，0:非模版"}` | 未列为必填 | 指标详情模版序号，0:非模版 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isMobileHome` | `{"type":"integer","format":"int32","description":"是否是移动端首页，0:不是 1是"}` | 未列为必填 | 是否是移动端首页，0:不是 1是 |
| `isPublic` | `{"type":"integer","format":"int32","description":"是否公开，0:公开;1不公开"}` | 未列为必填 | 是否公开，0:公开;1不公开 |
| `isPublish` | `{"type":"integer","format":"int32","description":"是否发布，0:未发布;1已发布"}` | 未列为必填 | 是否发布，0:未发布;1已发布 |
| `isTemplate` | `{"type":"integer","format":"int32","description":"是否是模板，0:不是 1是"}` | 未列为必填 | 是否是模板，0:不是 1是 |
| `linkFilterId` | `{"type":"integer","format":"int64","description":"关联查询条件"}` | 未列为必填 | 关联查询条件 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `parentId` | `{"type":"integer","format":"int64","description":"父菜单"}` | 未列为必填 | 父菜单 |
| `refreshTime` | `{"type":"integer","format":"int32","description":"刷新时间"}` | 未列为必填 | 刷新时间 |
| `refreshType` | `{"type":"integer","format":"int32","description":"0手动刷新 1自动刷新"}` | 未列为必填 | 0手动刷新 1自动刷新 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `renderType` | `{"type":"integer","format":"int32","description":"终端类型，1:pc  2:移动端 3:大屏端"}` | 未列为必填 | 终端类型，1:pc  2:移动端 3:大屏端 |
| `reportId` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `reportName` | `{"type":"string","description":"菜单/报表名称"}` | 未列为必填 | 菜单/报表名称 |
| `reportSubname` | `{"type":"string","description":"副标题"}` | 未列为必填 | 副标题 |
| `reportType` | `{"type":"string","description":"菜单类型（M目录 C报表 F按钮）"}` | 未列为必填 | 菜单类型（M目录 C报表 F按钮） |
| `screenIds` | `{"type":"string","description":"关联分屏IDS"}` | 未列为必填 | 关联分屏IDS |
| `screenNames` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `templateId` | `{"type":"string","description":"模板ID，创建时选择的模板id，为空则空白模板"}` | 未列为必填 | 模板ID，创建时选择的模板id，为空则空白模板 |
| `timeOffset` | `{"type":"string","description":"时间偏移量"}` | 未列为必填 | 时间偏移量 |
| `url` | `{"type":"string","description":"外链地址"}` | 未列为必填 | 外链地址 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "changeTime": {
      "type": "integer",
      "format": "int32",
      "description": "切换时间"
    },
    "changeType": {
      "type": "integer",
      "format": "int32",
      "description": "0 手动切换 1自动切换"
    },
    "component": {
      "type": "string",
      "description": "前台vueRouter"
    },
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
    "deviceContr": {
      "type": "integer",
      "format": "int32",
      "description": "是否发布，0:控制;1不控制"
    },
    "filterType": {
      "type": "integer",
      "format": "int32",
      "description": "查询条件类型"
    },
    "hasChildren": {
      "type": "boolean"
    },
    "icon": {
      "type": "string",
      "description": "图标"
    },
    "indicatorTemplateNo": {
      "type": "integer",
      "format": "int32",
      "description": "指标详情模版序号，0:非模版"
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
    "isMobileHome": {
      "type": "integer",
      "format": "int32",
      "description": "是否是移动端首页，0:不是 1是"
    },
    "isPublic": {
      "type": "integer",
      "format": "int32",
      "description": "是否公开，0:公开;1不公开"
    },
    "isPublish": {
      "type": "integer",
      "format": "int32",
      "description": "是否发布，0:未发布;1已发布"
    },
    "isTemplate": {
      "type": "integer",
      "format": "int32",
      "description": "是否是模板，0:不是 1是"
    },
    "linkFilterId": {
      "type": "integer",
      "format": "int64",
      "description": "关联查询条件"
    },
    "map": {
      "type": "object"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父菜单"
    },
    "refreshTime": {
      "type": "integer",
      "format": "int32",
      "description": "刷新时间"
    },
    "refreshType": {
      "type": "integer",
      "format": "int32",
      "description": "0手动刷新 1自动刷新"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "renderType": {
      "type": "integer",
      "format": "int32",
      "description": "终端类型，1:pc  2:移动端 3:大屏端"
    },
    "reportId": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "reportName": {
      "type": "string",
      "description": "菜单/报表名称"
    },
    "reportSubname": {
      "type": "string",
      "description": "副标题"
    },
    "reportType": {
      "type": "string",
      "description": "菜单类型（M目录 C报表 F按钮）"
    },
    "screenIds": {
      "type": "string",
      "description": "关联分屏IDS"
    },
    "screenNames": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "templateId": {
      "type": "string",
      "description": "模板ID，创建时选择的模板id，为空则空白模板"
    },
    "timeOffset": {
      "type": "string",
      "description": "时间偏移量"
    },
    "url": {
      "type": "string",
      "description": "外链地址"
    }
  },
  "title": "DvReport"
}
```

<a id="schema-3e71316a14f6"></a>
## DvScreen

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryId` | `{"type":"integer","format":"int64","description":"分类ID"}` | 未列为必填 | 分类ID |
| `config` | `{"type":"string","description":"屏幕配置，json"}` | 未列为必填 | 屏幕配置，json |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isMobileHome` | `{"type":"integer","format":"int32","description":"是否移动端首页，0:是 1不是"}` | 未列为必填 | 是否移动端首页，0:是 1不是 |
| `isPublic` | `{"type":"integer","format":"int32","description":"是否公开，0:公开;1不公开"}` | 未列为必填 | 是否公开，0:公开;1不公开 |
| `isPublish` | `{"type":"integer","format":"int32","description":"是否发布，0:未发布;1已发布"}` | 未列为必填 | 是否发布，0:未发布;1已发布 |
| `isTemplate` | `{"type":"integer","format":"int32","description":"是否是模板，0:不是 1是"}` | 未列为必填 | 是否是模板，0:不是 1是 |
| `linkReportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `renderType` | `{"type":"integer","format":"int32","description":"终端类型，1:pc  2:移动端 3:大屏端"}` | 未列为必填 | 终端类型，1:pc  2:移动端 3:大屏端 |
| `resourceId` | `{"type":"string","description":"资源标识"}` | 未列为必填 | 资源标识 |
| `screenId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `screenName` | `{"type":"string","description":"名称"}` | 未列为必填 | 名称 |
| `screenshot` | `{"type":"string","description":"封面图片"}` | 未列为必填 | 封面图片 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateBy` | `{"type":"string","description":"更新人"}` | 未列为必填 | 更新人 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryId": {
      "type": "integer",
      "format": "int64",
      "description": "分类ID"
    },
    "config": {
      "type": "string",
      "description": "屏幕配置，json"
    },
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
    "isMobileHome": {
      "type": "integer",
      "format": "int32",
      "description": "是否移动端首页，0:是 1不是"
    },
    "isPublic": {
      "type": "integer",
      "format": "int32",
      "description": "是否公开，0:公开;1不公开"
    },
    "isPublish": {
      "type": "integer",
      "format": "int32",
      "description": "是否发布，0:未发布;1已发布"
    },
    "isTemplate": {
      "type": "integer",
      "format": "int32",
      "description": "是否是模板，0:不是 1是"
    },
    "linkReportId": {
      "type": "integer",
      "format": "int64"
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
    "renderType": {
      "type": "integer",
      "format": "int32",
      "description": "终端类型，1:pc  2:移动端 3:大屏端"
    },
    "resourceId": {
      "type": "string",
      "description": "资源标识"
    },
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "screenName": {
      "type": "string",
      "description": "名称"
    },
    "screenshot": {
      "type": "string",
      "description": "封面图片"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateBy": {
      "type": "string",
      "description": "更新人"
    }
  },
  "title": "DvScreen"
}
```

<a id="schema-b95f1b431d90"></a>
## DvScreenCategory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `categoryId` | `{"type":"integer","format":"int64","description":"分类ID"}` | 未列为必填 | 分类ID |
| `categoryName` | `{"type":"string","description":"分类名称"}` | 未列为必填 | 分类名称 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `renderType` | `{"type":"integer","format":"int32","description":"终端类型，1:pc  2:移动端 3:大屏端"}` | 未列为必填 | 终端类型，1:pc  2:移动端 3:大屏端 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "categoryId": {
      "type": "integer",
      "format": "int64",
      "description": "分类ID"
    },
    "categoryName": {
      "type": "string",
      "description": "分类名称"
    },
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
    "renderType": {
      "type": "integer",
      "format": "int32",
      "description": "终端类型，1:pc  2:移动端 3:大屏端"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "DvScreenCategory"
}
```

<a id="schema-f3d8cd4b11bf"></a>
## DvScreenFilter

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `filterCode` | `{"type":"string","description":"具体的代码"}` | 未列为必填 | 具体的代码 |
| `filterId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `filterName` | `{"type":"string","description":"过滤器名称"}` | 未列为必填 | 过滤器名称 |
| `filterType` | `{"type":"integer","format":"int32","description":"1、全局 2、某个屏私用"}` | 未列为必填 | 1、全局 2、某个屏私用 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `linkScreenId` | `{"type":"integer","format":"int64","description":"如果私用，关联屏ID"}` | 未列为必填 | 如果私用，关联屏ID |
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
    "filterCode": {
      "type": "string",
      "description": "具体的代码"
    },
    "filterId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "filterName": {
      "type": "string",
      "description": "过滤器名称"
    },
    "filterType": {
      "type": "integer",
      "format": "int32",
      "description": "1、全局 2、某个屏私用"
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
    "linkScreenId": {
      "type": "integer",
      "format": "int64",
      "description": "如果私用，关联屏ID"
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
  "title": "DvScreenFilter"
}
```

<a id="schema-575a14feefbc"></a>
## DvScreenHistoryVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `historyId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `operateType` | `{"type":"string","description":"操作类型：SAVE-保存，APPLY-应用"}` | 未列为必填 | 操作类型：SAVE-保存，APPLY-应用 |
| `operator` | `{"type":"string","description":"操作人"}` | 未列为必填 | 操作人 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `renderType` | `{"type":"integer","format":"int32","description":"终端类型，1:pc  2:移动端 3:大屏端"}` | 未列为必填 | 终端类型，1:pc  2:移动端 3:大屏端 |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `screenName` | `{"type":"string","description":"名称"}` | 未列为必填 | 名称 |
| `screenshot` | `{"type":"string","description":"封面图片"}` | 未列为必填 | 封面图片 |
| `version` | `{"type":"integer","format":"int32","description":"版本号"}` | 未列为必填 | 版本号 |
| `versionTime` | `{"type":"string","format":"date-time","description":"版本时间"}` | 未列为必填 | 版本时间 |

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
    "historyId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "operateType": {
      "type": "string",
      "description": "操作类型：SAVE-保存，APPLY-应用"
    },
    "operator": {
      "type": "string",
      "description": "操作人"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "renderType": {
      "type": "integer",
      "format": "int32",
      "description": "终端类型，1:pc  2:移动端 3:大屏端"
    },
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "画布ID"
    },
    "screenName": {
      "type": "string",
      "description": "名称"
    },
    "screenshot": {
      "type": "string",
      "description": "封面图片"
    },
    "version": {
      "type": "integer",
      "format": "int32",
      "description": "版本号"
    },
    "versionTime": {
      "type": "string",
      "format": "date-time",
      "description": "版本时间"
    }
  },
  "title": "DvScreenHistoryVo"
}
```

<a id="schema-a089cc995770"></a>
## DvScreenSaveDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dvScreen` | `{"originalRef":"DvScreen","$ref":"#/definitions/DvScreen"}`<br>模型：[DvScreen](../models/D.md#schema-3e71316a14f6) | 未列为必填 | 未声明 |
| `filterConfig` | `{"originalRef":"DvFilter","$ref":"#/definitions/DvFilter"}`<br>模型：[DvFilter](../models/D.md#schema-ef0db16581d2) | 未列为必填 | 未声明 |
| `filterItemConfig` | `{"type":"array","items":{"originalRef":"DvFilterItem","$ref":"#/definitions/DvFilterItem"}}`<br>模型：[DvFilterItem](../models/D.md#schema-bf6b757fa8f6) | 未列为必填 | 未声明 |
| `reportId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dvScreen": {
      "originalRef": "DvScreen",
      "$ref": "#/definitions/DvScreen"
    },
    "filterConfig": {
      "originalRef": "DvFilter",
      "$ref": "#/definitions/DvFilter"
    },
    "filterItemConfig": {
      "type": "array",
      "items": {
        "originalRef": "DvFilterItem",
        "$ref": "#/definitions/DvFilterItem"
      }
    },
    "reportId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "DvScreenSaveDto"
}
```

<a id="schema-a8163d0f4a33"></a>
## DvTheme

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `colors` | `{"type":"string","description":"颜色"}` | 未列为必填 | 颜色 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `gradientColors` | `{"type":"string","description":"渐变色"}` | 未列为必填 | 渐变色 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `renderType` | `{"type":"integer","format":"int32","description":"终端类型，1:pc  2:移动端 3:大屏端"}` | 未列为必填 | 终端类型，1:pc  2:移动端 3:大屏端 |
| `screenId` | `{"type":"integer","format":"int64","description":"关联屏ID"}` | 未列为必填 | 关联屏ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `themeId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `themeName` | `{"type":"string","description":"主题名称"}` | 未列为必填 | 主题名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "colors": {
      "type": "string",
      "description": "颜色"
    },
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
    "gradientColors": {
      "type": "string",
      "description": "渐变色"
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
    "renderType": {
      "type": "integer",
      "format": "int32",
      "description": "终端类型，1:pc  2:移动端 3:大屏端"
    },
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "关联屏ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "themeId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "themeName": {
      "type": "string",
      "description": "主题名称"
    }
  },
  "title": "DvTheme"
}
```

<a id="schema-d56c128aa9ae"></a>
## DveCallReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `changeTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `content` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "changeTime": {
      "type": "string"
    },
    "content": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    }
  },
  "title": "DveCallReq"
}
```
