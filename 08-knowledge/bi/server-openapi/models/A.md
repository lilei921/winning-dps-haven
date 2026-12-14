# Schema 模型：A

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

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

<a id="schema-d69721fb1bea"></a>
## AppCenterMajorVersion

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `packageType` | `{"type":"integer","format":"int32","description":"安装包类型，0：增量包1：全量包"}` | 未列为必填 | 安装包类型，0：增量包1：全量包 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `versionCode` | `{"type":"integer","format":"int32","description":"版本编号"}` | 未列为必填 | 版本编号 |
| `versionId` | `{"type":"integer","format":"int64","description":"主版本ID"}` | 未列为必填 | 主版本ID |
| `versionInfo` | `{"type":"string","description":"VERSION_INFO"}` | 未列为必填 | VERSION_INFO |
| `versionName` | `{"type":"string","description":"主版本名称"}` | 未列为必填 | 主版本名称 |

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
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "packageType": {
      "type": "integer",
      "format": "int32",
      "description": "安装包类型，0：增量包1：全量包"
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
    "versionCode": {
      "type": "integer",
      "format": "int32",
      "description": "版本编号"
    },
    "versionId": {
      "type": "integer",
      "format": "int64",
      "description": "主版本ID"
    },
    "versionInfo": {
      "type": "string",
      "description": "VERSION_INFO"
    },
    "versionName": {
      "type": "string",
      "description": "主版本名称"
    }
  },
  "title": "AppCenterMajorVersion"
}
```

<a id="schema-081a7b5c8fa9"></a>
## AppCenterMinorVersion

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `majorVersionId` | `{"type":"integer","format":"int64","description":"主版本ID"}` | 未列为必填 | 主版本ID |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `minorVersionId` | `{"type":"integer","format":"int64","description":"分发版本ID"}` | 未列为必填 | 分发版本ID |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `releaseStatus` | `{"type":"integer","format":"int32","description":"发布状态 0：未发布1：已发布"}` | 未列为必填 | 发布状态 0：未发布1：已发布 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `siteId` | `{"type":"integer","format":"int64","description":"注册环境ID"}` | 未列为必填 | 注册环境ID |
| `updateType` | `{"type":"integer","format":"int32","description":"更新类型 0：默认1：软更新 2：硬更新"}` | 未列为必填 | 更新类型 0：默认1：软更新 2：硬更新 |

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
    "majorVersionId": {
      "type": "integer",
      "format": "int64",
      "description": "主版本ID"
    },
    "map": {
      "type": "object"
    },
    "minorVersionId": {
      "type": "integer",
      "format": "int64",
      "description": "分发版本ID"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "releaseStatus": {
      "type": "integer",
      "format": "int32",
      "description": "发布状态 0：未发布1：已发布"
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
    "siteId": {
      "type": "integer",
      "format": "int64",
      "description": "注册环境ID"
    },
    "updateType": {
      "type": "integer",
      "format": "int32",
      "description": "更新类型 0：默认1：软更新 2：硬更新"
    }
  },
  "title": "AppCenterMinorVersion"
}
```

<a id="schema-7635ab7a4fcc"></a>
## AppCenterPackageInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `majorVersionId` | `{"type":"integer","format":"int64","description":"主版本ID"}` | 未列为必填 | 主版本ID |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `minorVersionId` | `{"type":"integer","format":"int64","description":"分发版本ID"}` | 未列为必填 | 分发版本ID |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `packageId` | `{"type":"integer","format":"int64","description":"安装包ID"}` | 未列为必填 | 安装包ID |
| `packagePath` | `{"type":"string","description":"文件路径"}` | 未列为必填 | 文件路径 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `versionType` | `{"type":"integer","format":"int32","description":"版本类型"}` | 未列为必填 | 版本类型 |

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
    "majorVersionId": {
      "type": "integer",
      "format": "int64",
      "description": "主版本ID"
    },
    "map": {
      "type": "object"
    },
    "minorVersionId": {
      "type": "integer",
      "format": "int64",
      "description": "分发版本ID"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "packageId": {
      "type": "integer",
      "format": "int64",
      "description": "安装包ID"
    },
    "packagePath": {
      "type": "string",
      "description": "文件路径"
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
    "versionType": {
      "type": "integer",
      "format": "int32",
      "description": "版本类型"
    }
  },
  "title": "AppCenterPackageInfo"
}
```

<a id="schema-871be54609d1"></a>
## AppCenterRegistSite

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `clientOption` | `{"type":"string","description":"客户端配置"}` | 未列为必填 | 客户端配置 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `orgId` | `{"type":"string","description":"机构ID"}` | 未列为必填 | 机构ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `secretId` | `{"type":"string","description":"环境编码"}` | 未列为必填 | 环境编码 |
| `secretKey` | `{"type":"string","description":"环境密钥"}` | 未列为必填 | 环境密钥 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `serverTcpType` | `{"type":"integer","format":"int32","description":"TCP类型 0：http:1：https"}` | 未列为必填 | TCP类型 0：http:1：https |
| `serverUrl` | `{"type":"string","description":"服务URL"}` | 未列为必填 | 服务URL |
| `siteId` | `{"type":"integer","format":"int64","description":"现场环境ID"}` | 未列为必填 | 现场环境ID |
| `siteName` | `{"type":"string","description":"现场环境名称"}` | 未列为必填 | 现场环境名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "clientOption": {
      "type": "string",
      "description": "客户端配置"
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
    "orgId": {
      "type": "string",
      "description": "机构ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "secretId": {
      "type": "string",
      "description": "环境编码"
    },
    "secretKey": {
      "type": "string",
      "description": "环境密钥"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "serverTcpType": {
      "type": "integer",
      "format": "int32",
      "description": "TCP类型 0：http:1：https"
    },
    "serverUrl": {
      "type": "string",
      "description": "服务URL"
    },
    "siteId": {
      "type": "integer",
      "format": "int64",
      "description": "现场环境ID"
    },
    "siteName": {
      "type": "string",
      "description": "现场环境名称"
    }
  },
  "title": "AppCenterRegistSite"
}
```

<a id="schema-7f90816e13eb"></a>
## AppClientAttention

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `bbdm` | `{"type":"string","description":"菜单/报表代码"}` | 未列为必填 | 菜单/报表代码 |
| `bbmc` | `{"type":"string","description":"菜单/报表名称"}` | 未列为必填 | 菜单/报表名称 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dldm` | `{"type":"string","description":"登录代码"}` | 未列为必填 | 登录代码 |
| `fldm` | `{"type":"integer","format":"int64","description":"分类代码"}` | 未列为必填 | 分类代码 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `xssx` | `{"type":"string","description":"显示顺序"}` | 未列为必填 | 显示顺序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "bbdm": {
      "type": "string",
      "description": "菜单/报表代码"
    },
    "bbmc": {
      "type": "string",
      "description": "菜单/报表名称"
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
    "dldm": {
      "type": "string",
      "description": "登录代码"
    },
    "fldm": {
      "type": "integer",
      "format": "int64",
      "description": "分类代码"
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
    "xssx": {
      "type": "string",
      "description": "显示顺序"
    }
  },
  "title": "AppClientAttention"
}
```

<a id="schema-1ef12ce385f7"></a>
## AppClientAttentionFolder

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dldm` | `{"type":"string","description":"登录代码"}` | 未列为必填 | 登录代码 |
| `fldm` | `{"type":"integer","format":"int64","description":"分类代码"}` | 未列为必填 | 分类代码 |
| `flmc` | `{"type":"string","description":"分类名称"}` | 未列为必填 | 分类名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `xssx` | `{"type":"string","description":"显示顺序"}` | 未列为必填 | 显示顺序 |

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
    "dldm": {
      "type": "string",
      "description": "登录代码"
    },
    "fldm": {
      "type": "integer",
      "format": "int64",
      "description": "分类代码"
    },
    "flmc": {
      "type": "string",
      "description": "分类名称"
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
    "xssx": {
      "type": "string",
      "description": "显示顺序"
    }
  },
  "title": "AppClientAttentionFolder"
}
```

<a id="schema-e8ba297455a1"></a>
## AppClientIndicatorSetting

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorCode` | `{"type":"string","description":"指标代码"}` | 未列为必填 | 指标代码 |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"string","description":"报表ID"}` | 未列为必填 | 报表ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `userSerialNumber` | `{"type":"string","description":"user_serial_number"}` | 未列为必填 | user_serial_number |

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
      "description": "id"
    },
    "indicatorCode": {
      "type": "string",
      "description": "指标代码"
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
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportId": {
      "type": "string",
      "description": "报表ID"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "userSerialNumber": {
      "type": "string",
      "description": "user_serial_number"
    }
  },
  "title": "AppClientIndicatorSetting"
}
```

<a id="schema-19a85e9e3d57"></a>
## AppClientNews

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"string","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sjdm` | `{"type":"string","description":"上级代码"}` | 未列为必填 | 上级代码 |
| `xxgs` | `{"type":"string","description":"信息概述"}` | 未列为必填 | 信息概述 |
| `xxmc` | `{"type":"string","description":"信息名称"}` | 未列为必填 | 信息名称 |
| `xxxq` | `{"type":"string","description":"信息详情"}` | 未列为必填 | 信息详情 |
| `zbdm` | `{"type":"string","description":"指标代码"}` | 未列为必填 | 指标代码 |
| `zbmc` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |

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
      "type": "string",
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
    "sjdm": {
      "type": "string",
      "description": "上级代码"
    },
    "xxgs": {
      "type": "string",
      "description": "信息概述"
    },
    "xxmc": {
      "type": "string",
      "description": "信息名称"
    },
    "xxxq": {
      "type": "string",
      "description": "信息详情"
    },
    "zbdm": {
      "type": "string",
      "description": "指标代码"
    },
    "zbmc": {
      "type": "string",
      "description": "指标名称"
    }
  },
  "title": "AppClientNews"
}
```

<a id="schema-0b0bcb7ec51d"></a>
## AppClientNewsAssociation

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `clientNews` | `{"originalRef":"AppClientNews","$ref":"#/definitions/AppClientNews"}`<br>模型：[AppClientNews](../models/A.md#schema-19a85e9e3d57) | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `readStatus` | `{"type":"integer","format":"int32","description":"状态 0：未读 1：已读"}` | 未列为必填 | 状态 0：未读 1：已读 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `userSerialNumber` | `{"type":"string","description":"user_serial_number"}` | 未列为必填 | user_serial_number |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "clientNews": {
      "originalRef": "AppClientNews",
      "$ref": "#/definitions/AppClientNews"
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
    "readStatus": {
      "type": "integer",
      "format": "int32",
      "description": "状态 0：未读 1：已读"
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
    "userSerialNumber": {
      "type": "string",
      "description": "user_serial_number"
    }
  },
  "title": "AppClientNewsAssociation"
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

<a id="schema-4188d1a7bcaa"></a>
## AppThirdFreeAuthConfig

说明：三方免密授权配置

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCode` | `{"type":"string","description":"三方系统应用编码"}` | 未列为必填 | 三方系统应用编码 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `encryptType` | `{"type":"string","description":"用户加密类型(AES/DES/RSA/NONE)"}` | 未列为必填 | 用户加密类型(AES/DES/RSA/NONE) |
| `hospitalName` | `{"type":"string","description":"医院名称"}` | 未列为必填 | 医院名称 |
| `id` | `{"type":"integer","format":"int64","description":"ID"}` | 未列为必填 | ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `secretKey` | `{"type":"string","description":"密钥"}` | 未列为必填 | 密钥 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `thirdSystemName` | `{"type":"string","description":"三方系统名称"}` | 未列为必填 | 三方系统名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCode": {
      "type": "string",
      "description": "三方系统应用编码"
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
    "encryptType": {
      "type": "string",
      "description": "用户加密类型(AES/DES/RSA/NONE)"
    },
    "hospitalName": {
      "type": "string",
      "description": "医院名称"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "ID"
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
    "secretKey": {
      "type": "string",
      "description": "密钥"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "thirdSystemName": {
      "type": "string",
      "description": "三方系统名称"
    }
  },
  "title": "AppThirdFreeAuthConfig",
  "description": "三方免密授权配置"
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

<a id="schema-366826f02e39"></a>
## AuthToolParam

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `isManagerOrgFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `password` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "isManagerOrgFlag": {
      "type": "integer",
      "format": "int32"
    },
    "name": {
      "type": "string"
    },
    "orgId": {
      "type": "string"
    },
    "password": {
      "type": "string"
    }
  },
  "title": "AuthToolParam"
}
```
