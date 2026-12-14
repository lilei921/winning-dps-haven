# Schema 模型：B

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-d20cdc5be0ad"></a>
## BiScheduleInstance

说明：统一调度执行实例

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `durationMs` | `{"type":"integer","format":"int64","description":"执行耗时（毫秒）"}` | 未列为必填 | 执行耗时（毫秒） |
| `endTime` | `{"type":"string","format":"date-time","description":"结束时间"}` | 未列为必填 | 结束时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `instanceStatus` | `{"type":"integer","format":"int32","description":"实例状态：1执行中、2成功、3失败、4超时"}` | 未列为必填 | 实例状态：1执行中、2成功、3失败、4超时 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `jobCode` | `{"type":"string","description":"任务编码"}` | 未列为必填 | 任务编码 |
| `jobId` | `{"type":"integer","format":"int64","description":"任务ID"}` | 未列为必填 | 任务ID |
| `jobName` | `{"type":"string","description":"任务名称"}` | 未列为必填 | 任务名称 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultMessage` | `{"type":"string","description":"执行结果信息"}` | 未列为必填 | 执行结果信息 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `startTime` | `{"type":"string","format":"date-time","description":"开始时间"}` | 未列为必填 | 开始时间 |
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
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "instanceStatus": {
      "type": "integer",
      "format": "int32",
      "description": "实例状态：1执行中、2成功、3失败、4超时"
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
    "jobCode": {
      "type": "string",
      "description": "任务编码"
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
    "resultMessage": {
      "type": "string",
      "description": "执行结果信息"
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
    "triggerType": {
      "type": "integer",
      "format": "int32",
      "description": "触发方式：1定时、2手动"
    }
  },
  "title": "BiScheduleInstance",
  "description": "统一调度执行实例"
}
```

<a id="schema-8b996d1d87f0"></a>
## BiScheduleJob

说明：统一调度任务

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createdAt` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `cronExpression` | `{"type":"string","description":"cron 表达式"}` | 未列为必填 | cron 表达式 |
| `deletedAt` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `handlerCode` | `{"type":"string","description":"任务处理器编码"}` | 未列为必填 | 任务处理器编码 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `jobCode` | `{"type":"string","description":"任务编码"}` | 未列为必填 | 任务编码 |
| `jobName` | `{"type":"string","description":"任务名称"}` | 未列为必填 | 任务名称 |
| `jobParams` | `{"type":"string","description":"任务参数"}` | 未列为必填 | 任务参数 |
| `jobStatus` | `{"type":"integer","format":"int32","description":"任务状态：1启用、0停用"}` | 未列为必填 | 任务状态：1启用、0停用 |
| `lastMessage` | `{"type":"string","description":"上次执行信息"}` | 未列为必填 | 上次执行信息 |
| `lastRunAt` | `{"type":"string","format":"date-time","description":"上次执行时间"}` | 未列为必填 | 上次执行时间 |
| `lastStatus` | `{"type":"integer","format":"int32","description":"上次执行状态"}` | 未列为必填 | 上次执行状态 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `modifiedAt` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeoutMinutes` | `{"type":"integer","format":"int32","description":"超时时间（分钟）"}` | 未列为必填 | 超时时间（分钟） |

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
    "cronExpression": {
      "type": "string",
      "description": "cron 表达式"
    },
    "deletedAt": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "handlerCode": {
      "type": "string",
      "description": "任务处理器编码"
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
    "jobCode": {
      "type": "string",
      "description": "任务编码"
    },
    "jobName": {
      "type": "string",
      "description": "任务名称"
    },
    "jobParams": {
      "type": "string",
      "description": "任务参数"
    },
    "jobStatus": {
      "type": "integer",
      "format": "int32",
      "description": "任务状态：1启用、0停用"
    },
    "lastMessage": {
      "type": "string",
      "description": "上次执行信息"
    },
    "lastRunAt": {
      "type": "string",
      "format": "date-time",
      "description": "上次执行时间"
    },
    "lastStatus": {
      "type": "integer",
      "format": "int32",
      "description": "上次执行状态"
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
    "timeoutMinutes": {
      "type": "integer",
      "format": "int32",
      "description": "超时时间（分钟）"
    }
  },
  "title": "BiScheduleJob",
  "description": "统一调度任务"
}
```

<a id="schema-694469fcf9e1"></a>
## BostonDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `analysisType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dataX` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `dataY` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `endDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalSoids` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorGatherIndexId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDateKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `statisticDims` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `statisticPeriod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `xname` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `yname` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "analysisType": {
      "type": "string"
    },
    "dataX": {
      "type": "object"
    },
    "dataY": {
      "type": "object"
    },
    "endDateKey": {
      "type": "string"
    },
    "hospitalSoids": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorGatherIndexId": {
      "type": "string"
    },
    "startDateKey": {
      "type": "string"
    },
    "statisticDims": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "statisticPeriod": {
      "type": "string"
    },
    "xname": {
      "type": "string"
    },
    "yname": {
      "type": "string"
    }
  },
  "title": "BostonDto"
}
```
