# Schema 模型：F

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-881c95eb44a1"></a>
## ForecastReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptKeys` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `month` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sceneId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deptKeys": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64"
    },
    "month": {
      "type": "string"
    },
    "sceneId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "ForecastReq"
}
```

<a id="schema-720f58fb1f93"></a>
## Formula

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dimYear` | `{"type":"string","format":"date"}` | 未列为必填 | 未声明 |
| `oper` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `rate` | `{"type":"number","format":"float"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dimYear": {
      "type": "string",
      "format": "date"
    },
    "oper": {
      "type": "integer",
      "format": "int32"
    },
    "rate": {
      "type": "number",
      "format": "float"
    }
  },
  "title": "Formula"
}
```

<a id="schema-6923b8b2b90d"></a>
## from配置信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicExtendId` | `{"type":"integer","format":"int64","description":"app_caliber_public_extend表的主键"}` | 未列为必填 | app_caliber_public_extend表的主键 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `caliberPublicName` | `{"type":"string","description":"公共口径名称"}` | 未列为必填 | 公共口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `fromTableName` | `{"type":"string","description":"关联表名"}` | 未列为必填 | 关联表名 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `joinType` | `{"type":"string","description":"连接类型(left join、join、right join)"}` | 未列为必填 | 连接类型(left join、join、right join) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `onContent` | `{"type":"string","description":"连接条件及过滤条件(a.ghrc=b.ghrc and a.is_del = 0)"}` | 未列为必填 | 连接条件及过滤条件(a.ghrc=b.ghrc and a.is_del = 0) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableAlias` | `{"type":"string","description":"表别名"}` | 未列为必填 | 表别名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicExtendId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_public_extend表的主键"
    },
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
    },
    "caliberPublicName": {
      "type": "string",
      "description": "公共口径名称"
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
    "fromTableName": {
      "type": "string",
      "description": "关联表名"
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
    "joinType": {
      "type": "string",
      "description": "连接类型(left join、join、right join)"
    },
    "map": {
      "type": "object"
    },
    "onContent": {
      "type": "string",
      "description": "连接条件及过滤条件(a.ghrc=b.ghrc and a.is_del = 0)"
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
    "tableAlias": {
      "type": "string",
      "description": "表别名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "from配置信息表"
}
```

<a id="schema-4efe2885c1c8"></a>
## from配置信息表_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `builtTimeFlag` | `{"type":"integer","format":"int32","description":"内置时间标识(1 增量时间标识 0 非增量标识)"}` | 未列为必填 | 内置时间标识(1 增量时间标识 0 非增量标识) |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `fromTableName` | `{"type":"string","description":"关联表名"}` | 未列为必填 | 关联表名 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isPublicCaliber` | `{"type":"integer","format":"int32","description":"是否公共口径 (0否 1是)"}` | 未列为必填 | 是否公共口径 (0否 1是) |
| `joinType` | `{"type":"string","description":"连接类型(left join、join、right join)"}` | 未列为必填 | 连接类型(left join、join、right join) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `onContent` | `{"type":"string","description":"连接条件及过滤条件(a.ghrc=b.ghrc and a.is_del = 0)"}` | 未列为必填 | 连接条件及过滤条件(a.ghrc=b.ghrc and a.is_del = 0) |
| `publicCaliberId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableAlias` | `{"type":"string","description":"表别名"}` | 未列为必填 | 表别名 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"表主键"}` | 未列为必填 | 表主键 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "builtTimeFlag": {
      "type": "integer",
      "format": "int32",
      "description": "内置时间标识(1 增量时间标识 0 非增量标识)"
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
    "fromTableName": {
      "type": "string",
      "description": "关联表名"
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
      "description": "是否公共口径 (0否 1是)"
    },
    "joinType": {
      "type": "string",
      "description": "连接类型(left join、join、right join)"
    },
    "map": {
      "type": "object"
    },
    "onContent": {
      "type": "string",
      "description": "连接条件及过滤条件(a.ghrc=b.ghrc and a.is_del = 0)"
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
    "tableAlias": {
      "type": "string",
      "description": "表别名"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "表主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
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
  "title": "from配置信息表_1"
}
```
