# Schema 模型：J

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-56696720e57c"></a>
## JobGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `addressList` | `{"type":"string","description":"执行器地址列表，多地址逗号分隔"}` | 未列为必填 | 执行器地址列表，多地址逗号分隔 |
| `addressType` | `{"type":"integer","format":"int32","description":"执行器地址类型：0=自动注册、1=手动录入"}` | 未列为必填 | 执行器地址类型：0=自动注册、1=手动录入 |
| `appName` | `{"type":"string","description":"执行器AppName"}` | 未列为必填 | 执行器AppName |
| `appType` | `{"type":"string","description":"执行器分类"}` | 未列为必填 | 执行器分类 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `jobGroupId` | `{"type":"integer","format":"int64","description":"主键标识"}` | 未列为必填 | 主键标识 |
| `orgId` | `{"type":"integer","format":"int64","description":"机构id"}` | 未列为必填 | 机构id |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `title` | `{"type":"string","description":"执行器名称"}` | 未列为必填 | 执行器名称 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "addressList": {
      "type": "string",
      "description": "执行器地址列表，多地址逗号分隔"
    },
    "addressType": {
      "type": "integer",
      "format": "int32",
      "description": "执行器地址类型：0=自动注册、1=手动录入"
    },
    "appName": {
      "type": "string",
      "description": "执行器AppName"
    },
    "appType": {
      "type": "string",
      "description": "执行器分类"
    },
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除：0 正常 1 删除"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用 0 启用 1 停用"
    },
    "jobGroupId": {
      "type": "integer",
      "format": "int64",
      "description": "主键标识"
    },
    "orgId": {
      "type": "integer",
      "format": "int64",
      "description": "机构id"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "title": {
      "type": "string",
      "description": "执行器名称"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    }
  },
  "title": "JobGroup"
}
```
