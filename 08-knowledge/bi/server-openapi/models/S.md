# Schema 模型：S

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-26a6e760bd00"></a>
## SaveIndicatorSeqNoReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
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
    "seqNo": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SaveIndicatorSeqNoReq"
}
```

<a id="schema-fe0792784faf"></a>
## SavePermissionIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `indicatorList` | `{"type":"array","items":{"originalRef":"IndicatorReq","$ref":"#/definitions/IndicatorReq"}}`<br>模型：[IndicatorReq](../models/I.md#schema-ba2345692007) | 未列为必填 | 未声明 |
| `menuId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `roleId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "indicatorList": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorReq",
        "$ref": "#/definitions/IndicatorReq"
      }
    },
    "menuId": {
      "type": "string"
    },
    "menuName": {
      "type": "string"
    },
    "roleId": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SavePermissionIndicatorReq"
}
```

<a id="schema-e5ff86e227b1"></a>
## ScopeCndExp

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rules` | `{"type":"array","items":{"originalRef":"Rules","$ref":"#/definitions/Rules"}}`<br>模型：[Rules](../models/R.md#schema-bb11a8e3f871) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "rules": {
      "type": "array",
      "items": {
        "originalRef": "Rules",
        "$ref": "#/definitions/Rules"
      }
    }
  },
  "title": "ScopeCndExp"
}
```

<a id="schema-2e1874bee286"></a>
## ScopeCndExp_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `rules` | `{"type":"array","items":{"originalRef":"Rules_1","$ref":"#/definitions/Rules_1"}}`<br>模型：[Rules_1](../models/R.md#schema-f3d8e559649a) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string"
    },
    "rules": {
      "type": "array",
      "items": {
        "originalRef": "Rules_1",
        "$ref": "#/definitions/Rules_1"
      }
    }
  },
  "title": "ScopeCndExp_1"
}
```

<a id="schema-610262ea982e"></a>
## SqlModelDataReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `maxCount` | `{"type":"integer","format":"int32","description":"最大请求数，最大20000"}` | 未列为必填 | 最大请求数，最大20000 |
| `modelId` | `{"type":"integer","format":"int64","description":"模型id"}` | 未列为必填 | 模型id |
| `page` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `pageNum` | `{"type":"integer","format":"int32","description":"分页页码"}` | 未列为必填 | 分页页码 |
| `pageSize` | `{"type":"integer","format":"int32","description":"分页数量"}` | 未列为必填 | 分页数量 |
| `queryParams` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string","description":"关键字"}` | 未列为必填 | 关键字 |
| `type` | `{"type":"integer","format":"int32","description":"请求来源类型"}` | 未列为必填 | 请求来源类型 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "maxCount": {
      "type": "integer",
      "format": "int32",
      "description": "最大请求数，最大20000"
    },
    "modelId": {
      "type": "integer",
      "format": "int64",
      "description": "模型id"
    },
    "page": {
      "type": "boolean"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "description": "分页页码"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "description": "分页数量"
    },
    "queryParams": {
      "type": "object"
    },
    "searchKeyWord": {
      "type": "string",
      "description": "关键字"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "请求来源类型"
    }
  },
  "title": "SqlModelDataReq"
}
```

<a id="schema-80227fabcd92"></a>
## SqlModelReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `modelId` | `{"type":"integer","format":"int64","description":"模型id"}` | 未列为必填 | 模型id |
| `queryParams` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `searchKeyWord` | `{"type":"string","description":"关键字"}` | 未列为必填 | 关键字 |
| `type` | `{"type":"integer","format":"int32","description":"请求来源类型"}` | 未列为必填 | 请求来源类型 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "modelId": {
      "type": "integer",
      "format": "int64",
      "description": "模型id"
    },
    "queryParams": {
      "type": "object"
    },
    "searchKeyWord": {
      "type": "string",
      "description": "关键字"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "请求来源类型"
    }
  },
  "title": "SqlModelReq"
}
```

<a id="schema-bd14ec59dd3b"></a>
## SyncSqlFieldsReqDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `datasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sql` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "datasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "sql": {
      "type": "string"
    }
  },
  "title": "SyncSqlFieldsReqDto"
}
```

<a id="schema-8b3ea7e2ce34"></a>
## SysAuth

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalSoid` | `{"type":"string","description":"医院编码"}` | 未列为必填 | 医院编码 |
| `id` | `{"type":"integer","format":"int64","description":"ID"}` | 未列为必填 | ID |
| `indicatorFlag` | `{"type":"integer","format":"int32","description":"指标导入导出标志"}` | 未列为必填 | 指标导入导出标志 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `licenceCode` | `{"type":"string","description":"认证编码"}` | 未列为必填 | 认证编码 |
| `mac` | `{"type":"string","description":"mac地址"}` | 未列为必填 | mac地址 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `screenFlag` | `{"type":"integer","format":"int32","description":"画布导入导出标志"}` | 未列为必填 | 画布导入导出标志 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统编码"}` | 未列为必填 | 系统编码 |
| `yljgdm` | `{"type":"string","description":"医疗机构代码"}` | 未列为必填 | 医疗机构代码 |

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
    "hospitalSoid": {
      "type": "string",
      "description": "医院编码"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "ID"
    },
    "indicatorFlag": {
      "type": "integer",
      "format": "int32",
      "description": "指标导入导出标志"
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
    "licenceCode": {
      "type": "string",
      "description": "认证编码"
    },
    "mac": {
      "type": "string",
      "description": "mac地址"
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
    "screenFlag": {
      "type": "integer",
      "format": "int32",
      "description": "画布导入导出标志"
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
    "yljgdm": {
      "type": "string",
      "description": "医疗机构代码"
    }
  },
  "title": "SysAuth"
}
```

<a id="schema-e8e113e17543"></a>
## SysBdReportConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberDescription` | `{"type":"string","description":"口径说明"}` | 未列为必填 | 口径说明 |
| `children` | `{"type":"array","items":{"originalRef":"SysBdReportConfig","$ref":"#/definitions/SysBdReportConfig"}}`<br>模型：[SysBdReportConfig](../models/S.md#schema-e8e113e17543) | 未列为必填 | 未声明 |
| `componentPath` | `{"type":"string","description":"组件路径"}` | 未列为必填 | 组件路径 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `firstProposeTime` | `{"type":"string","format":"date-time","description":"首次口径提出时间"}` | 未列为必填 | 首次口径提出时间 |
| `firstProposeUserCode` | `{"type":"string","description":"首次口径提出人工号"}` | 未列为必填 | 首次口径提出人工号 |
| `firstProposeUserName` | `{"type":"string","description":"首次口径提出人"}` | 未列为必填 | 首次口径提出人 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isLeaf` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPurpose` | `{"type":"string","description":"用途"}` | 未列为必填 | 用途 |
| `isShowStatus` | `{"type":"integer","format":"int32","description":"显示状态（1正常 2停用）"}` | 未列为必填 | 显示状态（1正常 2停用） |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuId` | `{"type":"string","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `menuName` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `parentId` | `{"type":"string","description":"父菜单ID"}` | 未列为必填 | 父菜单ID |
| `parentName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `proposeTime` | `{"type":"string","format":"date-time","description":"提出时间"}` | 未列为必填 | 提出时间 |
| `proposeUserCode` | `{"type":"string","description":"口径变更提出人工号"}` | 未列为必填 | 口径变更提出人工号 |
| `proposeUserName` | `{"type":"string","description":"口径变更提出人"}` | 未列为必填 | 口径变更提出人 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportName` | `{"type":"string","description":"报表源文件名"}` | 未列为必填 | 报表源文件名 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `useUserName` | `{"type":"string","description":"最终使用人"}` | 未列为必填 | 最终使用人 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberDescription": {
      "type": "string",
      "description": "口径说明"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "SysBdReportConfig",
        "$ref": "#/definitions/SysBdReportConfig"
      }
    },
    "componentPath": {
      "type": "string",
      "description": "组件路径"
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
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "firstProposeTime": {
      "type": "string",
      "format": "date-time",
      "description": "首次口径提出时间"
    },
    "firstProposeUserCode": {
      "type": "string",
      "description": "首次口径提出人工号"
    },
    "firstProposeUserName": {
      "type": "string",
      "description": "首次口径提出人"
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
    "isLeaf": {
      "type": "integer",
      "format": "int32"
    },
    "isPurpose": {
      "type": "string",
      "description": "用途"
    },
    "isShowStatus": {
      "type": "integer",
      "format": "int32",
      "description": "显示状态（1正常 2停用）"
    },
    "map": {
      "type": "object"
    },
    "menuId": {
      "type": "string",
      "description": "菜单ID"
    },
    "menuName": {
      "type": "string",
      "description": "菜单名称"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "parentId": {
      "type": "string",
      "description": "父菜单ID"
    },
    "parentName": {
      "type": "string"
    },
    "proposeTime": {
      "type": "string",
      "format": "date-time",
      "description": "提出时间"
    },
    "proposeUserCode": {
      "type": "string",
      "description": "口径变更提出人工号"
    },
    "proposeUserName": {
      "type": "string",
      "description": "口径变更提出人"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportName": {
      "type": "string",
      "description": "报表源文件名"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "useUserName": {
      "type": "string",
      "description": "最终使用人"
    }
  },
  "title": "SysBdReportConfig"
}
```

<a id="schema-451ccae10074"></a>
## SysBdReportLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberDescription` | `{"type":"string","description":"口径说明"}` | 未列为必填 | 口径说明 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isPurpose` | `{"type":"string","description":"用途"}` | 未列为必填 | 用途 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuId` | `{"type":"string","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `proposeTime` | `{"type":"string","format":"date-time","description":"提出时间"}` | 未列为必填 | 提出时间 |
| `proposeUserCode` | `{"type":"string","description":"口径变更提出人工号"}` | 未列为必填 | 口径变更提出人工号 |
| `proposeUserName` | `{"type":"string","description":"口径变更提出人"}` | 未列为必填 | 口径变更提出人 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportName` | `{"type":"string","description":"报表源文件名"}` | 未列为必填 | 报表源文件名 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberDescription": {
      "type": "string",
      "description": "口径说明"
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
    "deletedAt": {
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
    "isPurpose": {
      "type": "string",
      "description": "用途"
    },
    "map": {
      "type": "object"
    },
    "menuId": {
      "type": "string",
      "description": "菜单ID"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "proposeTime": {
      "type": "string",
      "format": "date-time",
      "description": "提出时间"
    },
    "proposeUserCode": {
      "type": "string",
      "description": "口径变更提出人工号"
    },
    "proposeUserName": {
      "type": "string",
      "description": "口径变更提出人"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportName": {
      "type": "string",
      "description": "报表源文件名"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    }
  },
  "title": "SysBdReportLog"
}
```

<a id="schema-d1ae86bc4a01"></a>
## SysConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `configId` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `configKey` | `{"type":"string","description":"参数键名"}` | 未列为必填 | 参数键名 |
| `configName` | `{"type":"string","description":"参数名称"}` | 未列为必填 | 参数名称 |
| `configType` | `{"type":"integer","format":"int32","description":"参数类型"}` | 未列为必填 | 参数类型 |
| `configValue` | `{"type":"string","description":"参数键值"}` | 未列为必填 | 参数键值 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isHidden` | `{"type":"integer","format":"int32","description":"是否隐藏"}` | 未列为必填 | 是否隐藏 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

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
    "isHidden": {
      "type": "integer",
      "format": "int32",
      "description": "是否隐藏"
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
  "title": "SysConfig"
}
```

<a id="schema-7233ccc7d460"></a>
## SysConfigKeysDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `configKeys` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "configKeys": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "SysConfigKeysDto"
}
```

<a id="schema-72977adc6adc"></a>
## SysLanguageDictionary

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string","description":"多语字典key"}` | 未列为必填 | 多语字典key |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"状态（0确认，1待确认）"}` | 未列为必填 | 状态（0确认，1待确认） |
| `type` | `{"type":"string","description":"语言类型(zh_CN中文 、en_US英语、pt_PT葡萄牙语(葡萄牙)、zh_HK繁体)"}` | 未列为必填 | 语言类型(zh_CN中文 、en_US英语、pt_PT葡萄牙语(葡萄牙)、zh_HK繁体) |
| `value` | `{"type":"string","description":"多语值value"}` | 未列为必填 | 多语值value |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string",
      "description": "多语字典key"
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
      "description": "状态（0确认，1待确认）"
    },
    "type": {
      "type": "string",
      "description": "语言类型(zh_CN中文 、en_US英语、pt_PT葡萄牙语(葡萄牙)、zh_HK繁体)"
    },
    "value": {
      "type": "string",
      "description": "多语值value"
    }
  },
  "title": "SysLanguageDictionary"
}
```

<a id="schema-00dc3fe37018"></a>
## SysOperLogReqVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessType` | `{"type":"integer","format":"int32","description":"业务类型"}` | 未列为必填 | 业务类型 |
| `endTime` | `{"type":"string","description":"结束时间"}` | 未列为必填 | 结束时间 |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `limit` | `{"type":"integer","format":"int32","description":"记录数"}` | 未列为必填 | 记录数 |
| `loginName` | `{"type":"string","description":"登录姓名"}` | 未列为必填 | 登录姓名 |
| `operName` | `{"type":"string","description":"用户账号"}` | 未列为必填 | 用户账号 |
| `pathSymbol` | `{"type":"array","description":"路径标识（0:其他 1：资源路径（不带url），2：资源路径（带url））","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 路径标识（0:其他 1：资源路径（不带url），2：资源路径（带url）） |
| `startTime` | `{"type":"string","description":"开始时间"}` | 未列为必填 | 开始时间 |
| `title` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessType": {
      "type": "integer",
      "format": "int32",
      "description": "业务类型"
    },
    "endTime": {
      "type": "string",
      "description": "结束时间"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
    },
    "limit": {
      "type": "integer",
      "format": "int32",
      "description": "记录数"
    },
    "loginName": {
      "type": "string",
      "description": "登录姓名"
    },
    "operName": {
      "type": "string",
      "description": "用户账号"
    },
    "pathSymbol": {
      "type": "array",
      "description": "路径标识（0:其他 1：资源路径（不带url），2：资源路径（带url））",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "startTime": {
      "type": "string",
      "description": "开始时间"
    },
    "title": {
      "type": "string",
      "description": "菜单名称"
    }
  },
  "title": "SysOperLogReqVo"
}
```
