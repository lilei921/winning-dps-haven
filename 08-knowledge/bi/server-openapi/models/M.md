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

<a id="schema-57f5f5efbc59"></a>
## Menu

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `alwaysShow` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `cdsx` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"originalRef":"Menu","$ref":"#/definitions/Menu"}}`<br>模型：[Menu](../models/M.md#schema-57f5f5efbc59) | 未列为必填 | 未声明 |
| `component` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hidden` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isHome` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `meta` | `{"originalRef":"Meta","$ref":"#/definitions/Meta"}`<br>模型：[Meta](../models/M.md#schema-8d546a6dea9f) | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `path` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `redirect` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sfkj` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "alwaysShow": {
      "type": "boolean"
    },
    "cdsx": {
      "type": "integer",
      "format": "int32"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "Menu",
        "$ref": "#/definitions/Menu"
      }
    },
    "component": {
      "type": "string"
    },
    "hidden": {
      "type": "boolean"
    },
    "icon": {
      "type": "string"
    },
    "id": {
      "type": "string"
    },
    "isHome": {
      "type": "boolean"
    },
    "menuName": {
      "type": "string"
    },
    "menuType": {
      "type": "string"
    },
    "meta": {
      "originalRef": "Meta",
      "$ref": "#/definitions/Meta"
    },
    "name": {
      "type": "string"
    },
    "path": {
      "type": "string"
    },
    "redirect": {
      "type": "string"
    },
    "sfkj": {
      "type": "string"
    }
  },
  "title": "Menu"
}
```

<a id="schema-5dfdb37d60b5"></a>
## MenuIndicatorListReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `menuId` | `{"type":"string","description":"menuId"}` | 未列为必填 | menuId |
| `roleId` | `{"type":"string","description":"roleId"}` | 未列为必填 | roleId |
| `searchKeyWord` | `{"type":"string","description":" 指标代码/名称"}` | 未列为必填 |  指标代码/名称 |
| `themeCode` | `{"type":"string","description":"themeCode"}` | 未列为必填 | themeCode |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `zbRuleCode` | `{"type":"string","description":"域的znRuleCode"}` | 未列为必填 | 域的znRuleCode |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "menuId": {
      "type": "string",
      "description": "menuId"
    },
    "roleId": {
      "type": "string",
      "description": "roleId"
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
  "title": "MenuIndicatorListReq"
}
```

<a id="schema-8d546a6dea9f"></a>
## Meta

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `noCache` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `tagShowTitle` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `title` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "icon": {
      "type": "string"
    },
    "noCache": {
      "type": "boolean"
    },
    "tagShowTitle": {
      "type": "string"
    },
    "title": {
      "type": "string"
    }
  },
  "title": "Meta"
}
```

<a id="schema-013dfefe5e28"></a>
## MobileDeptSetReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptList` | `{"type":"array","items":{"originalRef":"DeptSetDetailReq","$ref":"#/definitions/DeptSetDetailReq"}}`<br>模型：[DeptSetDetailReq](../models/D.md#schema-011870124838) | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deptList": {
      "type": "array",
      "items": {
        "originalRef": "DeptSetDetailReq",
        "$ref": "#/definitions/DeptSetDetailReq"
      }
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "MobileDeptSetReq"
}
```

<a id="schema-90acd13b4249"></a>
## MobileFreeLoginReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `loginType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "loginType": {
      "type": "string"
    },
    "userId": {
      "type": "string"
    }
  },
  "title": "MobileFreeLoginReq"
}
```

<a id="schema-0e425023a829"></a>
## MobileIndicatorCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `group` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `page` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `param` | `{"originalRef":"IndicatorGatherCalDto","$ref":"#/definitions/IndicatorGatherCalDto"}`<br>模型：[IndicatorGatherCalDto](../models/I.md#schema-200ddb32e39c) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "group": {
      "type": "string"
    },
    "page": {
      "type": "string"
    },
    "param": {
      "originalRef": "IndicatorGatherCalDto",
      "$ref": "#/definitions/IndicatorGatherCalDto"
    }
  },
  "title": "MobileIndicatorCalDto"
}
```

<a id="schema-45929fdbad1b"></a>
## MobileJobMessage

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `messageContent` | `{"type":"string","description":"消息内容"}` | 未列为必填 | 消息内容 |
| `messageHtmlContent` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `messageSendChannel` | `{"type":"integer","format":"int32","description":"消息发送渠道(1 APP 、2 钉钉、3 企业微信)"}` | 未列为必填 | 消息发送渠道(1 APP 、2 钉钉、3 企业微信) |
| `messageTitle` | `{"type":"string","description":"消息标题"}` | 未列为必填 | 消息标题 |
| `messageType` | `{"type":"integer","format":"int32","description":"消息类型(1简报 2预警)"}` | 未列为必填 | 消息类型(1简报 2预警) |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `readStatus` | `{"type":"integer","format":"int32","description":"已读状态：0未读  1已读"}` | 未列为必填 | 已读状态：0未读  1已读 |
| `recipient` | `{"type":"string","description":"收件人id"}` | 未列为必填 | 收件人id |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sendMode` | `{"type":"integer","format":"int32","description":"发送模式：1个人 2群发"}` | 未列为必填 | 发送模式：1个人 2群发 |
| `sendUserId` | `{"type":"string","description":"发送人员"}` | 未列为必填 | 发送人员 |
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
    "messageContent": {
      "type": "string",
      "description": "消息内容"
    },
    "messageHtmlContent": {
      "type": "string"
    },
    "messageSendChannel": {
      "type": "integer",
      "format": "int32",
      "description": "消息发送渠道(1 APP 、2 钉钉、3 企业微信)"
    },
    "messageTitle": {
      "type": "string",
      "description": "消息标题"
    },
    "messageType": {
      "type": "integer",
      "format": "int32",
      "description": "消息类型(1简报 2预警)"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "readStatus": {
      "type": "integer",
      "format": "int32",
      "description": "已读状态：0未读  1已读"
    },
    "recipient": {
      "type": "string",
      "description": "收件人id"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sendMode": {
      "type": "integer",
      "format": "int32",
      "description": "发送模式：1个人 2群发"
    },
    "sendUserId": {
      "type": "string",
      "description": "发送人员"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "MobileJobMessage"
}
```

<a id="schema-225e701ef2b1"></a>
## MobileLogReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `messageType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchWord` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "messageType": {
      "type": "integer",
      "format": "int32"
    },
    "searchWord": {
      "type": "string"
    }
  },
  "title": "MobileLogReq"
}
```

<a id="schema-cd0b1e3b664e"></a>
## MobileMenuSortReq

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
  "title": "MobileMenuSortReq"
}
```

<a id="schema-bbee4a98d95e"></a>
## MobileOperateLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `confidential` | `{"type":"string","description":"密评"}` | 未列为必填 | 密评 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `num` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `operateTargetCode` | `{"type":"string","description":"操作对象编码 (菜单code/菜单id 、指标code）"}` | 未列为必填 | 操作对象编码 (菜单code/菜单id 、指标code） |
| `operateTargetName` | `{"type":"string","description":"操作对象名称 (菜单名称、指标名称)"}` | 未列为必填 | 操作对象名称 (菜单名称、指标名称) |
| `operateType` | `{"type":"integer","format":"int32","description":"日志类型(1登录 、2 菜单、3指标)"}` | 未列为必填 | 日志类型(1登录 、2 菜单、3指标) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tjrq` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"string","description":"用户ID"}` | 未列为必填 | 用户ID |
| `userNickName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "confidential": {
      "type": "string",
      "description": "密评"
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
    "num": {
      "type": "integer",
      "format": "int32"
    },
    "operateTargetCode": {
      "type": "string",
      "description": "操作对象编码 (菜单code/菜单id 、指标code）"
    },
    "operateTargetName": {
      "type": "string",
      "description": "操作对象名称 (菜单名称、指标名称)"
    },
    "operateType": {
      "type": "integer",
      "format": "int32",
      "description": "日志类型(1登录 、2 菜单、3指标)"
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
    "tjrq": {
      "type": "string"
    },
    "userId": {
      "type": "string",
      "description": "用户ID"
    },
    "userNickName": {
      "type": "string"
    }
  },
  "title": "MobileOperateLog"
}
```

<a id="schema-3ce6873c363e"></a>
## MobilePageConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `fieldName` | `{"type":"string","description":"对应计算结果字段"}` | 未列为必填 | 对应计算结果字段 |
| `groupCode` | `{"type":"string","description":"页面哪一块"}` | 未列为必填 | 页面哪一块 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `name` | `{"type":"string","description":"名称，界面无需用到"}` | 未列为必填 | 名称，界面无需用到 |
| `page` | `{"type":"string","description":"页面code"}` | 未列为必填 | 页面code |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `style` | `{"type":"string","description":"展示样式"}` | 未列为必填 | 展示样式 |
| `type` | `{"type":"string","description":"lable:无需从指标计算结果中取，value需要从结果中取"}` | 未列为必填 | lable:无需从指标计算结果中取，value需要从结果中取 |
| `value` | `{"type":"string","description":"界面展示的值"}` | 未列为必填 | 界面展示的值 |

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
    "fieldName": {
      "type": "string",
      "description": "对应计算结果字段"
    },
    "groupCode": {
      "type": "string",
      "description": "页面哪一块"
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
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "name": {
      "type": "string",
      "description": "名称，界面无需用到"
    },
    "page": {
      "type": "string",
      "description": "页面code"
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
    "style": {
      "type": "string",
      "description": "展示样式"
    },
    "type": {
      "type": "string",
      "description": "lable:无需从指标计算结果中取，value需要从结果中取"
    },
    "value": {
      "type": "string",
      "description": "界面展示的值"
    }
  },
  "title": "MobilePageConfig"
}
```

<a id="schema-566b18e98f21"></a>
## MobileUpdateReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `deviceType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `version` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appId": {
      "type": "string"
    },
    "deviceType": {
      "type": "integer",
      "format": "int32"
    },
    "version": {
      "type": "string"
    }
  },
  "title": "MobileUpdateReq"
}
```

<a id="schema-efb9b9bd897b"></a>
## MobileWinexMyLoginReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appkey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `appsercet` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appkey": {
      "type": "string"
    },
    "appsercet": {
      "type": "string"
    },
    "code": {
      "type": "string"
    }
  },
  "title": "MobileWinexMyLoginReq"
}
```

<a id="schema-a0d50fce6ce5"></a>
## MobileWinexMyLoginSsoReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `phone` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `token` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appId": {
      "type": "string"
    },
    "orgId": {
      "type": "string"
    },
    "phone": {
      "type": "string"
    },
    "token": {
      "type": "string"
    },
    "type": {
      "type": "string"
    }
  },
  "title": "MobileWinexMyLoginSsoReq"
}
```

<a id="schema-1d0c3b4e3a40"></a>
## MsgHistory

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `content` | `{"type":"string","description":"发送内容"}` | 未列为必填 | 发送内容 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dingding` | `{"type":"string","description":"钉钉号"}` | 未列为必填 | 钉钉号 |
| `groupDictName` | `{"type":"string","description":"分组id"}` | 未列为必填 | 分组id |
| `groupDictValue` | `{"type":"string","description":"分组名称"}` | 未列为必填 | 分组名称 |
| `hispitalKey` | `{"type":"string","description":"用户所属院区"}` | 未列为必填 | 用户所属院区 |
| `hispitalName` | `{"type":"string","description":"用户所属院区"}` | 未列为必填 | 用户所属院区 |
| `hispitalNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `msgType` | `{"type":"string","description":"0短信 1微信 2钉钉,多个逗号分隔"}` | 未列为必填 | 0短信 1微信 2钉钉,多个逗号分隔 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sendStatus` | `{"type":"integer","format":"int32","description":"发送状态"}` | 未列为必填 | 发送状态 |
| `sendTime` | `{"type":"string","format":"date-time","description":"发送时间"}` | 未列为必填 | 发送时间 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `telephone` | `{"type":"string","description":"手机号"}` | 未列为必填 | 手机号 |
| `templateId` | `{"type":"integer","format":"int64","description":"模板id"}` | 未列为必填 | 模板id |
| `templateName` | `{"type":"string","description":"模板名称"}` | 未列为必填 | 模板名称 |
| `userId` | `{"type":"integer","format":"int64","description":"用户id"}` | 未列为必填 | 用户id |
| `userName` | `{"type":"string","description":"用户账号"}` | 未列为必填 | 用户账号 |
| `userNickName` | `{"type":"string","description":"用户昵称"}` | 未列为必填 | 用户昵称 |
| `userNo` | `{"type":"string","description":"用户id"}` | 未列为必填 | 用户id |
| `wechat` | `{"type":"string","description":"微信号"}` | 未列为必填 | 微信号 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "content": {
      "type": "string",
      "description": "发送内容"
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
    "dingding": {
      "type": "string",
      "description": "钉钉号"
    },
    "groupDictName": {
      "type": "string",
      "description": "分组id"
    },
    "groupDictValue": {
      "type": "string",
      "description": "分组名称"
    },
    "hispitalKey": {
      "type": "string",
      "description": "用户所属院区"
    },
    "hispitalName": {
      "type": "string",
      "description": "用户所属院区"
    },
    "hispitalNo": {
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
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "msgType": {
      "type": "string",
      "description": "0短信 1微信 2钉钉,多个逗号分隔"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sendStatus": {
      "type": "integer",
      "format": "int32",
      "description": "发送状态"
    },
    "sendTime": {
      "type": "string",
      "format": "date-time",
      "description": "发送时间"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "telephone": {
      "type": "string",
      "description": "手机号"
    },
    "templateId": {
      "type": "integer",
      "format": "int64",
      "description": "模板id"
    },
    "templateName": {
      "type": "string",
      "description": "模板名称"
    },
    "userId": {
      "type": "integer",
      "format": "int64",
      "description": "用户id"
    },
    "userName": {
      "type": "string",
      "description": "用户账号"
    },
    "userNickName": {
      "type": "string",
      "description": "用户昵称"
    },
    "userNo": {
      "type": "string",
      "description": "用户id"
    },
    "wechat": {
      "type": "string",
      "description": "微信号"
    }
  },
  "title": "MsgHistory"
}
```

<a id="schema-6220c987939c"></a>
## MsgSendReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `content` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `doctorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `doctorNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `phone` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "content": {
      "type": "string"
    },
    "doctorName": {
      "type": "string"
    },
    "doctorNo": {
      "type": "string"
    },
    "hospitalName": {
      "type": "string"
    },
    "hospitalNo": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "phone": {
      "type": "string"
    }
  },
  "title": "MsgSendReq"
}
```

<a id="schema-265fffa7f842"></a>
## MsgTemplate

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `cronExpression` | `{"type":"string","description":"cron"}` | 未列为必填 | cron |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `details` | `{"type":"array","items":{"originalRef":"MsgTemplateDetail","$ref":"#/definitions/MsgTemplateDetail"}}`<br>模型：[MsgTemplateDetail](../models/M.md#schema-37ec66f089d3) | 未列为必填 | 未声明 |
| `dolphinFailSendFlag` | `{"type":"integer","format":"int32","description":"海豚任务状态失败是否发送短信(0 不发送 1发送)"}` | 未列为必填 | 海豚任务状态失败是否发送短信(0 不发送 1发送) |
| `dolphinTaskName` | `{"type":"string","description":"海豚流程或任务名称"}` | 未列为必填 | 海豚流程或任务名称 |
| `dolphinTaskType` | `{"type":"integer","format":"int32","description":"监控海豚的任务类型(1流程实例 2任务实例)"}` | 未列为必填 | 监控海豚的任务类型(1流程实例 2任务实例) |
| `frequencyDictName` | `{"type":"string","description":"发送频率字典id"}` | 未列为必填 | 发送频率字典id |
| `frequencyDictValue` | `{"type":"string","description":" day&#124;week&#124;month"}` | 未列为必填 |  day&#124;week&#124;month |
| `groupDictName` | `{"type":"string","description":"分组id"}` | 未列为必填 | 分组id |
| `groupDictValue` | `{"type":"string","description":"分组名称"}` | 未列为必填 | 分组名称 |
| `hospitalKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `jobStatus` | `{"type":"integer","format":"int32","description":"状态（1正常 0暂停）"}` | 未列为必填 | 状态（1正常 0暂停） |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `msgType` | `{"type":"string","description":"0短信 1微信 2钉钉,3移动端内部信息多个逗号分隔"}` | 未列为必填 | 0短信 1微信 2钉钉,3移动端内部信息多个逗号分隔 |
| `onlySql` | `{"type":"integer","format":"int32","description":"1纯sql模板 0 否"}` | 未列为必填 | 1纯sql模板 0 否 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sendDay` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sendTime` | `{"type":"string","description":"发送时间"}` | 未列为必填 | 发送时间 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `template` | `{"type":"string","description":"模板内容"}` | 未列为必填 | 模板内容 |
| `templateCode` | `{"type":"string","description":"模板编码"}` | 未列为必填 | 模板编码 |
| `templateId` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `templateName` | `{"type":"string","description":"模板名称"}` | 未列为必填 | 模板名称 |
| `title` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "cronExpression": {
      "type": "string",
      "description": "cron"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptKey": {
      "type": "string"
    },
    "details": {
      "type": "array",
      "items": {
        "originalRef": "MsgTemplateDetail",
        "$ref": "#/definitions/MsgTemplateDetail"
      }
    },
    "dolphinFailSendFlag": {
      "type": "integer",
      "format": "int32",
      "description": "海豚任务状态失败是否发送短信(0 不发送 1发送)"
    },
    "dolphinTaskName": {
      "type": "string",
      "description": "海豚流程或任务名称"
    },
    "dolphinTaskType": {
      "type": "integer",
      "format": "int32",
      "description": "监控海豚的任务类型(1流程实例 2任务实例)"
    },
    "frequencyDictName": {
      "type": "string",
      "description": "发送频率字典id"
    },
    "frequencyDictValue": {
      "type": "string",
      "description": " day|week|month"
    },
    "groupDictName": {
      "type": "string",
      "description": "分组id"
    },
    "groupDictValue": {
      "type": "string",
      "description": "分组名称"
    },
    "hospitalKey": {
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
    "jobStatus": {
      "type": "integer",
      "format": "int32",
      "description": "状态（1正常 0暂停）"
    },
    "map": {
      "type": "object"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "msgType": {
      "type": "string",
      "description": "0短信 1微信 2钉钉,3移动端内部信息多个逗号分隔"
    },
    "onlySql": {
      "type": "integer",
      "format": "int32",
      "description": "1纯sql模板 0 否"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sendDay": {
      "type": "integer",
      "format": "int32"
    },
    "sendTime": {
      "type": "string",
      "description": "发送时间"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "template": {
      "type": "string",
      "description": "模板内容"
    },
    "templateCode": {
      "type": "string",
      "description": "模板编码"
    },
    "templateId": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "templateName": {
      "type": "string",
      "description": "模板名称"
    },
    "title": {
      "type": "string"
    }
  },
  "title": "MsgTemplate"
}
```

<a id="schema-37ec66f089d3"></a>
## MsgTemplateDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `ds_id` | `{"type":"integer","format":"int64","description":"ds_id"}` | 未列为必填 | ds_id |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `templateId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32","description":"0常量 1院区 2科室 3时间  4指标数据 5指标维度数据 6sql数据,7html标签,8markdown标签"}` | 未列为必填 | 0常量 1院区 2科室 3时间  4指标数据 5指标维度数据 6sql数据,7html标签,8markdown标签 |
| `value` | `{"type":"string","description":"具体内容"}` | 未列为必填 | 具体内容 |
| `valueName` | `{"type":"string"}` | 未列为必填 | 未声明 |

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
    "ds_id": {
      "type": "integer",
      "format": "int64",
      "description": "ds_id"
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
    "templateId": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "0常量 1院区 2科室 3时间  4指标数据 5指标维度数据 6sql数据,7html标签,8markdown标签"
    },
    "value": {
      "type": "string",
      "description": "具体内容"
    },
    "valueName": {
      "type": "string"
    }
  },
  "title": "MsgTemplateDetail"
}
```

<a id="schema-361fadcab947"></a>
## MsgUserInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `content` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"string","description":"用户所属科室"}` | 未列为必填 | 用户所属科室 |
| `deptName` | `{"type":"string","description":"用户所属科室"}` | 未列为必填 | 用户所属科室 |
| `deptNo` | `{"type":"string","description":"用户所属科室"}` | 未列为必填 | 用户所属科室 |
| `dingding` | `{"type":"string","description":"钉钉号"}` | 未列为必填 | 钉钉号 |
| `email` | `{"type":"string","description":"邮箱"}` | 未列为必填 | 邮箱 |
| `hispitalKey` | `{"type":"string","description":"用户所属院区"}` | 未列为必填 | 用户所属院区 |
| `hispitalName` | `{"type":"string","description":"用户所属院区"}` | 未列为必填 | 用户所属院区 |
| `hispitalNo` | `{"type":"string","description":"用户所属院区"}` | 未列为必填 | 用户所属院区 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isChecked` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `lanxin` | `{"type":"string","description":"蓝信号"}` | 未列为必填 | 蓝信号 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sendKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `telephone` | `{"type":"string","description":"手机号"}` | 未列为必填 | 手机号 |
| `userId` | `{"type":"string","description":"用戶id"}` | 未列为必填 | 用戶id |
| `userName` | `{"type":"string","description":"用户账号"}` | 未列为必填 | 用户账号 |
| `userNickName` | `{"type":"string","description":"用户昵称"}` | 未列为必填 | 用户昵称 |
| `userNo` | `{"type":"string","description":"用户工号"}` | 未列为必填 | 用户工号 |
| `validTime` | `{"type":"string","format":"date-time","description":"有效时间"}` | 未列为必填 | 有效时间 |
| `wardKey` | `{"type":"string","description":"用户所属病区"}` | 未列为必填 | 用户所属病区 |
| `wardName` | `{"type":"string","description":"用户所属病区"}` | 未列为必填 | 用户所属病区 |
| `wardNo` | `{"type":"string","description":"用户所属病区"}` | 未列为必填 | 用户所属病区 |
| `wechat` | `{"type":"string","description":"微信号"}` | 未列为必填 | 微信号 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "content": {
      "type": "string"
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
    "deptKey": {
      "type": "string",
      "description": "用户所属科室"
    },
    "deptName": {
      "type": "string",
      "description": "用户所属科室"
    },
    "deptNo": {
      "type": "string",
      "description": "用户所属科室"
    },
    "dingding": {
      "type": "string",
      "description": "钉钉号"
    },
    "email": {
      "type": "string",
      "description": "邮箱"
    },
    "hispitalKey": {
      "type": "string",
      "description": "用户所属院区"
    },
    "hispitalName": {
      "type": "string",
      "description": "用户所属院区"
    },
    "hispitalNo": {
      "type": "string",
      "description": "用户所属院区"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "isChecked": {
      "type": "integer",
      "format": "int32"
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
    "lanxin": {
      "type": "string",
      "description": "蓝信号"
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
    "sendKey": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "telephone": {
      "type": "string",
      "description": "手机号"
    },
    "userId": {
      "type": "string",
      "description": "用戶id"
    },
    "userName": {
      "type": "string",
      "description": "用户账号"
    },
    "userNickName": {
      "type": "string",
      "description": "用户昵称"
    },
    "userNo": {
      "type": "string",
      "description": "用户工号"
    },
    "validTime": {
      "type": "string",
      "format": "date-time",
      "description": "有效时间"
    },
    "wardKey": {
      "type": "string",
      "description": "用户所属病区"
    },
    "wardName": {
      "type": "string",
      "description": "用户所属病区"
    },
    "wardNo": {
      "type": "string",
      "description": "用户所属病区"
    },
    "wechat": {
      "type": "string",
      "description": "微信号"
    }
  },
  "title": "MsgUserInfo"
}
```

<a id="schema-625e3c662b0b"></a>
## MultiFieldDataModelCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `cacheKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `cacheTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `editMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `exportMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `extFunctions` | `{"type":"array","items":{"originalRef":"ExtFunction","$ref":"#/definitions/ExtFunction"}}`<br>模型：[ExtFunction](../models/E.md#schema-78b8250293cf) | 未列为必填 | 未声明 |
| `fields` | `{"type":"string"}` | 未列为必填 | 未声明 |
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
    "fields": {
      "type": "string"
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
  "title": "MultiFieldDataModelCalDto"
}
```
