# Schema 模型：other

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-b9b735de0efc"></a>
## 指标信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `busiDesc` | `{"type":"string","description":"业务描述"}` | 未列为必填 | 业务描述 |
| `categoryId` | `{"type":"string","description":"分类id"}` | 未列为必填 | 分类id |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataSourceId` | `{"type":"string","description":"数据源字典id"}` | 未列为必填 | 数据源字典id |
| `dataSourceValue` | `{"type":"string","description":"数据源字典值"}` | 未列为必填 | 数据源字典值 |
| `dataTypeId` | `{"type":"string","description":"数据类型字典id"}` | 未列为必填 | 数据类型字典id |
| `dataTypeValue` | `{"type":"string","description":"数据类型字典值"}` | 未列为必填 | 数据类型字典值 |
| `decimalDigit` | `{"type":"integer","format":"int32","description":"小数位数"}` | 未列为必填 | 小数位数 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `evaluationId` | `{"type":"string","description":"评价标准字典id"}` | 未列为必填 | 评价标准字典id |
| `evaluationValue` | `{"type":"string","description":"评价标准字典值"}` | 未列为必填 | 评价标准字典值 |
| `id` | `{"type":"string","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `indicatorType` | `{"type":"string","description":"类型 0非实时 1实时"}` | 未列为必填 | 类型 0非实时 1实时 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `level` | `{"type":"string","description":"指标级别  0原子、1衍生、2复合"}` | 未列为必填 | 指标级别  0原子、1衍生、2复合 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `name` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `parentId` | `{"type":"string","description":"父指标编码"}` | 未列为必填 | 父指标编码 |
| `percentType` | `{"type":"integer","format":"int32","description":"比率类型"}` | 未列为必填 | 比率类型 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `statisticalFrequencyId` | `{"type":"string","description":"统计频率字典id"}` | 未列为必填 | 统计频率字典id |
| `statisticalFrequencyValue` | `{"type":"string","description":"统计频率字典值"}` | 未列为必填 | 统计频率字典值 |
| `supplementRuleId` | `{"type":"string","description":"补录规则字典id"}` | 未列为必填 | 补录规则字典id |
| `supplementRuleValue` | `{"type":"string","description":"补录规则字典值"}` | 未列为必填 | 补录规则字典值 |
| `themeId` | `{"type":"string","description":"主题id"}` | 未列为必填 | 主题id |
| `unitId` | `{"type":"string","description":"指标单位字典id"}` | 未列为必填 | 指标单位字典id |
| `unitValue` | `{"type":"string","description":"指标单位字典值"}` | 未列为必填 | 指标单位字典值 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `yearonyearAlgorithm` | `{"type":"string","description":"同比算法 0 bq-tq/tq  1bq/tq"}` | 未列为必填 | 同比算法 0 bq-tq/tq  1bq/tq |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "busiDesc": {
      "type": "string",
      "description": "业务描述"
    },
    "categoryId": {
      "type": "string",
      "description": "分类id"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataSourceId": {
      "type": "string",
      "description": "数据源字典id"
    },
    "dataSourceValue": {
      "type": "string",
      "description": "数据源字典值"
    },
    "dataTypeId": {
      "type": "string",
      "description": "数据类型字典id"
    },
    "dataTypeValue": {
      "type": "string",
      "description": "数据类型字典值"
    },
    "decimalDigit": {
      "type": "integer",
      "format": "int32",
      "description": "小数位数"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "evaluationId": {
      "type": "string",
      "description": "评价标准字典id"
    },
    "evaluationValue": {
      "type": "string",
      "description": "评价标准字典值"
    },
    "id": {
      "type": "string",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
    },
    "indicatorType": {
      "type": "string",
      "description": "类型 0非实时 1实时"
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
    "level": {
      "type": "string",
      "description": "指标级别  0原子、1衍生、2复合"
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
      "description": "指标名称"
    },
    "parentId": {
      "type": "string",
      "description": "父指标编码"
    },
    "percentType": {
      "type": "integer",
      "format": "int32",
      "description": "比率类型"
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
    "statisticalFrequencyId": {
      "type": "string",
      "description": "统计频率字典id"
    },
    "statisticalFrequencyValue": {
      "type": "string",
      "description": "统计频率字典值"
    },
    "supplementRuleId": {
      "type": "string",
      "description": "补录规则字典id"
    },
    "supplementRuleValue": {
      "type": "string",
      "description": "补录规则字典值"
    },
    "themeId": {
      "type": "string",
      "description": "主题id"
    },
    "unitId": {
      "type": "string",
      "description": "指标单位字典id"
    },
    "unitValue": {
      "type": "string",
      "description": "指标单位字典值"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "yearonyearAlgorithm": {
      "type": "string",
      "description": "同比算法 0 bq-tq/tq  1bq/tq"
    }
  },
  "title": "指标信息表"
}
```

<a id="schema-4979315b5877"></a>
## 指标总览归档主表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `archiveMessage` | `{"type":"string","description":"失败原因或处理说明"}` | 未列为必填 | 失败原因或处理说明 |
| `archiveName` | `{"type":"string","description":"归档名称"}` | 未列为必填 | 归档名称 |
| `archiveStatus` | `{"type":"integer","format":"int32","description":"状态：0-处理中、1-成功、2-失败"}` | 未列为必填 | 状态：0-处理中、1-成功、2-失败 |
| `archiveUserId` | `{"type":"string","description":"归档人ID"}` | 未列为必填 | 归档人ID |
| `archiveUserName` | `{"type":"string","description":"归档人姓名"}` | 未列为必填 | 归档人姓名 |
| `archiveYear` | `{"type":"string","description":"归档年份"}` | 未列为必填 | 归档年份 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dateType` | `{"type":"string","description":"日期类型"}` | 未列为必填 | 日期类型 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `endDate` | `{"type":"string","description":"结束日期"}` | 未列为必填 | 结束日期 |
| `finishedAt` | `{"type":"string","format":"date-time","description":"异步任务完成时间"}` | 未列为必填 | 异步任务完成时间 |
| `hospitalKeys` | `{"type":"string","description":"院区编码JSON"}` | 未列为必填 | 院区编码JSON |
| `hospitalNames` | `{"type":"string","description":"院区名称JSON"}` | 未列为必填 | 院区名称JSON |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `startDate` | `{"type":"string","description":"开始日期"}` | 未列为必填 | 开始日期 |
| `startedAt` | `{"type":"string","format":"date-time","description":"异步任务开始时间"}` | 未列为必填 | 异步任务开始时间 |
| `themeCode` | `{"type":"string","description":"主题根节点编码"}` | 未列为必填 | 主题根节点编码 |
| `themeName` | `{"type":"string","description":"主题名称"}` | 未列为必填 | 主题名称 |
| `themeType` | `{"type":"string","description":"主题类型"}` | 未列为必填 | 主题类型 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "archiveMessage": {
      "type": "string",
      "description": "失败原因或处理说明"
    },
    "archiveName": {
      "type": "string",
      "description": "归档名称"
    },
    "archiveStatus": {
      "type": "integer",
      "format": "int32",
      "description": "状态：0-处理中、1-成功、2-失败"
    },
    "archiveUserId": {
      "type": "string",
      "description": "归档人ID"
    },
    "archiveUserName": {
      "type": "string",
      "description": "归档人姓名"
    },
    "archiveYear": {
      "type": "string",
      "description": "归档年份"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dateType": {
      "type": "string",
      "description": "日期类型"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "endDate": {
      "type": "string",
      "description": "结束日期"
    },
    "finishedAt": {
      "type": "string",
      "format": "date-time",
      "description": "异步任务完成时间"
    },
    "hospitalKeys": {
      "type": "string",
      "description": "院区编码JSON"
    },
    "hospitalNames": {
      "type": "string",
      "description": "院区名称JSON"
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
    "startDate": {
      "type": "string",
      "description": "开始日期"
    },
    "startedAt": {
      "type": "string",
      "format": "date-time",
      "description": "异步任务开始时间"
    },
    "themeCode": {
      "type": "string",
      "description": "主题根节点编码"
    },
    "themeName": {
      "type": "string",
      "description": "主题名称"
    },
    "themeType": {
      "type": "string",
      "description": "主题类型"
    }
  },
  "title": "指标总览归档主表"
}
```

<a id="schema-94233b9b86b1"></a>
## 指标总览归档创建请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `archiveName` | `{"type":"string","description":"归档名称"}` | 未列为必填 | 归档名称 |
| `archiveYear` | `{"type":"string","description":"归档年份"}` | 未列为必填 | 归档年份 |
| `dateType` | `{"type":"string","description":"日期类型：day、month、season、year"}` | 未列为必填 | 日期类型：day、month、season、year |
| `endDate` | `{"type":"string","description":"结束日期"}` | 未列为必填 | 结束日期 |
| `hospitalKeys` | `{"type":"array","description":"院区编码列表","items":{"type":"string"}}` | 未列为必填 | 院区编码列表 |
| `hospitalNames` | `{"type":"string","description":"院区名称"}` | 未列为必填 | 院区名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `startDate` | `{"type":"string","description":"开始日期"}` | 未列为必填 | 开始日期 |
| `themeCode` | `{"type":"string","description":"主题根节点编码"}` | 未列为必填 | 主题根节点编码 |
| `themeName` | `{"type":"string","description":"主题名称"}` | 未列为必填 | 主题名称 |
| `themeType` | `{"type":"string","description":"主题类型"}` | 未列为必填 | 主题类型 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "archiveName": {
      "type": "string",
      "description": "归档名称"
    },
    "archiveYear": {
      "type": "string",
      "description": "归档年份"
    },
    "dateType": {
      "type": "string",
      "description": "日期类型：day、month、season、year"
    },
    "endDate": {
      "type": "string",
      "description": "结束日期"
    },
    "hospitalKeys": {
      "type": "array",
      "description": "院区编码列表",
      "items": {
        "type": "string"
      }
    },
    "hospitalNames": {
      "type": "string",
      "description": "院区名称"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "startDate": {
      "type": "string",
      "description": "开始日期"
    },
    "themeCode": {
      "type": "string",
      "description": "主题根节点编码"
    },
    "themeName": {
      "type": "string",
      "description": "主题名称"
    },
    "themeType": {
      "type": "string",
      "description": "主题类型"
    }
  },
  "title": "指标总览归档创建请求"
}
```

<a id="schema-a6556e5937c0"></a>
## 指标总览归档节点查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `archiveId` | `{"type":"integer","format":"int64","description":"归档主表ID"}` | 是 | 归档主表ID |
| `parentCode` | `{"type":"string","description":"父节点编码"}` | 是 | 父节点编码 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "archiveId",
    "parentCode"
  ],
  "properties": {
    "archiveId": {
      "type": "integer",
      "format": "int64",
      "description": "归档主表ID"
    },
    "parentCode": {
      "type": "string",
      "description": "父节点编码"
    }
  },
  "title": "指标总览归档节点查询请求"
}
```

<a id="schema-7a0387a795fc"></a>
## 操作日志记录

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessType` | `{"type":"integer","format":"int32","description":"业务类型（0其它 1新增 2修改 3删除）"}` | 未列为必填 | 业务类型（0其它 1新增 2修改 3删除） |
| `confidential` | `{"type":"string","description":"密评"}` | 未列为必填 | 密评 |
| `count` | `{"type":"integer","format":"int64","description":"计数"}` | 未列为必填 | 计数 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptName` | `{"type":"string","description":"部门名称"}` | 未列为必填 | 部门名称 |
| `errorMsg` | `{"type":"string","description":"错误消息"}` | 未列为必填 | 错误消息 |
| `hospitalName` | `{"type":"string","description":"医院名称"}` | 未列为必填 | 医院名称 |
| `indicatorDimName` | `{"type":"string","description":"指标维度名称"}` | 未列为必填 | 指标维度名称 |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `jsonResult` | `{"type":"string","description":"返回参数"}` | 未列为必填 | 返回参数 |
| `loginName` | `{"type":"string","description":"用户姓名"}` | 未列为必填 | 用户姓名 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `method` | `{"type":"string","description":"方法名称"}` | 未列为必填 | 方法名称 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `operId` | `{"type":"integer","format":"int64","description":"日志主键"}` | 未列为必填 | 日志主键 |
| `operIp` | `{"type":"string","description":"主机地址"}` | 未列为必填 | 主机地址 |
| `operLocation` | `{"type":"string","description":"操作地点"}` | 未列为必填 | 操作地点 |
| `operName` | `{"type":"string","description":"操作人员"}` | 未列为必填 | 操作人员 |
| `operParam` | `{"type":"string","description":"请求参数"}` | 未列为必填 | 请求参数 |
| `operTime` | `{"type":"string","format":"date-time","description":"操作时间"}` | 未列为必填 | 操作时间 |
| `operUrl` | `{"type":"string","description":"请求URL"}` | 未列为必填 | 请求URL |
| `operatorType` | `{"type":"integer","format":"int32","description":"操作类别（0其它 1后台用户 2手机端用户）"}` | 未列为必填 | 操作类别（0其它 1后台用户 2手机端用户） |
| `pathSymbol` | `{"type":"integer","format":"int32","description":"路径标识（0:其他 1：资源路径（不带url），2：资源路径（带url）,3:报表）"}` | 未列为必填 | 路径标识（0:其他 1：资源路径（不带url），2：资源路径（带url）,3:报表） |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `requestMethod` | `{"type":"string","description":"请求方式"}` | 未列为必填 | 请求方式 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"操作状态（0正常 1异常）"}` | 未列为必填 | 操作状态（0正常 1异常） |
| `title` | `{"type":"string","description":"模块标题"}` | 未列为必填 | 模块标题 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessType": {
      "type": "integer",
      "format": "int32",
      "description": "业务类型（0其它 1新增 2修改 3删除）"
    },
    "confidential": {
      "type": "string",
      "description": "密评"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "计数"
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
    "deptName": {
      "type": "string",
      "description": "部门名称"
    },
    "errorMsg": {
      "type": "string",
      "description": "错误消息"
    },
    "hospitalName": {
      "type": "string",
      "description": "医院名称"
    },
    "indicatorDimName": {
      "type": "string",
      "description": "指标维度名称"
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
    "jsonResult": {
      "type": "string",
      "description": "返回参数"
    },
    "loginName": {
      "type": "string",
      "description": "用户姓名"
    },
    "map": {
      "type": "object"
    },
    "method": {
      "type": "string",
      "description": "方法名称"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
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
      "description": "操作类别（0其它 1后台用户 2手机端用户）"
    },
    "pathSymbol": {
      "type": "integer",
      "format": "int32",
      "description": "路径标识（0:其他 1：资源路径（不带url），2：资源路径（带url）,3:报表）"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "requestMethod": {
      "type": "string",
      "description": "请求方式"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "操作状态（0正常 1异常）"
    },
    "title": {
      "type": "string",
      "description": "模块标题"
    }
  },
  "title": "操作日志记录"
}
```

<a id="schema-962e1f8aca0b"></a>
## 权限菜单表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `children` | `{"type":"array","items":{"originalRef":"权限菜单表","$ref":"#/definitions/权限菜单表"}}`<br>模型：[权限菜单表](../models/other.md#schema-962e1f8aca0b) | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `parentId` | `{"type":"integer","format":"int64","description":"父级ID"}` | 未列为必填 | 父级ID |
| `platMenuId` | `{"type":"string","description":"权限系统菜单ID"}` | 未列为必填 | 权限系统菜单ID |
| `platMenuUrl` | `{"type":"string","description":"权限系统菜单URL"}` | 未列为必填 | 权限系统菜单URL |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "children": {
      "type": "array",
      "items": {
        "originalRef": "权限菜单表",
        "$ref": "#/definitions/权限菜单表"
      }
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
      "type": "integer",
      "format": "int64",
      "description": "父级ID"
    },
    "platMenuId": {
      "type": "string",
      "description": "权限系统菜单ID"
    },
    "platMenuUrl": {
      "type": "string",
      "description": "权限系统菜单URL"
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
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sysCode": {
      "type": "string",
      "description": "系统代码"
    }
  },
  "title": "权限菜单表"
}
```

<a id="schema-288dac2abed8"></a>
## 用户信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `fileCategory` | `{"type":"string","description":"文件分类"}` | 未列为必填 | 文件分类 |
| `fileDesc` | `{"type":"string","description":"文件描述"}` | 未列为必填 | 文件描述 |
| `fileId` | `{"type":"integer","format":"int64","description":"文件ID"}` | 未列为必填 | 文件ID |
| `fileName` | `{"type":"string","description":"文件名称"}` | 未列为必填 | 文件名称 |
| `fileSize` | `{"type":"integer","format":"int32","description":"文件大小"}` | 未列为必填 | 文件大小 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `savePath` | `{"type":"string","description":"文件路径"}` | 未列为必填 | 文件路径 |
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
    "fileCategory": {
      "type": "string",
      "description": "文件分类"
    },
    "fileDesc": {
      "type": "string",
      "description": "文件描述"
    },
    "fileId": {
      "type": "integer",
      "format": "int64",
      "description": "文件ID"
    },
    "fileName": {
      "type": "string",
      "description": "文件名称"
    },
    "fileSize": {
      "type": "integer",
      "format": "int32",
      "description": "文件大小"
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
    "savePath": {
      "type": "string",
      "description": "文件路径"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "用户信息表"
}
```

<a id="schema-72d2a671cf40"></a>
## 用户信息表_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `avator` | `{"type":"string","description":"头像地址"}` | 未列为必填 | 头像地址 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `email` | `{"type":"string","description":"用户邮箱"}` | 未列为必填 | 用户邮箱 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `loginDate` | `{"type":"string","format":"date-time","description":"最后登录时间"}` | 未列为必填 | 最后登录时间 |
| `loginIp` | `{"type":"string","description":"最后登录IP"}` | 未列为必填 | 最后登录IP |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuList` | `{"type":"array","description":"菜单信息","items":{"originalRef":"Menu","$ref":"#/definitions/Menu"}}`<br>模型：[Menu](../models/M.md#schema-57f5f5efbc59) | 未列为必填 | 菜单信息 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `nickName` | `{"type":"string","description":"用户昵称"}` | 未列为必填 | 用户昵称 |
| `password` | `{"type":"string","description":"密码"}` | 未列为必填 | 密码 |
| `permissionsList` | `{"type":"array","description":"资源权限","items":{"type":"string"}}` | 未列为必填 | 资源权限 |
| `phoneNumber` | `{"type":"string","description":"手机号码"}` | 未列为必填 | 手机号码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleIds` | `{"type":"array","description":"用户组","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 用户组 |
| `roleList` | `{"type":"array","description":"角色信息","items":{"type":"string"}}` | 未列为必填 | 角色信息 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sex` | `{"type":"string","description":"用户性别（0男 1女 2未知）"}` | 未列为必填 | 用户性别（0男 1女 2未知） |
| `userId` | `{"type":"integer","format":"int64","description":"用户ID"}` | 未列为必填 | 用户ID |
| `userName` | `{"type":"string","description":"用户账号"}` | 未列为必填 | 用户账号 |
| `userType` | `{"type":"integer","format":"int32","description":"用户类型"}` | 未列为必填 | 用户类型 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "avator": {
      "type": "string",
      "description": "头像地址"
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
    "email": {
      "type": "string",
      "description": "用户邮箱"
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
    "loginDate": {
      "type": "string",
      "format": "date-time",
      "description": "最后登录时间"
    },
    "loginIp": {
      "type": "string",
      "description": "最后登录IP"
    },
    "map": {
      "type": "object"
    },
    "menuList": {
      "type": "array",
      "description": "菜单信息",
      "items": {
        "originalRef": "Menu",
        "$ref": "#/definitions/Menu"
      }
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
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
      "description": "资源权限",
      "items": {
        "type": "string"
      }
    },
    "phoneNumber": {
      "type": "string",
      "description": "手机号码"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleIds": {
      "type": "array",
      "description": "用户组",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "roleList": {
      "type": "array",
      "description": "角色信息",
      "items": {
        "type": "string"
      }
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sex": {
      "type": "string",
      "description": "用户性别（0男 1女 2未知）"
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
      "type": "integer",
      "format": "int32",
      "description": "用户类型"
    }
  },
  "title": "用户信息表_1"
}
```

<a id="schema-3d42dc8df0de"></a>
## 移动指标权限表(角色菜单-指标权限)

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberAlias` | `{"type":"string","description":"口径别名"}` | 未列为必填 | 口径别名 |
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `config` | `{"type":"string","description":"详细配置"}` | 未列为必填 | 详细配置 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `domainId` | `{"type":"integer","format":"int64","description":"规范域id"}` | 未列为必填 | 规范域id |
| `followFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `followId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `iconPath` | `{"type":"string","description":"卡片图标"}` | 未列为必填 | 卡片图标 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorCode` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `indicatorStandardName` | `{"type":"string","description":"标准名称"}` | 未列为必填 | 标准名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuId` | `{"type":"string","description":"菜单Id"}` | 未列为必填 | 菜单Id |
| `menuName` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleId` | `{"type":"string","description":"角色id"}` | 未列为必填 | 角色id |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberAlias": {
      "type": "string",
      "description": "口径别名"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "config": {
      "type": "string",
      "description": "详细配置"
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
    "domainId": {
      "type": "integer",
      "format": "int64",
      "description": "规范域id"
    },
    "followFlag": {
      "type": "integer",
      "format": "int32"
    },
    "followId": {
      "type": "integer",
      "format": "int64"
    },
    "iconPath": {
      "type": "string",
      "description": "卡片图标"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorCode": {
      "type": "string",
      "description": "指标编码"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
    },
    "indicatorStandardName": {
      "type": "string",
      "description": "标准名称"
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
    "menuId": {
      "type": "string",
      "description": "菜单Id"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "roleId": {
      "type": "string",
      "description": "角色id"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "移动指标权限表(角色菜单-指标权限)"
}
```

<a id="schema-59f79b4c6213"></a>
## 移动端运营简报全部已读

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `hospitalKey` | `{"type":"string","description":"院区标识：-1全院，其余为院区key"}` | 未列为必填 | 院区标识：-1全院，其余为院区key |
| `pageId` | `{"type":"integer","format":"int64","description":"简报页面节点ID"}` | 未列为必填 | 简报页面节点ID |
| `periodType` | `{"type":"string","description":"统计周期：day、week、month、year；为空时处理全部周期"}` | 未列为必填 | 统计周期：day、week、month、year；为空时处理全部周期 |
| `yearMonth` | `{"type":"string","description":"年月过滤：yyyy 或 yyyy-MM"}` | 未列为必填 | 年月过滤：yyyy 或 yyyy-MM |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "hospitalKey": {
      "type": "string",
      "description": "院区标识：-1全院，其余为院区key"
    },
    "pageId": {
      "type": "integer",
      "format": "int64",
      "description": "简报页面节点ID"
    },
    "periodType": {
      "type": "string",
      "description": "统计周期：day、week、month、year；为空时处理全部周期"
    },
    "yearMonth": {
      "type": "string",
      "description": "年月过滤：yyyy 或 yyyy-MM"
    }
  },
  "title": "移动端运营简报全部已读"
}
```

<a id="schema-7d56f3af0b53"></a>
## 移动端运营简报列表查询

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `hospitalKey` | `{"type":"string","description":"院区标识：-1全院，其余为院区key"}` | 未列为必填 | 院区标识：-1全院，其余为院区key |
| `pageId` | `{"type":"integer","format":"int64","description":"简报页面节点ID"}` | 未列为必填 | 简报页面节点ID |
| `pageNum` | `{"type":"integer","format":"int32","description":"页码"}` | 未列为必填 | 页码 |
| `pageSize` | `{"type":"integer","format":"int32","description":"每页条数"}` | 未列为必填 | 每页条数 |
| `periodType` | `{"type":"string","description":"统计周期：day、week、month、year；为空时查询全部周期"}` | 未列为必填 | 统计周期：day、week、month、year；为空时查询全部周期 |
| `readStatus` | `{"type":"integer","format":"int32","description":"已读状态：0全部、1未读、2已读"}` | 未列为必填 | 已读状态：0全部、1未读、2已读 |
| `yearMonth` | `{"type":"string","description":"年月过滤：yyyy 或 yyyy-MM，按周期值前缀匹配"}` | 未列为必填 | 年月过滤：yyyy 或 yyyy-MM，按周期值前缀匹配 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "hospitalKey": {
      "type": "string",
      "description": "院区标识：-1全院，其余为院区key"
    },
    "pageId": {
      "type": "integer",
      "format": "int64",
      "description": "简报页面节点ID"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "description": "页码"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "description": "每页条数"
    },
    "periodType": {
      "type": "string",
      "description": "统计周期：day、week、month、year；为空时查询全部周期"
    },
    "readStatus": {
      "type": "integer",
      "format": "int32",
      "description": "已读状态：0全部、1未读、2已读"
    },
    "yearMonth": {
      "type": "string",
      "description": "年月过滤：yyyy 或 yyyy-MM，按周期值前缀匹配"
    }
  },
  "title": "移动端运营简报列表查询"
}
```

<a id="schema-de0939c25615"></a>
## 移动端运营简报已读项

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `hospitalKey` | `{"type":"string","description":"院区标识：-1全院，其余为院区key"}` | 未列为必填 | 院区标识：-1全院，其余为院区key |
| `pageId` | `{"type":"integer","format":"int64","description":"简报页面节点ID"}` | 未列为必填 | 简报页面节点ID |
| `periodType` | `{"type":"string","description":"统计周期"}` | 未列为必填 | 统计周期 |
| `periodValue` | `{"type":"string","description":"周期值"}` | 未列为必填 | 周期值 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "hospitalKey": {
      "type": "string",
      "description": "院区标识：-1全院，其余为院区key"
    },
    "pageId": {
      "type": "integer",
      "format": "int64",
      "description": "简报页面节点ID"
    },
    "periodType": {
      "type": "string",
      "description": "统计周期"
    },
    "periodValue": {
      "type": "string",
      "description": "周期值"
    }
  },
  "title": "移动端运营简报已读项"
}
```

<a id="schema-68fa4741ffce"></a>
## 移动端运营简报标记已读

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `items` | `{"type":"array","description":"需要标记已读的简报","items":{"originalRef":"移动端运营简报已读项","$ref":"#/definitions/移动端运营简报已读项"}}`<br>模型：[移动端运营简报已读项](../models/other.md#schema-de0939c25615) | 未列为必填 | 需要标记已读的简报 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "items": {
      "type": "array",
      "description": "需要标记已读的简报",
      "items": {
        "originalRef": "移动端运营简报已读项",
        "$ref": "#/definitions/移动端运营简报已读项"
      }
    }
  },
  "title": "移动端运营简报标记已读"
}
```

<a id="schema-54656beb1122"></a>
## 移动端页面参与调度标记

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pageId` | `{"type":"integer","format":"int64","description":"页面节点ID"}` | 是 | 页面节点ID |
| `scheduleType` | `{"type":"integer","format":"int32","description":"是否参与调度：0不参与、1参与"}` | 是 | 是否参与调度：0不参与、1参与 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "pageId",
    "scheduleType"
  ],
  "properties": {
    "pageId": {
      "type": "integer",
      "format": "int64",
      "description": "页面节点ID"
    },
    "scheduleType": {
      "type": "integer",
      "format": "int32",
      "description": "是否参与调度：0不参与、1参与"
    }
  },
  "title": "移动端页面参与调度标记"
}
```

<a id="schema-04eb7a2c55cc"></a>
## 移动端页面指标手动执行

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pageId` | `{"type":"integer","format":"int64","description":"页面节点ID"}` | 是 | 页面节点ID |
| `periodType` | `{"type":"string","description":"统计周期：day、week、month、year"}` | 是 | 统计周期：day、week、month、year |
| `periodValue` | `{"type":"string","description":"指定周期值；为空时默认上一周期。day=yyyy-MM-dd、week=yyyy-Www、month=yyyy-MM、year=yyyy"}` | 未列为必填 | 指定周期值；为空时默认上一周期。day=yyyy-MM-dd、week=yyyy-Www、month=yyyy-MM、year=yyyy |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "pageId",
    "periodType"
  ],
  "properties": {
    "pageId": {
      "type": "integer",
      "format": "int64",
      "description": "页面节点ID"
    },
    "periodType": {
      "type": "string",
      "description": "统计周期：day、week、month、year"
    },
    "periodValue": {
      "type": "string",
      "description": "指定周期值；为空时默认上一周期。day=yyyy-MM-dd、week=yyyy-Www、month=yyyy-MM、year=yyyy"
    }
  },
  "title": "移动端页面指标手动执行"
}
```

<a id="schema-8d4d9c3cc5a7"></a>
## 移动端页面指标调度任务

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `durationMs` | `{"type":"integer","format":"int64","description":"执行耗时（毫秒）"}` | 未列为必填 | 执行耗时（毫秒） |
| `endTime` | `{"type":"string","format":"date-time","description":"结束时间"}` | 未列为必填 | 结束时间 |
| `failCount` | `{"type":"integer","format":"int32","description":"失败数量（指标×院区）"}` | 未列为必填 | 失败数量（指标×院区） |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string","description":"执行结果信息"}` | 未列为必填 | 执行结果信息 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `pageId` | `{"type":"integer","format":"int64","description":"页面节点ID"}` | 未列为必填 | 页面节点ID |
| `pageName` | `{"type":"string","description":"页面节点名称"}` | 未列为必填 | 页面节点名称 |
| `periodType` | `{"type":"string","description":"统计周期：day、week、month、year"}` | 未列为必填 | 统计周期：day、week、month、year |
| `periodValue` | `{"type":"string","description":"周期值"}` | 未列为必填 | 周期值 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `startTime` | `{"type":"string","format":"date-time","description":"开始时间"}` | 未列为必填 | 开始时间 |
| `successCount` | `{"type":"integer","format":"int32","description":"成功数量（指标×院区）"}` | 未列为必填 | 成功数量（指标×院区） |
| `taskStatus` | `{"type":"integer","format":"int32","description":"任务状态：0执行中、1成功、2部分成功、3失败"}` | 未列为必填 | 任务状态：0执行中、1成功、2部分成功、3失败 |
| `totalCount` | `{"type":"integer","format":"int32","description":"计算单元总数（指标×院区）"}` | 未列为必填 | 计算单元总数（指标×院区） |
| `triggerType` | `{"type":"integer","format":"int32","description":"触发方式：1定时、2手动"}` | 未列为必填 | 触发方式：1定时、2手动 |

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
    "durationMs": {
      "type": "integer",
      "format": "int64",
      "description": "执行耗时（毫秒）"
    },
    "endTime": {
      "type": "string",
      "format": "date-time",
      "description": "结束时间"
    },
    "failCount": {
      "type": "integer",
      "format": "int32",
      "description": "失败数量（指标×院区）"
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
      "description": "执行结果信息"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "pageId": {
      "type": "integer",
      "format": "int64",
      "description": "页面节点ID"
    },
    "pageName": {
      "type": "string",
      "description": "页面节点名称"
    },
    "periodType": {
      "type": "string",
      "description": "统计周期：day、week、month、year"
    },
    "periodValue": {
      "type": "string",
      "description": "周期值"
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
    "startTime": {
      "type": "string",
      "format": "date-time",
      "description": "开始时间"
    },
    "successCount": {
      "type": "integer",
      "format": "int32",
      "description": "成功数量（指标×院区）"
    },
    "taskStatus": {
      "type": "integer",
      "format": "int32",
      "description": "任务状态：0执行中、1成功、2部分成功、3失败"
    },
    "totalCount": {
      "type": "integer",
      "format": "int32",
      "description": "计算单元总数（指标×院区）"
    },
    "triggerType": {
      "type": "integer",
      "format": "int32",
      "description": "触发方式：1定时、2手动"
    }
  },
  "title": "移动端页面指标调度任务"
}
```

<a id="schema-1b9277292d80"></a>
## 移动端页面指标调度列表查询

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pageName` | `{"type":"string","description":"节点名称关键字"}` | 未列为必填 | 节点名称关键字 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pageName": {
      "type": "string",
      "description": "节点名称关键字"
    }
  },
  "title": "移动端页面指标调度列表查询"
}
```

<a id="schema-406f978173a5"></a>
## 系统总览配置表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string","description":"父级菜单名称"}` | 未列为必填 | 父级菜单名称 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码(yyjc/zlzb/jxkh)"}` | 未列为必填 | 系统代码(yyjc/zlzb/jxkh) |
| `sysMenuId` | `{"type":"string","description":"父级菜单ID(权限平台系统对应的根菜单ID)"}` | 未列为必填 | 父级菜单ID(权限平台系统对应的根菜单ID) |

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
    "menuName": {
      "type": "string",
      "description": "父级菜单名称"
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
    "sysCode": {
      "type": "string",
      "description": "系统代码(yyjc/zlzb/jxkh)"
    },
    "sysMenuId": {
      "type": "string",
      "description": "父级菜单ID(权限平台系统对应的根菜单ID)"
    }
  },
  "title": "系统总览配置表"
}
```

<a id="schema-55d780902cfd"></a>
## 组件元素表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `chartElementId` | `{"type":"integer","format":"int64","description":"组件元素ID"}` | 未列为必填 | 组件元素ID |
| `chartElementName` | `{"type":"string","description":"组件元素名称"}` | 未列为必填 | 组件元素名称 |
| `chartId` | `{"type":"integer","format":"int64","description":"组件ID"}` | 未列为必填 | 组件ID |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `css` | `{"type":"string","description":"元素样式"}` | 未列为必填 | 元素样式 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `drawType` | `{"type":"string","description":"渲染方式"}` | 未列为必填 | 渲染方式 |
| `elementCategory` | `{"type":"string","description":"元素分类"}` | 未列为必填 | 元素分类 |
| `elementCode` | `{"type":"string","description":"元素编码"}` | 未列为必填 | 元素编码 |
| `ext` | `{"type":"string","description":"扩展字段"}` | 未列为必填 | 扩展字段 |
| `iconPath` | `{"type":"string","description":"图标地址"}` | 未列为必填 | 图标地址 |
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
    "chartElementId": {
      "type": "integer",
      "format": "int64",
      "description": "组件元素ID"
    },
    "chartElementName": {
      "type": "string",
      "description": "组件元素名称"
    },
    "chartId": {
      "type": "integer",
      "format": "int64",
      "description": "组件ID"
    },
    "createdAt": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "css": {
      "type": "string",
      "description": "元素样式"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "drawType": {
      "type": "string",
      "description": "渲染方式"
    },
    "elementCategory": {
      "type": "string",
      "description": "元素分类"
    },
    "elementCode": {
      "type": "string",
      "description": "元素编码"
    },
    "ext": {
      "type": "string",
      "description": "扩展字段"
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
  "title": "组件元素表"
}
```

<a id="schema-54787191d18c"></a>
## 菜单-画布-指标关联关系表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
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
    }
  },
  "title": "菜单-画布-指标关联关系表"
}
```

<a id="schema-da93645fc59a"></a>
## 菜单表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `applicationId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"originalRef":"菜单表","$ref":"#/definitions/菜单表"}}`<br>模型：[菜单表](../models/other.md#schema-da93645fc59a) | 未列为必填 | 未声明 |
| `component` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `gndm` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isCache` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isFrame` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `orderNum` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `path` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `perms` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `visible` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "applicationId": {
      "type": "string"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "菜单表",
        "$ref": "#/definitions/菜单表"
      }
    },
    "component": {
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
    "gndm": {
      "type": "string"
    },
    "icon": {
      "type": "string"
    },
    "isCache": {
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
    "isFrame": {
      "type": "string"
    },
    "map": {
      "type": "object"
    },
    "menuId": {
      "type": "string"
    },
    "menuName": {
      "type": "string"
    },
    "menuType": {
      "type": "string"
    },
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "orderNum": {
      "type": "integer",
      "format": "int32"
    },
    "orgId": {
      "type": "string"
    },
    "parentId": {
      "type": "string"
    },
    "parentName": {
      "type": "string"
    },
    "path": {
      "type": "string"
    },
    "perms": {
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
    "status": {
      "type": "string"
    },
    "visible": {
      "type": "string"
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
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `roleId` | `{"type":"integer","format":"int64","description":"角色ID"}` | 未列为必填 | 角色ID |
| `roleKey` | `{"type":"string","description":"角色权限字符串"}` | 未列为必填 | 角色权限字符串 |
| `roleName` | `{"type":"string","description":"角色名称"}` | 未列为必填 | 角色名称 |
| `roleSystemName` | `{"type":"string","description":"角色权限字符串"}` | 未列为必填 | 角色权限字符串 |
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
    "modifiedAt": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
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
    "roleSystemName": {
      "type": "string",
      "description": "角色权限字符串"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    }
  },
  "title": "角色信息表"
}
```
