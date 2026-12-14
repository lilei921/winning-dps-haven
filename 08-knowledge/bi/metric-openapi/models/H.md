# Schema 模型：H

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-49b22e769473"></a>
## HDW主题分类和表数据

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `children` | `{"type":"array","items":{"originalRef":"HDW主题分类和表数据","$ref":"#/definitions/HDW主题分类和表数据"}}`<br>模型：[HDW主题分类和表数据](../models/H.md#schema-49b22e769473) | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isLeaf` | `{"type":"integer","format":"int32","description":"是否叶子节点(1是 0否)"}` | 未列为必填 | 是否叶子节点(1是 0否) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64","description":"父级ID"}` | 未列为必填 | 父级ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `themeCode` | `{"type":"string","description":"主题代码(模型的话存表英文名称)"}` | 未列为必填 | 主题代码(模型的话存表英文名称) |
| `themeName` | `{"type":"string","description":"主题名称(模型的话存表备注)"}` | 未列为必填 | 主题名称(模型的话存表备注) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "children": {
      "type": "array",
      "items": {
        "originalRef": "HDW主题分类和表数据",
        "$ref": "#/definitions/HDW主题分类和表数据"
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
      "format": "int32",
      "description": "是否叶子节点(1是 0否)"
    },
    "map": {
      "type": "object"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父级ID"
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
    "themeCode": {
      "type": "string",
      "description": "主题代码(模型的话存表英文名称)"
    },
    "themeName": {
      "type": "string",
      "description": "主题名称(模型的话存表备注)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "HDW主题分类和表数据"
}
```
