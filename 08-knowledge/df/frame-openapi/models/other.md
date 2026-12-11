# Schema 模型：other

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-5d81dff38200"></a>
## 厂商配置信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string","description":"编码 新增"}` | 未列为必填 | 编码 新增 |
| `content` | `{"type":"string","description":"翻译内容 add"}` | 未列为必填 | 翻译内容 add |
| `id` | `{"type":"string","description":"主键id"}` | 未列为必填 | 主键id |
| `status` | `{"type":"string","description":"状态 0 未锁定  1 锁定"}` | 未列为必填 | 状态 0 未锁定  1 锁定 |
| `statusName` | `{"type":"string","description":"锁定 未锁定"}` | 未列为必填 | 锁定 未锁定 |
| `type` | `{"type":"string","description":"语言类型 en_us"}` | 未列为必填 | 语言类型 en_us |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string",
      "description": "编码 新增"
    },
    "content": {
      "type": "string",
      "description": "翻译内容 add"
    },
    "id": {
      "type": "string",
      "description": "主键id"
    },
    "status": {
      "type": "string",
      "description": "状态 0 未锁定  1 锁定"
    },
    "statusName": {
      "type": "string",
      "description": "锁定 未锁定"
    },
    "type": {
      "type": "string",
      "description": "语言类型 en_us"
    }
  },
  "title": "厂商配置信息表"
}
```

<a id="schema-95c0549c156c"></a>
## 参数配置表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `captchaEnabled` | `{"type":"integer","format":"int32","description":"验证码开关：0 关 1 开"}` | 未列为必填 | 验证码开关：0 关 1 开 |
| `configId` | `{"type":"integer","format":"int64","description":"参数主键"}` | 未列为必填 | 参数主键 |
| `configKey` | `{"type":"string","description":"参数键名"}` | 未列为必填 | 参数键名 |
| `configName` | `{"type":"string","description":"参数名称"}` | 未列为必填 | 参数名称 |
| `configType` | `{"type":"string","description":"系统内置（Y是 N否）"}` | 未列为必填 | 系统内置（Y是 N否） |
| `configValue` | `{"type":"string","description":"参数键值"}` | 未列为必填 | 参数键值 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "captchaEnabled": {
      "type": "integer",
      "format": "int32",
      "description": "验证码开关：0 关 1 开"
    },
    "configId": {
      "type": "integer",
      "format": "int64",
      "description": "参数主键"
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
      "type": "string",
      "description": "系统内置（Y是 N否）"
    },
    "configValue": {
      "type": "string",
      "description": "参数键值"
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
    "remark": {
      "type": "string",
      "description": "备注"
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
  "title": "参数配置表"
}
```

<a id="schema-aca612d06045"></a>
## 字典数据表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `cssClass` | `{"type":"string","description":"样式属性（其他样式扩展）"}` | 未列为必填 | 样式属性（其他样式扩展） |
| `dictCode` | `{"type":"integer","format":"int64","description":"字典主键"}` | 未列为必填 | 字典主键 |
| `dictLabel` | `{"type":"string","description":"字典标签"}` | 未列为必填 | 字典标签 |
| `dictSort` | `{"type":"integer","format":"int32","description":"字典排序"}` | 未列为必填 | 字典排序 |
| `dictType` | `{"type":"string","description":"字典类型"}` | 未列为必填 | 字典类型 |
| `dictValue` | `{"type":"string","description":"字典键值/编码"}` | 未列为必填 | 字典键值/编码 |
| `isDefault` | `{"type":"string","description":"是否默认（Y是 N否）"}` | 未列为必填 | 是否默认（Y是 N否） |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `listClass` | `{"type":"string","description":"表格回显样式"}` | 未列为必填 | 表格回显样式 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "cssClass": {
      "type": "string",
      "description": "样式属性（其他样式扩展）"
    },
    "dictCode": {
      "type": "integer",
      "format": "int64",
      "description": "字典主键"
    },
    "dictLabel": {
      "type": "string",
      "description": "字典标签"
    },
    "dictSort": {
      "type": "integer",
      "format": "int32",
      "description": "字典排序"
    },
    "dictType": {
      "type": "string",
      "description": "字典类型"
    },
    "dictValue": {
      "type": "string",
      "description": "字典键值/编码"
    },
    "isDefault": {
      "type": "string",
      "description": "是否默认（Y是 N否）"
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
    "listClass": {
      "type": "string",
      "description": "表格回显样式"
    },
    "remark": {
      "type": "string",
      "description": "备注"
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
  "title": "字典数据表"
}
```

<a id="schema-8314560fe7fd"></a>
## 字典类型表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dictId` | `{"type":"integer","format":"int64","description":"字典主键"}` | 未列为必填 | 字典主键 |
| `dictName` | `{"type":"string","description":"字典名称"}` | 未列为必填 | 字典名称 |
| `dictType` | `{"type":"string","description":"字典类型"}` | 未列为必填 | 字典类型 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dictId": {
      "type": "integer",
      "format": "int64",
      "description": "字典主键"
    },
    "dictName": {
      "type": "string",
      "description": "字典名称"
    },
    "dictType": {
      "type": "string",
      "description": "字典类型"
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
    "remark": {
      "type": "string",
      "description": "备注"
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
  "title": "字典类型表"
}
```

<a id="schema-f83d5c8659c5"></a>
## 定时任务调度日志表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `exceptionInfo` | `{"type":"string","description":"异常信息"}` | 未列为必填 | 异常信息 |
| `invokeTarget` | `{"type":"string","description":"调用目标字符串"}` | 未列为必填 | 调用目标字符串 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `jobGroup` | `{"type":"string","description":"任务组名"}` | 未列为必填 | 任务组名 |
| `jobLogId` | `{"type":"integer","format":"int64","description":"任务日志ID"}` | 未列为必填 | 任务日志ID |
| `jobMessage` | `{"type":"string","description":"日志信息"}` | 未列为必填 | 日志信息 |
| `jobName` | `{"type":"string","description":"任务名称"}` | 未列为必填 | 任务名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `status` | `{"type":"string","description":"执行状态（0正常 1失败）"}` | 未列为必填 | 执行状态（0正常 1失败） |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "exceptionInfo": {
      "type": "string",
      "description": "异常信息"
    },
    "invokeTarget": {
      "type": "string",
      "description": "调用目标字符串"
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
    "jobGroup": {
      "type": "string",
      "description": "任务组名"
    },
    "jobLogId": {
      "type": "integer",
      "format": "int64",
      "description": "任务日志ID"
    },
    "jobMessage": {
      "type": "string",
      "description": "日志信息"
    },
    "jobName": {
      "type": "string",
      "description": "任务名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "status": {
      "type": "string",
      "description": "执行状态（0正常 1失败）"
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
  "title": "定时任务调度日志表"
}
```

<a id="schema-ea1173ca8aca"></a>
## 定时任务调度表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `concurrent` | `{"type":"string","description":"是否并发执行（0允许 1禁止）"}` | 未列为必填 | 是否并发执行（0允许 1禁止） |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `cronExpression` | `{"type":"string","description":"cron执行表达式"}` | 未列为必填 | cron执行表达式 |
| `invokeTarget` | `{"type":"string","description":"调用目标字符串"}` | 未列为必填 | 调用目标字符串 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `jobGroup` | `{"type":"string","description":"任务组名"}` | 未列为必填 | 任务组名 |
| `jobId` | `{"type":"integer","format":"int64","description":"任务ID"}` | 未列为必填 | 任务ID |
| `jobName` | `{"type":"string","description":"任务名称"}` | 未列为必填 | 任务名称 |
| `misfirePolicy` | `{"type":"string","description":"计划执行错误策略（1立即执行 2"}` | 未列为必填 | 计划执行错误策略（1立即执行 2 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `status` | `{"type":"string","description":"状态（0正常 1暂停）"}` | 未列为必填 | 状态（0正常 1暂停） |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "concurrent": {
      "type": "string",
      "description": "是否并发执行（0允许 1禁止）"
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
    "cronExpression": {
      "type": "string",
      "description": "cron执行表达式"
    },
    "invokeTarget": {
      "type": "string",
      "description": "调用目标字符串"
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
    "jobGroup": {
      "type": "string",
      "description": "任务组名"
    },
    "jobId": {
      "type": "integer",
      "format": "int64",
      "description": "任务ID"
    },
    "jobName": {
      "type": "string",
      "description": "任务名称"
    },
    "misfirePolicy": {
      "type": "string",
      "description": "计划执行错误策略（1立即执行 2"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "status": {
      "type": "string",
      "description": "状态（0正常 1暂停）"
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
  "title": "定时任务调度表"
}
```

<a id="schema-59d779a789c5"></a>
## 帮助中心类别

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachUrl` | `{"type":"string","description":"附件url"}` | 未列为必填 | 附件url |
| `categoryName` | `{"type":"string","description":"类别名称"}` | 未列为必填 | 类别名称 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `helpCategoryId` | `{"type":"integer","format":"int64","description":"类别ID"}` | 未列为必填 | 类别ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `parentId` | `{"type":"integer","format":"int64","description":"父ID"}` | 未列为必填 | 父ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attachUrl": {
      "type": "string",
      "description": "附件url"
    },
    "categoryName": {
      "type": "string",
      "description": "类别名称"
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
    "helpCategoryId": {
      "type": "integer",
      "format": "int64",
      "description": "类别ID"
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
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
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
  "title": "帮助中心类别"
}
```

<a id="schema-022bb5db1c69"></a>
## 帮助中心详情

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `content` | `{"type":"string","description":"详情内容"}` | 未列为必填 | 详情内容 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `helpCategoryId` | `{"type":"integer","format":"int64","description":"详情类别ID"}` | 未列为必填 | 详情类别ID |
| `helpDetailId` | `{"type":"integer","format":"int64","description":"详情ID"}` | 未列为必填 | 详情ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `sysHelpCategoryName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "content": {
      "type": "string",
      "description": "详情内容"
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
    "helpCategoryId": {
      "type": "integer",
      "format": "int64",
      "description": "详情类别ID"
    },
    "helpDetailId": {
      "type": "integer",
      "format": "int64",
      "description": "详情ID"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "sysHelpCategoryName": {
      "type": "string"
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
  "title": "帮助中心详情"
}
```

<a id="schema-92cda203b00f"></a>
## 应用表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appAddress` | `{"type":"string","description":"应用地址"}` | 未列为必填 | 应用地址 |
| `appId` | `{"type":"integer","format":"int64","description":"应用主键"}` | 未列为必填 | 应用主键 |
| `appKey` | `{"type":"string","description":"app key"}` | 未列为必填 | app key |
| `appName` | `{"type":"string","description":"应用名称"}` | 未列为必填 | 应用名称 |
| `appUuid` | `{"type":"string","description":"app id"}` | 未列为必填 | app id |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `icon` | `{"type":"string","description":"应用图标"}` | 未列为必填 | 应用图标 |
| `isDefault` | `{"type":"integer","format":"int32","description":"是否默认打开：1 是 0 否"}` | 未列为必填 | 是否默认打开：1 是 0 否 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `isMenuCache` | `{"type":"integer","format":"int32","description":"是否菜单缓存 1：是，0：否"}` | 未列为必填 | 是否菜单缓存 1：是，0：否 |
| `isMenuNavigation` | `{"type":"integer","format":"int32","description":"是否菜单导航 1：是，0：否"}` | 未列为必填 | 是否菜单导航 1：是，0：否 |
| `isPageFooter` | `{"type":"integer","format":"int32","description":"是否显示页脚 1：是，0：否"}` | 未列为必填 | 是否显示页脚 1：是，0：否 |
| `isSubtitle` | `{"type":"integer","format":"int32","description":"是否显示副标题  1：是，0：否"}` | 未列为必填 | 是否显示副标题  1：是，0：否 |
| `layout` | `{"type":"integer","format":"int32","description":"布局"}` | 未列为必填 | 布局 |
| `logoAddress` | `{"type":"string","description":"LOGO地址"}` | 未列为必填 | LOGO地址 |
| `microService` | `{"type":"string","description":"微前端ID"}` | 未列为必填 | 微前端ID |
| `orderNum` | `{"type":"integer","format":"int32","description":"应用排序"}` | 未列为必填 | 应用排序 |
| `pageFooter` | `{"type":"string","description":"页脚"}` | 未列为必填 | 页脚 |
| `parentId` | `{"type":"integer","format":"int64","description":"父应用ID"}` | 未列为必填 | 父应用ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `subtitle` | `{"type":"string","description":"副标题"}` | 未列为必填 | 副标题 |
| `theme` | `{"type":"string","description":"主题"}` | 未列为必填 | 主题 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appAddress": {
      "type": "string",
      "description": "应用地址"
    },
    "appId": {
      "type": "integer",
      "format": "int64",
      "description": "应用主键"
    },
    "appKey": {
      "type": "string",
      "description": "app key"
    },
    "appName": {
      "type": "string",
      "description": "应用名称"
    },
    "appUuid": {
      "type": "string",
      "description": "app id"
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
    "icon": {
      "type": "string",
      "description": "应用图标"
    },
    "isDefault": {
      "type": "integer",
      "format": "int32",
      "description": "是否默认打开：1 是 0 否"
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
    "isMenuCache": {
      "type": "integer",
      "format": "int32",
      "description": "是否菜单缓存 1：是，0：否"
    },
    "isMenuNavigation": {
      "type": "integer",
      "format": "int32",
      "description": "是否菜单导航 1：是，0：否"
    },
    "isPageFooter": {
      "type": "integer",
      "format": "int32",
      "description": "是否显示页脚 1：是，0：否"
    },
    "isSubtitle": {
      "type": "integer",
      "format": "int32",
      "description": "是否显示副标题  1：是，0：否"
    },
    "layout": {
      "type": "integer",
      "format": "int32",
      "description": "布局"
    },
    "logoAddress": {
      "type": "string",
      "description": "LOGO地址"
    },
    "microService": {
      "type": "string",
      "description": "微前端ID"
    },
    "orderNum": {
      "type": "integer",
      "format": "int32",
      "description": "应用排序"
    },
    "pageFooter": {
      "type": "string",
      "description": "页脚"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父应用ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "subtitle": {
      "type": "string",
      "description": "副标题"
    },
    "theme": {
      "type": "string",
      "description": "主题"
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
  "title": "应用表"
}
```

<a id="schema-cd2f1fd20895"></a>
## 异常处理方案

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `backendExceptionInfo` | `{"type":"string","description":"后端报错信息"}` | 未列为必填 | 后端报错信息 |
| `childModuleName` | `{"type":"string","description":"子功能名称"}` | 未列为必填 | 子功能名称 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `exceptionDesc` | `{"type":"string","description":"错误描述"}` | 未列为必填 | 错误描述 |
| `exceptionSolution` | `{"type":"string","description":"错误解决方案"}` | 未列为必填 | 错误解决方案 |
| `exceptionType` | `{"type":"string","description":"报错类型;SYS_DICT_DATA#sys_exception_type"}` | 未列为必填 | 报错类型;SYS_DICT_DATA#sys_exception_type |
| `frontExceptionInfo` | `{"type":"string","description":"前端报错信息"}` | 未列为必填 | 前端报错信息 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `keywords` | `{"type":"string","description":"错误标签"}` | 未列为必填 | 错误标签 |
| `moduleCode` | `{"type":"string","description":"功能块代码"}` | 未列为必填 | 功能块代码 |
| `moduleName` | `{"type":"string","description":"功能块名称"}` | 未列为必填 | 功能块名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "backendExceptionInfo": {
      "type": "string",
      "description": "后端报错信息"
    },
    "childModuleName": {
      "type": "string",
      "description": "子功能名称"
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
    "exceptionDesc": {
      "type": "string",
      "description": "错误描述"
    },
    "exceptionSolution": {
      "type": "string",
      "description": "错误解决方案"
    },
    "exceptionType": {
      "type": "string",
      "description": "报错类型;SYS_DICT_DATA#sys_exception_type"
    },
    "frontExceptionInfo": {
      "type": "string",
      "description": "前端报错信息"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "keywords": {
      "type": "string",
      "description": "错误标签"
    },
    "moduleCode": {
      "type": "string",
      "description": "功能块代码"
    },
    "moduleName": {
      "type": "string",
      "description": "功能块名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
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
  "title": "异常处理方案"
}
```

<a id="schema-7a0387a795fc"></a>
## 操作日志记录

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appName` | `{"type":"string","description":"应用名"}` | 未列为必填 | 应用名 |
| `businessType` | `{"type":"integer","format":"int32","description":"业务类型（0其它 1新增 2修改 3删除 4授权 5导出 6导入 7强退 8新增或修改 9清空数据 10前台"}` | 未列为必填 | 业务类型（0其它 1新增 2修改 3删除 4授权 5导出 6导入 7强退 8新增或修改 9清空数据 10前台 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deptName` | `{"type":"string","description":"部门名称"}` | 未列为必填 | 部门名称 |
| `errorMsg` | `{"type":"string","description":"错误消息"}` | 未列为必填 | 错误消息 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `jsonResult` | `{"type":"string","description":"返回参数"}` | 未列为必填 | 返回参数 |
| `method` | `{"type":"string","description":"方法名称"}` | 未列为必填 | 方法名称 |
| `operId` | `{"type":"integer","format":"int64","description":"日志主键"}` | 未列为必填 | 日志主键 |
| `operIp` | `{"type":"string","description":"主机地址"}` | 未列为必填 | 主机地址 |
| `operLocation` | `{"type":"string","description":"操作地点"}` | 未列为必填 | 操作地点 |
| `operName` | `{"type":"string","description":"操作人员"}` | 未列为必填 | 操作人员 |
| `operParam` | `{"type":"string","description":"请求参数"}` | 未列为必填 | 请求参数 |
| `operTime` | `{"type":"string","format":"date-time","description":"操作时间"}` | 未列为必填 | 操作时间 |
| `operUrl` | `{"type":"string","description":"请求URL"}` | 未列为必填 | 请求URL |
| `operatorType` | `{"type":"integer","format":"int32","description":"操作类别（0其它 1后台用户"}` | 未列为必填 | 操作类别（0其它 1后台用户 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `requestMethod` | `{"type":"string","description":"请求方式"}` | 未列为必填 | 请求方式 |
| `status` | `{"type":"integer","format":"int32","description":"操作状态（0正常 1异常）"}` | 未列为必填 | 操作状态（0正常 1异常） |
| `title` | `{"type":"string","description":"模块标题"}` | 未列为必填 | 模块标题 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appName": {
      "type": "string",
      "description": "应用名"
    },
    "businessType": {
      "type": "integer",
      "format": "int32",
      "description": "业务类型（0其它 1新增 2修改 3删除 4授权 5导出 6导入 7强退 8新增或修改 9清空数据 10前台"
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
    "deptName": {
      "type": "string",
      "description": "部门名称"
    },
    "errorMsg": {
      "type": "string",
      "description": "错误消息"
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
    "jsonResult": {
      "type": "string",
      "description": "返回参数"
    },
    "method": {
      "type": "string",
      "description": "方法名称"
    },
    "operId": {
      "type": "integer",
      "format": "int64",
      "description": "日志主键"
    },
    "operIp": {
      "type": "string",
      "description": "主机地址"
    },
    "operLocation": {
      "type": "string",
      "description": "操作地点"
    },
    "operName": {
      "type": "string",
      "description": "操作人员"
    },
    "operParam": {
      "type": "string",
      "description": "请求参数"
    },
    "operTime": {
      "type": "string",
      "format": "date-time",
      "description": "操作时间"
    },
    "operUrl": {
      "type": "string",
      "description": "请求URL"
    },
    "operatorType": {
      "type": "integer",
      "format": "int32",
      "description": "操作类别（0其它 1后台用户"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "requestMethod": {
      "type": "string",
      "description": "请求方式"
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "操作状态（0正常 1异常）"
    },
    "title": {
      "type": "string",
      "description": "模块标题"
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
  "title": "操作日志记录"
}
```

<a id="schema-288dac2abed8"></a>
## 用户信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `avatar` | `{"type":"string","description":"头像地址"}` | 未列为必填 | 头像地址 |
| `birthDate` | `{"type":"string","format":"date-time","description":"出生日期"}` | 未列为必填 | 出生日期 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deptId` | `{"type":"integer","format":"int64","description":"部门ID"}` | 未列为必填 | 部门ID |
| `email` | `{"type":"string","description":"用户邮箱"}` | 未列为必填 | 用户邮箱 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `loginDate` | `{"type":"string","format":"date-time","description":"最后登录时间"}` | 未列为必填 | 最后登录时间 |
| `loginIp` | `{"type":"string","description":"最后登录IP"}` | 未列为必填 | 最后登录IP |
| `menuList` | `{"type":"array","description":"菜单信息","items":{"originalRef":"Menu","$ref":"#/definitions/Menu"}}`<br>模型：[Menu](../models/M.md#schema-57f5f5efbc59) | 未列为必填 | 菜单信息 |
| `nickName` | `{"type":"string","description":"用户昵称"}` | 未列为必填 | 用户昵称 |
| `password` | `{"type":"string","description":"密码"}` | 未列为必填 | 密码 |
| `permissionsList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `phonenumber` | `{"type":"string","description":"手机号码"}` | 未列为必填 | 手机号码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportTo` | `{"type":"string","description":"汇报对象"}` | 未列为必填 | 汇报对象 |
| `roleIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `sex` | `{"type":"string","description":"用户性别（0男 1女 2未知）"}` | 未列为必填 | 用户性别（0男 1女 2未知） |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `userId` | `{"type":"integer","format":"int64","description":"用户ID"}` | 未列为必填 | 用户ID |
| `userName` | `{"type":"string","description":"用户账号"}` | 未列为必填 | 用户账号 |
| `userType` | `{"type":"string","description":"用户类型（00系统用户）"}` | 未列为必填 | 用户类型（00系统用户） |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "avatar": {
      "type": "string",
      "description": "头像地址"
    },
    "birthDate": {
      "type": "string",
      "format": "date-time",
      "description": "出生日期"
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
    "deptId": {
      "type": "integer",
      "format": "int64",
      "description": "部门ID"
    },
    "email": {
      "type": "string",
      "description": "用户邮箱"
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
    "loginDate": {
      "type": "string",
      "format": "date-time",
      "description": "最后登录时间"
    },
    "loginIp": {
      "type": "string",
      "description": "最后登录IP"
    },
    "menuList": {
      "type": "array",
      "description": "菜单信息",
      "items": {
        "originalRef": "Menu",
        "$ref": "#/definitions/Menu"
      }
    },
    "nickName": {
      "type": "string",
      "description": "用户昵称"
    },
    "password": {
      "type": "string",
      "description": "密码"
    },
    "permissionsList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "phonenumber": {
      "type": "string",
      "description": "手机号码"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "reportTo": {
      "type": "string",
      "description": "汇报对象"
    },
    "roleIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "sex": {
      "type": "string",
      "description": "用户性别（0男 1女 2未知）"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "userId": {
      "type": "integer",
      "format": "int64",
      "description": "用户ID"
    },
    "userName": {
      "type": "string",
      "description": "用户账号"
    },
    "userType": {
      "type": "string",
      "description": "用户类型（00系统用户）"
    }
  },
  "title": "用户信息表"
}
```

<a id="schema-e3e9ca5579f6"></a>
## 用户和角色关联表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleId` | `{"type":"integer","format":"int64","description":"角色ID"}` | 未列为必填 | 角色ID |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `user` | `{"originalRef":"用户信息表","$ref":"#/definitions/用户信息表"}`<br>模型：[用户信息表](../models/other.md#schema-288dac2abed8) | 未列为必填 | 未声明 |
| `userId` | `{"type":"integer","format":"int64","description":"用户ID"}` | 未列为必填 | 用户ID |
| `userRoleId` | `{"type":"integer","format":"int64","description":"用户-角色关联关系ID"}` | 未列为必填 | 用户-角色关联关系ID |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleId": {
      "type": "integer",
      "format": "int64",
      "description": "角色ID"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "user": {
      "originalRef": "用户信息表",
      "$ref": "#/definitions/用户信息表"
    },
    "userId": {
      "type": "integer",
      "format": "int64",
      "description": "用户ID"
    },
    "userRoleId": {
      "type": "integer",
      "format": "int64",
      "description": "用户-角色关联关系ID"
    }
  },
  "title": "用户和角色关联表"
}
```

<a id="schema-2d17acc5ff11"></a>
## 系统访问记录

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `browser` | `{"type":"string","description":"浏览器类型"}` | 未列为必填 | 浏览器类型 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `infoId` | `{"type":"integer","format":"int64","description":"访问ID"}` | 未列为必填 | 访问ID |
| `ipaddr` | `{"type":"string","description":"登录IP地址"}` | 未列为必填 | 登录IP地址 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `loginLocation` | `{"type":"string","description":"登录地点"}` | 未列为必填 | 登录地点 |
| `loginTime` | `{"type":"string","format":"date-time","description":"访问时间"}` | 未列为必填 | 访问时间 |
| `msg` | `{"type":"string","description":"提示消息"}` | 未列为必填 | 提示消息 |
| `os` | `{"type":"string","description":"操作系统"}` | 未列为必填 | 操作系统 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `status` | `{"type":"string","description":"登录状态（0成功 1失败）"}` | 未列为必填 | 登录状态（0成功 1失败） |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `userName` | `{"type":"string","description":"用户账号"}` | 未列为必填 | 用户账号 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "browser": {
      "type": "string",
      "description": "浏览器类型"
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
    "infoId": {
      "type": "integer",
      "format": "int64",
      "description": "访问ID"
    },
    "ipaddr": {
      "type": "string",
      "description": "登录IP地址"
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
    "loginLocation": {
      "type": "string",
      "description": "登录地点"
    },
    "loginTime": {
      "type": "string",
      "format": "date-time",
      "description": "访问时间"
    },
    "msg": {
      "type": "string",
      "description": "提示消息"
    },
    "os": {
      "type": "string",
      "description": "操作系统"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "status": {
      "type": "string",
      "description": "登录状态（0成功 1失败）"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "userName": {
      "type": "string",
      "description": "用户账号"
    }
  },
  "title": "系统访问记录"
}
```

<a id="schema-da93645fc59a"></a>
## 菜单表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appId` | `{"type":"integer","format":"int64","description":"应用ID"}` | 未列为必填 | 应用ID |
| `children` | `{"type":"array","items":{"originalRef":"菜单表","$ref":"#/definitions/菜单表"}}`<br>模型：[菜单表](../models/other.md#schema-da93645fc59a) | 未列为必填 | 未声明 |
| `component` | `{"type":"string","description":"组件路径"}` | 未列为必填 | 组件路径 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `icon` | `{"type":"string","description":"菜单图标"}` | 未列为必填 | 菜单图标 |
| `isCache` | `{"type":"integer","format":"int32","description":"是否缓存（0缓存 1不缓存）"}` | 未列为必填 | 是否缓存（0缓存 1不缓存） |
| `isDefaultFold` | `{"type":"integer","format":"int32","description":"是否默认折叠，1：是，0：否"}` | 未列为必填 | 是否默认折叠，1：是，0：否 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `isFrame` | `{"type":"integer","format":"int32","description":"是否为外链（0是 1否）"}` | 未列为必填 | 是否为外链（0是 1否） |
| `isMenuDiagram` | `{"type":"integer","format":"int32","description":"是否显示菜单图表 ，1：是，0：否"}` | 未列为必填 | 是否显示菜单图表 ，1：是，0：否 |
| `menuId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `menuMapId` | `{"type":"string","description":"菜单映射ID"}` | 未列为必填 | 菜单映射ID |
| `menuName` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |
| `menuType` | `{"type":"string","description":"菜单类型（M目录 C菜单 F按钮）"}` | 未列为必填 | 菜单类型（M目录 C菜单 F按钮） |
| `microService` | `{"type":"string","description":"微前端ID"}` | 未列为必填 | 微前端ID |
| `name` | `{"type":"string","description":"vue组件name属性"}` | 未列为必填 | vue组件name属性 |
| `openContent` | `{"type":"string","description":"打开内容"}` | 未列为必填 | 打开内容 |
| `openWay` | `{"type":"integer","format":"int32","description":"打开方式"}` | 未列为必填 | 打开方式 |
| `orderNum` | `{"type":"integer","format":"int32","description":"显示顺序"}` | 未列为必填 | 显示顺序 |
| `parentId` | `{"type":"integer","format":"int64","description":"父菜单ID"}` | 未列为必填 | 父菜单ID |
| `path` | `{"type":"string","description":"路由地址"}` | 未列为必填 | 路由地址 |
| `perms` | `{"type":"string","description":"权限标识"}` | 未列为必填 | 权限标识 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `ssoPage` | `{"type":"string","description":"统一登录页面"}` | 未列为必填 | 统一登录页面 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `url` | `{"type":"string","description":"短链"}` | 未列为必填 | 短链 |
| `visible` | `{"type":"string","description":"菜单状态（0显示 1隐藏）"}` | 未列为必填 | 菜单状态（0显示 1隐藏） |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appId": {
      "type": "integer",
      "format": "int64",
      "description": "应用ID"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "菜单表",
        "$ref": "#/definitions/菜单表"
      }
    },
    "component": {
      "type": "string",
      "description": "组件路径"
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
    "icon": {
      "type": "string",
      "description": "菜单图标"
    },
    "isCache": {
      "type": "integer",
      "format": "int32",
      "description": "是否缓存（0缓存 1不缓存）"
    },
    "isDefaultFold": {
      "type": "integer",
      "format": "int32",
      "description": "是否默认折叠，1：是，0：否"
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
    "isFrame": {
      "type": "integer",
      "format": "int32",
      "description": "是否为外链（0是 1否）"
    },
    "isMenuDiagram": {
      "type": "integer",
      "format": "int32",
      "description": "是否显示菜单图表 ，1：是，0：否"
    },
    "menuId": {
      "type": "integer",
      "format": "int64",
      "description": "菜单ID"
    },
    "menuMapId": {
      "type": "string",
      "description": "菜单映射ID"
    },
    "menuName": {
      "type": "string",
      "description": "菜单名称"
    },
    "menuType": {
      "type": "string",
      "description": "菜单类型（M目录 C菜单 F按钮）"
    },
    "microService": {
      "type": "string",
      "description": "微前端ID"
    },
    "name": {
      "type": "string",
      "description": "vue组件name属性"
    },
    "openContent": {
      "type": "string",
      "description": "打开内容"
    },
    "openWay": {
      "type": "integer",
      "format": "int32",
      "description": "打开方式"
    },
    "orderNum": {
      "type": "integer",
      "format": "int32",
      "description": "显示顺序"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父菜单ID"
    },
    "path": {
      "type": "string",
      "description": "路由地址"
    },
    "perms": {
      "type": "string",
      "description": "权限标识"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "ssoPage": {
      "type": "string",
      "description": "统一登录页面"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "url": {
      "type": "string",
      "description": "短链"
    },
    "visible": {
      "type": "string",
      "description": "菜单状态（0显示 1隐藏）"
    }
  },
  "title": "菜单表"
}
```

<a id="schema-bd7b043a48fb"></a>
## 角色信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataScope` | `{"type":"string","description":"数据范围（1：全部数据权限 2："}` | 未列为必填 | 数据范围（1：全部数据权限 2： |
| `deptCheckStrictly` | `{"type":"boolean","description":"部门树选择项是否关联显示"}` | 未列为必填 | 部门树选择项是否关联显示 |
| `deptId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `menuCheckStrictly` | `{"type":"boolean","description":"菜单树选择项是否关联显示"}` | 未列为必填 | 菜单树选择项是否关联显示 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleId` | `{"type":"integer","format":"int64","description":"角色ID"}` | 未列为必填 | 角色ID |
| `roleKey` | `{"type":"string","description":"角色权限字符串"}` | 未列为必填 | 角色权限字符串 |
| `roleName` | `{"type":"string","description":"角色名称"}` | 未列为必填 | 角色名称 |
| `roleSort` | `{"type":"integer","format":"int32","description":"显示顺序"}` | 未列为必填 | 显示顺序 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataScope": {
      "type": "string",
      "description": "数据范围（1：全部数据权限 2："
    },
    "deptCheckStrictly": {
      "type": "boolean",
      "description": "部门树选择项是否关联显示"
    },
    "deptId": {
      "type": "integer",
      "format": "int64"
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
    "menuCheckStrictly": {
      "type": "boolean",
      "description": "菜单树选择项是否关联显示"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleId": {
      "type": "integer",
      "format": "int64",
      "description": "角色ID"
    },
    "roleKey": {
      "type": "string",
      "description": "角色权限字符串"
    },
    "roleName": {
      "type": "string",
      "description": "角色名称"
    },
    "roleSort": {
      "type": "integer",
      "format": "int32",
      "description": "显示顺序"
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
  "title": "角色信息表"
}
```

<a id="schema-3e85e8f8ec5a"></a>
## 角色和菜单关联表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appId` | `{"type":"integer","format":"int64","description":"应用ID"}` | 未列为必填 | 应用ID |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `menuMapId` | `{"type":"string","description":"菜单映射ID"}` | 未列为必填 | 菜单映射ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleId` | `{"type":"integer","format":"int64","description":"角色ID"}` | 未列为必填 | 角色ID |
| `roleMenuId` | `{"type":"integer","format":"int64","description":"角色ID"}` | 未列为必填 | 角色ID |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appId": {
      "type": "integer",
      "format": "int64",
      "description": "应用ID"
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
    "menuMapId": {
      "type": "string",
      "description": "菜单映射ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleId": {
      "type": "integer",
      "format": "int64",
      "description": "角色ID"
    },
    "roleMenuId": {
      "type": "integer",
      "format": "int64",
      "description": "角色ID"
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
  "title": "角色和菜单关联表"
}
```

<a id="schema-4460803b8146"></a>
## 角色和部门关联表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deptId` | `{"type":"integer","format":"int64","description":"部门ID"}` | 未列为必填 | 部门ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleDeptId` | `{"type":"integer","format":"int64","description":"角色-部门关联关系ID"}` | 未列为必填 | 角色-部门关联关系ID |
| `roleId` | `{"type":"integer","format":"int64","description":"角色ID"}` | 未列为必填 | 角色ID |
| `sysRole` | `{"originalRef":"角色信息表","$ref":"#/definitions/角色信息表"}`<br>模型：[角色信息表](../models/other.md#schema-bd7b043a48fb) | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "deptId": {
      "type": "integer",
      "format": "int64",
      "description": "部门ID"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleDeptId": {
      "type": "integer",
      "format": "int64",
      "description": "角色-部门关联关系ID"
    },
    "roleId": {
      "type": "integer",
      "format": "int64",
      "description": "角色ID"
    },
    "sysRole": {
      "originalRef": "角色信息表",
      "$ref": "#/definitions/角色信息表"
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
  "title": "角色和部门关联表"
}
```

<a id="schema-e9d62782b529"></a>
## 通知公告表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `noticeContent` | `{"type":"string","description":"公告内容"}` | 未列为必填 | 公告内容 |
| `noticeId` | `{"type":"integer","format":"int32","description":"公告ID"}` | 未列为必填 | 公告ID |
| `noticeTitle` | `{"type":"string","description":"公告标题"}` | 未列为必填 | 公告标题 |
| `noticeType` | `{"type":"string","description":"公告类型（1通知 2公告）"}` | 未列为必填 | 公告类型（1通知 2公告） |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `status` | `{"type":"string","description":"公告状态（0正常 1关闭）"}` | 未列为必填 | 公告状态（0正常 1关闭） |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "noticeContent": {
      "type": "string",
      "description": "公告内容"
    },
    "noticeId": {
      "type": "integer",
      "format": "int32",
      "description": "公告ID"
    },
    "noticeTitle": {
      "type": "string",
      "description": "公告标题"
    },
    "noticeType": {
      "type": "string",
      "description": "公告类型（1通知 2公告）"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "status": {
      "type": "string",
      "description": "公告状态（0正常 1关闭）"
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
  "title": "通知公告表"
}
```

<a id="schema-95d2573e5701"></a>
## 部门表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `ancestors` | `{"type":"string","description":"祖级列表"}` | 未列为必填 | 祖级列表 |
| `children` | `{"type":"array","items":{"originalRef":"部门表","$ref":"#/definitions/部门表"}}`<br>模型：[部门表](../models/other.md#schema-95d2573e5701) | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deptId` | `{"type":"integer","format":"int64","description":"部门id"}` | 未列为必填 | 部门id |
| `deptName` | `{"type":"string","description":"部门名称"}` | 未列为必填 | 部门名称 |
| `email` | `{"type":"string","description":"邮箱"}` | 未列为必填 | 邮箱 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `leader` | `{"type":"string","description":"负责人ID"}` | 未列为必填 | 负责人ID |
| `leaderName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orderNum` | `{"type":"integer","format":"int32","description":"显示顺序"}` | 未列为必填 | 显示顺序 |
| `parentDeptName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64","description":"父部门id"}` | 未列为必填 | 父部门id |
| `phone` | `{"type":"string","description":"联系电话"}` | 未列为必填 | 联系电话 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "ancestors": {
      "type": "string",
      "description": "祖级列表"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "部门表",
        "$ref": "#/definitions/部门表"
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
    "deptId": {
      "type": "integer",
      "format": "int64",
      "description": "部门id"
    },
    "deptName": {
      "type": "string",
      "description": "部门名称"
    },
    "email": {
      "type": "string",
      "description": "邮箱"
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
    "leader": {
      "type": "string",
      "description": "负责人ID"
    },
    "leaderName": {
      "type": "string"
    },
    "orderNum": {
      "type": "integer",
      "format": "int32",
      "description": "显示顺序"
    },
    "parentDeptName": {
      "type": "string"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父部门id"
    },
    "phone": {
      "type": "string",
      "description": "联系电话"
    },
    "remark": {
      "type": "string",
      "description": "备注"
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
  "title": "部门表"
}
```
