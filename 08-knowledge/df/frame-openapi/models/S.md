# Schema 模型：S

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-4c75951152d9"></a>
## SysOrg

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `address` | `{"type":"string","description":"详细地址"}` | 未列为必填 | 详细地址 |
| `alias` | `{"type":"string","description":"机构简称"}` | 未列为必填 | 机构简称 |
| `children` | `{"type":"array","items":{"originalRef":"SysOrg","$ref":"#/definitions/SysOrg"}}`<br>模型：[SysOrg](../models/S.md#schema-4c75951152d9) | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `fax` | `{"type":"string","description":"传真"}` | 未列为必填 | 传真 |
| `hospitalLevel` | `{"type":"string","description":"医院级别"}` | 未列为必填 | 医院级别 |
| `hospitalLevelName` | `{"type":"string","description":"医院级别名称"}` | 未列为必填 | 医院级别名称 |
| `institutionType` | `{"type":"integer","format":"int32","description":"机构类型 1 机构  2院区"}` | 未列为必填 | 机构类型 1 机构  2院区 |
| `institutionTypeName` | `{"type":"string","description":"机构类型名称"}` | 未列为必填 | 机构类型名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `isLeaf` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `leaf` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `orgCode` | `{"type":"string","description":"组织机构代码"}` | 未列为必填 | 组织机构代码 |
| `orgId` | `{"type":"integer","format":"int64","description":"机构ID，主键"}` | 未列为必填 | 机构ID，主键 |
| `orgLogo` | `{"type":"string","description":"机构介绍图"}` | 未列为必填 | 机构介绍图 |
| `orgName` | `{"type":"string","description":"机构名称"}` | 未列为必填 | 机构名称 |
| `orgType` | `{"type":"string","description":"机构类别"}` | 未列为必填 | 机构类别 |
| `orgTypeName` | `{"type":"string","description":"机构类别名称"}` | 未列为必填 | 机构类别名称 |
| `parentOrg` | `{"type":"integer","format":"int64","description":"上级机构"}` | 未列为必填 | 上级机构 |
| `parentOrgName` | `{"type":"string","description":"上级机构名称"}` | 未列为必填 | 上级机构名称 |
| `postcode` | `{"type":"string","description":"邮编"}` | 未列为必填 | 邮编 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sysOrgCode` | `{"type":"string","description":"系统机构代码"}` | 未列为必填 | 系统机构代码 |
| `telphone` | `{"type":"string","description":"联系电话"}` | 未列为必填 | 联系电话 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "address": {
      "type": "string",
      "description": "详细地址"
    },
    "alias": {
      "type": "string",
      "description": "机构简称"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "SysOrg",
        "$ref": "#/definitions/SysOrg"
      }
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
    "fax": {
      "type": "string",
      "description": "传真"
    },
    "hospitalLevel": {
      "type": "string",
      "description": "医院级别"
    },
    "hospitalLevelName": {
      "type": "string",
      "description": "医院级别名称"
    },
    "institutionType": {
      "type": "integer",
      "format": "int32",
      "description": "机构类型 1 机构  2院区"
    },
    "institutionTypeName": {
      "type": "string",
      "description": "机构类型名称"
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
    "isLeaf": {
      "type": "boolean"
    },
    "leaf": {
      "type": "boolean"
    },
    "orgCode": {
      "type": "string",
      "description": "组织机构代码"
    },
    "orgId": {
      "type": "integer",
      "format": "int64",
      "description": "机构ID，主键"
    },
    "orgLogo": {
      "type": "string",
      "description": "机构介绍图"
    },
    "orgName": {
      "type": "string",
      "description": "机构名称"
    },
    "orgType": {
      "type": "string",
      "description": "机构类别"
    },
    "orgTypeName": {
      "type": "string",
      "description": "机构类别名称"
    },
    "parentOrg": {
      "type": "integer",
      "format": "int64",
      "description": "上级机构"
    },
    "parentOrgName": {
      "type": "string",
      "description": "上级机构名称"
    },
    "postcode": {
      "type": "string",
      "description": "邮编"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sysOrgCode": {
      "type": "string",
      "description": "系统机构代码"
    },
    "telphone": {
      "type": "string",
      "description": "联系电话"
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
  "title": "SysOrg"
}
```

<a id="schema-b9ed007b3e05"></a>
## SysOrg_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `address` | `{"type":"string","description":"详细地址"}` | 未列为必填 | 详细地址 |
| `alias` | `{"type":"string","description":"机构简称"}` | 未列为必填 | 机构简称 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `fax` | `{"type":"string","description":"传真"}` | 未列为必填 | 传真 |
| `hospitalLevel` | `{"type":"string","description":"医院级别"}` | 未列为必填 | 医院级别 |
| `hospitalLevelName` | `{"type":"string","description":"医院级别名称"}` | 未列为必填 | 医院级别名称 |
| `institutionType` | `{"type":"integer","format":"int32","description":"机构类型 1 机构  2院区"}` | 未列为必填 | 机构类型 1 机构  2院区 |
| `institutionTypeName` | `{"type":"string","description":"机构类型名称"}` | 未列为必填 | 机构类型名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `orgCode` | `{"type":"string","description":"组织机构代码"}` | 未列为必填 | 组织机构代码 |
| `orgId` | `{"type":"integer","format":"int64","description":"机构ID，主键"}` | 未列为必填 | 机构ID，主键 |
| `orgLogo` | `{"type":"string","description":"机构介绍图"}` | 未列为必填 | 机构介绍图 |
| `orgName` | `{"type":"string","description":"机构名称"}` | 未列为必填 | 机构名称 |
| `orgType` | `{"type":"string","description":"机构类别"}` | 未列为必填 | 机构类别 |
| `orgTypeName` | `{"type":"string","description":"机构类别名称"}` | 未列为必填 | 机构类别名称 |
| `parentOrg` | `{"type":"integer","format":"int64","description":"上级机构"}` | 未列为必填 | 上级机构 |
| `parentOrgName` | `{"type":"string","description":"上级机构名称"}` | 未列为必填 | 上级机构名称 |
| `postcode` | `{"type":"string","description":"邮编"}` | 未列为必填 | 邮编 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sysOrgCode` | `{"type":"string","description":"系统机构代码"}` | 未列为必填 | 系统机构代码 |
| `telphone` | `{"type":"string","description":"联系电话"}` | 未列为必填 | 联系电话 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "address": {
      "type": "string",
      "description": "详细地址"
    },
    "alias": {
      "type": "string",
      "description": "机构简称"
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
    "fax": {
      "type": "string",
      "description": "传真"
    },
    "hospitalLevel": {
      "type": "string",
      "description": "医院级别"
    },
    "hospitalLevelName": {
      "type": "string",
      "description": "医院级别名称"
    },
    "institutionType": {
      "type": "integer",
      "format": "int32",
      "description": "机构类型 1 机构  2院区"
    },
    "institutionTypeName": {
      "type": "string",
      "description": "机构类型名称"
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
    "orgCode": {
      "type": "string",
      "description": "组织机构代码"
    },
    "orgId": {
      "type": "integer",
      "format": "int64",
      "description": "机构ID，主键"
    },
    "orgLogo": {
      "type": "string",
      "description": "机构介绍图"
    },
    "orgName": {
      "type": "string",
      "description": "机构名称"
    },
    "orgType": {
      "type": "string",
      "description": "机构类别"
    },
    "orgTypeName": {
      "type": "string",
      "description": "机构类别名称"
    },
    "parentOrg": {
      "type": "integer",
      "format": "int64",
      "description": "上级机构"
    },
    "parentOrgName": {
      "type": "string",
      "description": "上级机构名称"
    },
    "postcode": {
      "type": "string",
      "description": "邮编"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sysOrgCode": {
      "type": "string",
      "description": "系统机构代码"
    },
    "telphone": {
      "type": "string",
      "description": "联系电话"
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
  "title": "SysOrg_1"
}
```
