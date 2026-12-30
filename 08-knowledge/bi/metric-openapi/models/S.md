# Schema 模型：S

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-eba5b3d9ced5"></a>
## SaveDomainIndicatorsReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `domainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `domainType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorList` | `{"type":"array","items":{"originalRef":"DomainIndicator","$ref":"#/definitions/DomainIndicator"}}`<br>模型：[DomainIndicator](../models/D.md#schema-7a51a76711f0) | 未列为必填 | 未声明 |
| `operType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "domainId": {
      "type": "integer",
      "format": "int64"
    },
    "domainType": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorList": {
      "type": "array",
      "items": {
        "originalRef": "DomainIndicator",
        "$ref": "#/definitions/DomainIndicator"
      }
    },
    "operType": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SaveDomainIndicatorsReq"
}
```

<a id="schema-89cb1992cad7"></a>
## SaveIncrementSqlReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `incrementSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "incrementSql": {
      "type": "string"
    },
    "tableId": {
      "type": "integer",
      "format": "int64"
    }
  },
  "title": "SaveIncrementSqlReq"
}
```

<a id="schema-f8037aacea19"></a>
## SaveIndicatorDomain

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainIds` | `{"type":"array","description":"选择的 规范域/管理域的id数组","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 选择的 规范域/管理域的id数组 |
| `domainType` | `{"type":"integer","format":"int32","description":"1规范域 2管理域"}` | 未列为必填 | 1规范域 2管理域 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStandName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "domainIds": {
      "type": "array",
      "description": "选择的 规范域/管理域的id数组",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "domainType": {
      "type": "integer",
      "format": "int32",
      "description": "1规范域 2管理域"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorStandName": {
      "type": "string"
    }
  },
  "title": "SaveIndicatorDomain"
}
```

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

<a id="schema-3343721682be"></a>
## SaveIndicatorStandardNameReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `standardName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "domainId": {
      "type": "integer",
      "format": "int64"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "standardName": {
      "type": "string"
    }
  },
  "title": "SaveIndicatorStandardNameReq"
}
```

<a id="schema-1132d7dc4987"></a>
## SaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deletedDetailIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `detailList` | `{"type":"array","items":{"originalRef":"IndicatorInfoDetailReq","$ref":"#/definitions/IndicatorInfoDetailReq"}}`<br>模型：[IndicatorInfoDetailReq](../models/I.md#schema-81533a6ed419) | 未列为必填 | 未声明 |
| `indicator` | `{"originalRef":"IndicatorInfoNewReq","$ref":"#/definitions/IndicatorInfoNewReq"}`<br>模型：[IndicatorInfoNewReq](../models/I.md#schema-3111463e2393) | 未列为必填 | 未声明 |
| `normal` | `{"originalRef":"IndicatorDrillDownReq","$ref":"#/definitions/IndicatorDrillDownReq"}`<br>模型：[IndicatorDrillDownReq](../models/I.md#schema-993d8967e5ac) | 未列为必填 | 未声明 |
| `realtime` | `{"originalRef":"AppIndicatorDrillDownConfig","$ref":"#/definitions/AppIndicatorDrillDownConfig"}`<br>模型：[AppIndicatorDrillDownConfig](../models/A.md#schema-9912e2c3158b) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deletedDetailIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "detailList": {
      "type": "array",
      "items": {
        "originalRef": "IndicatorInfoDetailReq",
        "$ref": "#/definitions/IndicatorInfoDetailReq"
      }
    },
    "indicator": {
      "originalRef": "IndicatorInfoNewReq",
      "$ref": "#/definitions/IndicatorInfoNewReq"
    },
    "normal": {
      "originalRef": "IndicatorDrillDownReq",
      "$ref": "#/definitions/IndicatorDrillDownReq"
    },
    "realtime": {
      "originalRef": "AppIndicatorDrillDownConfig",
      "$ref": "#/definitions/AppIndicatorDrillDownConfig"
    }
  },
  "title": "SaveReq"
}
```

<a id="schema-facb787e525d"></a>
## SaveTargetIndicatorsReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `calculateType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `configIdList` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `dimMappingId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimYear` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorList` | `{"type":"array","items":{"originalRef":"TargetCaliber","$ref":"#/definitions/TargetCaliber"}}`<br>模型：[TargetCaliber](../models/T.md#schema-565ee1f19838) | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `operType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "calculateType": {
      "type": "integer",
      "format": "int32"
    },
    "configIdList": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "dimMappingId": {
      "type": "integer",
      "format": "int64"
    },
    "dimYear": {
      "type": "string"
    },
    "indicatorIds": {
      "type": "string"
    },
    "indicatorList": {
      "type": "array",
      "items": {
        "originalRef": "TargetCaliber",
        "$ref": "#/definitions/TargetCaliber"
      }
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "operType": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SaveTargetIndicatorsReq"
}
```

<a id="schema-771e28a0ad9b"></a>
## SaveThemeIndicatorReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `chapterCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `indicatorStandardNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `standardIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `themeId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCodes": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "chapterCode": {
      "type": "string"
    },
    "indicatorIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "indicatorStandardNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "standardIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "themeId": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SaveThemeIndicatorReq"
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

<a id="schema-406ca65876b3"></a>
## ScoreBatchRerunReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `runFlag` | `{"type":"string","description":"运行方式 1全量重跑 2跳过成功节点 3仅重跑失败节点"}` | 未列为必填 | 运行方式 1全量重跑 2跳过成功节点 3仅重跑失败节点 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "runFlag": {
      "type": "string",
      "description": "运行方式 1全量重跑 2跳过成功节点 3仅重跑失败节点"
    }
  },
  "title": "ScoreBatchRerunReq"
}
```

<a id="schema-8459c853db7c"></a>
## ScoreBatchRunReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createUserAccount` | `{"type":"string","description":"触发人账号"}` | 未列为必填 | 触发人账号 |
| `createUserName` | `{"type":"string","description":"触发人姓名"}` | 未列为必填 | 触发人姓名 |
| `hospitalKeys` | `{"type":"array","description":"指定院区清单，-1 表示全院","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 指定院区清单，-1 表示全院 |
| `hospitalScope` | `{"type":"integer","format":"int32","description":"院区范围 1全部院区(含全院) 2指定院区"}` | 未列为必填 | 院区范围 1全部院区(含全院) 2指定院区 |
| `parallelSize` | `{"type":"integer","format":"int32","description":"并行度，缺省取配置值"}` | 未列为必填 | 并行度，缺省取配置值 |
| `rerunFromBatchNo` | `{"type":"string","description":"重跑来源批次号"}` | 未列为必填 | 重跑来源批次号 |
| `runFlag` | `{"type":"string","description":"运行方式 1全量重跑 2跳过成功 3仅重跑失败"}` | 未列为必填 | 运行方式 1全量重跑 2跳过成功 3仅重跑失败 |
| `schemeId` | `{"type":"integer","format":"int64","description":"评分方案ID"}` | 未列为必填 | 评分方案ID |
| `statPeriod` | `{"type":"string","description":"统计期 yyyy-MM"}` | 未列为必填 | 统计期 yyyy-MM |
| `triggerType` | `{"type":"string","description":"触发方式 1定时 2手动 3接口回调"}` | 未列为必填 | 触发方式 1定时 2手动 3接口回调 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createUserAccount": {
      "type": "string",
      "description": "触发人账号"
    },
    "createUserName": {
      "type": "string",
      "description": "触发人姓名"
    },
    "hospitalKeys": {
      "type": "array",
      "description": "指定院区清单，-1 表示全院",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "hospitalScope": {
      "type": "integer",
      "format": "int32",
      "description": "院区范围 1全部院区(含全院) 2指定院区"
    },
    "parallelSize": {
      "type": "integer",
      "format": "int32",
      "description": "并行度，缺省取配置值"
    },
    "rerunFromBatchNo": {
      "type": "string",
      "description": "重跑来源批次号"
    },
    "runFlag": {
      "type": "string",
      "description": "运行方式 1全量重跑 2跳过成功 3仅重跑失败"
    },
    "schemeId": {
      "type": "integer",
      "format": "int64",
      "description": "评分方案ID"
    },
    "statPeriod": {
      "type": "string",
      "description": "统计期 yyyy-MM"
    },
    "triggerType": {
      "type": "string",
      "description": "触发方式 1定时 2手动 3接口回调"
    }
  },
  "title": "ScoreBatchRunReq"
}
```

<a id="schema-590235f47b62"></a>
## ScoreNodeSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径编码（留空取默认口径）"}` | 未列为必填 | 口径编码（留空取默认口径） |
| `dataStatus` | `{"type":"integer","format":"int32","description":"数据状态 0未配置 1已配置 2已完成"}` | 未列为必填 | 数据状态 0未配置 1已配置 2已完成 |
| `id` | `{"type":"integer","format":"int64","description":"节点ID（新增留空）"}` | 未列为必填 | 节点ID（新增留空） |
| `indicatorId` | `{"type":"string","description":"指标编码（指标节点必填）"}` | 未列为必填 | 指标编码（指标节点必填） |
| `nodeCode` | `{"type":"string","description":"节点编码（方案内唯一）"}` | 未列为必填 | 节点编码（方案内唯一） |
| `nodeName` | `{"type":"string","description":"节点名称（指标节点留空）"}` | 未列为必填 | 节点名称（指标节点留空） |
| `nodeType` | `{"type":"integer","format":"int32","description":"节点类型 1专题 2模块 3指标"}` | 未列为必填 | 节点类型 1专题 2模块 3指标 |
| `parentId` | `{"type":"integer","format":"int64","description":"父节点ID，专题为 null"}` | 未列为必填 | 父节点ID，专题为 null |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `schemeId` | `{"type":"integer","format":"int64","description":"所属方案ID"}` | 未列为必填 | 所属方案ID |
| `sortNo` | `{"type":"integer","format":"int32","description":"同级排序"}` | 未列为必填 | 同级排序 |
| `weight` | `{"type":"number","description":"权重（百分数）"}` | 未列为必填 | 权重（百分数） |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径编码（留空取默认口径）"
    },
    "dataStatus": {
      "type": "integer",
      "format": "int32",
      "description": "数据状态 0未配置 1已配置 2已完成"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID（新增留空）"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码（指标节点必填）"
    },
    "nodeCode": {
      "type": "string",
      "description": "节点编码（方案内唯一）"
    },
    "nodeName": {
      "type": "string",
      "description": "节点名称（指标节点留空）"
    },
    "nodeType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型 1专题 2模块 3指标"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父节点ID，专题为 null"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "schemeId": {
      "type": "integer",
      "format": "int64",
      "description": "所属方案ID"
    },
    "sortNo": {
      "type": "integer",
      "format": "int32",
      "description": "同级排序"
    },
    "weight": {
      "type": "number",
      "description": "权重（百分数）"
    }
  },
  "title": "ScoreNodeSaveReq"
}
```

<a id="schema-093b14fea5a7"></a>
## ScoreRuleSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `hospitalKey` | `{"type":"integer","format":"int64","description":"院区代理键，-1 通用规则"}` | 未列为必填 | 院区代理键，-1 通用规则 |
| `id` | `{"type":"integer","format":"int64","description":"规则ID（新增留空）"}` | 未列为必填 | 规则ID（新增留空） |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `lowerValue` | `{"type":"number","description":"区间下限值 L"}` | 未列为必填 | 区间下限值 L |
| `nodeId` | `{"type":"integer","format":"int64","description":"指标节点ID"}` | 未列为必填 | 指标节点ID |
| `schemeId` | `{"type":"integer","format":"int64","description":"所属方案ID"}` | 未列为必填 | 所属方案ID |
| `scoreMode` | `{"type":"string","description":"评分模式 A/B/C"}` | 未列为必填 | 评分模式 A/B/C |
| `status` | `{"type":"integer","format":"int32","description":"状态 0停用 1启用"}` | 未列为必填 | 状态 0停用 1启用 |
| `targetValue` | `{"type":"number","description":"目标值 T"}` | 未列为必填 | 目标值 T |
| `upperValue` | `{"type":"number","description":"区间上限值 U"}` | 未列为必填 | 区间上限值 U |
| `zeroLowerValue` | `{"type":"number","description":"下限零分值 ZL"}` | 未列为必填 | 下限零分值 ZL |
| `zeroUpperValue` | `{"type":"number","description":"上限零分值 ZU"}` | 未列为必填 | 上限零分值 ZU |
| `zeroValue` | `{"type":"number","description":"零分值 Z"}` | 未列为必填 | 零分值 Z |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "院区代理键，-1 通用规则"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "规则ID（新增留空）"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
    },
    "lowerValue": {
      "type": "number",
      "description": "区间下限值 L"
    },
    "nodeId": {
      "type": "integer",
      "format": "int64",
      "description": "指标节点ID"
    },
    "schemeId": {
      "type": "integer",
      "format": "int64",
      "description": "所属方案ID"
    },
    "scoreMode": {
      "type": "string",
      "description": "评分模式 A/B/C"
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "状态 0停用 1启用"
    },
    "targetValue": {
      "type": "number",
      "description": "目标值 T"
    },
    "upperValue": {
      "type": "number",
      "description": "区间上限值 U"
    },
    "zeroLowerValue": {
      "type": "number",
      "description": "下限零分值 ZL"
    },
    "zeroUpperValue": {
      "type": "number",
      "description": "上限零分值 ZU"
    },
    "zeroValue": {
      "type": "number",
      "description": "零分值 Z"
    }
  },
  "title": "ScoreRuleSaveReq"
}
```

<a id="schema-dcfbfe9a6449"></a>
## ScoreSchemeSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `effectiveDate` | `{"type":"string","description":"生效日期 yyyy-MM-dd"}` | 未列为必填 | 生效日期 yyyy-MM-dd |
| `expireDate` | `{"type":"string","description":"失效日期 yyyy-MM-dd"}` | 未列为必填 | 失效日期 yyyy-MM-dd |
| `id` | `{"type":"integer","format":"int64","description":"方案ID（新增留空）"}` | 未列为必填 | 方案ID（新增留空） |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `schemeCode` | `{"type":"string","description":"方案编码"}` | 未列为必填 | 方案编码 |
| `schemeName` | `{"type":"string","description":"方案名称"}` | 未列为必填 | 方案名称 |
| `statPeriodType` | `{"type":"string","description":"统计周期类型 month/quarter/year"}` | 未列为必填 | 统计周期类型 month/quarter/year |
| `status` | `{"type":"integer","format":"int32","description":"状态 0草稿 1启用 2停用"}` | 未列为必填 | 状态 0草稿 1启用 2停用 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "effectiveDate": {
      "type": "string",
      "description": "生效日期 yyyy-MM-dd"
    },
    "expireDate": {
      "type": "string",
      "description": "失效日期 yyyy-MM-dd"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "方案ID（新增留空）"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "schemeCode": {
      "type": "string",
      "description": "方案编码"
    },
    "schemeName": {
      "type": "string",
      "description": "方案名称"
    },
    "statPeriodType": {
      "type": "string",
      "description": "统计周期类型 month/quarter/year"
    },
    "status": {
      "type": "integer",
      "format": "int32",
      "description": "状态 0草稿 1启用 2停用"
    }
  },
  "title": "ScoreSchemeSaveReq"
}
```

<a id="schema-6b31ce05217c"></a>
## ScoreTrialReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `currentValue` | `{"type":"number","description":"本期值 x"}` | 未列为必填 | 本期值 x |
| `lowerValue` | `{"type":"number","description":"区间下限值 L"}` | 未列为必填 | 区间下限值 L |
| `scoreMode` | `{"type":"string","description":"评分模式 A/B/C"}` | 未列为必填 | 评分模式 A/B/C |
| `targetValue` | `{"type":"number","description":"目标值 T"}` | 未列为必填 | 目标值 T |
| `upperValue` | `{"type":"number","description":"区间上限值 U"}` | 未列为必填 | 区间上限值 U |
| `zeroLowerValue` | `{"type":"number","description":"下限零分值 ZL"}` | 未列为必填 | 下限零分值 ZL |
| `zeroUpperValue` | `{"type":"number","description":"上限零分值 ZU"}` | 未列为必填 | 上限零分值 ZU |
| `zeroValue` | `{"type":"number","description":"零分值 Z"}` | 未列为必填 | 零分值 Z |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "currentValue": {
      "type": "number",
      "description": "本期值 x"
    },
    "lowerValue": {
      "type": "number",
      "description": "区间下限值 L"
    },
    "scoreMode": {
      "type": "string",
      "description": "评分模式 A/B/C"
    },
    "targetValue": {
      "type": "number",
      "description": "目标值 T"
    },
    "upperValue": {
      "type": "number",
      "description": "区间上限值 U"
    },
    "zeroLowerValue": {
      "type": "number",
      "description": "下限零分值 ZL"
    },
    "zeroUpperValue": {
      "type": "number",
      "description": "上限零分值 ZU"
    },
    "zeroValue": {
      "type": "number",
      "description": "零分值 Z"
    }
  },
  "title": "ScoreTrialReq"
}
```

<a id="schema-d2b424ed92de"></a>
## ScoreWeightItem

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `nodeId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `weight` | `{"type":"number","description":"权重（百分数，同父节点下合计 100）"}` | 未列为必填 | 权重（百分数，同父节点下合计 100） |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "nodeId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "weight": {
      "type": "number",
      "description": "权重（百分数，同父节点下合计 100）"
    }
  },
  "title": "ScoreWeightItem"
}
```

<a id="schema-d145b5412e93"></a>
## ScoreWeightSaveReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `activate` | `{"type":"boolean","description":"生成新版本时是否直接启用该新版本"}` | 未列为必填 | 生成新版本时是否直接启用该新版本 |
| `newVersion` | `{"type":"boolean","description":"是否复制生成新版本方案，默认 false：直接更新当前版本的节点权重"}` | 未列为必填 | 是否复制生成新版本方案，默认 false：直接更新当前版本的节点权重 |
| `weights` | `{"type":"array","description":"待保存的权重列表","items":{"originalRef":"ScoreWeightItem","$ref":"#/definitions/ScoreWeightItem"}}`<br>模型：[ScoreWeightItem](../models/S.md#schema-d2b424ed92de) | 未列为必填 | 待保存的权重列表 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "activate": {
      "type": "boolean",
      "description": "生成新版本时是否直接启用该新版本"
    },
    "newVersion": {
      "type": "boolean",
      "description": "是否复制生成新版本方案，默认 false：直接更新当前版本的节点权重"
    },
    "weights": {
      "type": "array",
      "description": "待保存的权重列表",
      "items": {
        "originalRef": "ScoreWeightItem",
        "$ref": "#/definitions/ScoreWeightItem"
      }
    }
  },
  "title": "ScoreWeightSaveReq"
}
```

<a id="schema-65e2e5f9ce69"></a>
## ScreenIndicatorExportReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuLevel1Name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuLevel2Name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "endTime": {
      "type": "string"
    },
    "menuLevel1Name": {
      "type": "string"
    },
    "menuLevel2Name": {
      "type": "string"
    },
    "startTime": {
      "type": "string"
    }
  },
  "title": "ScreenIndicatorExportReq"
}
```

<a id="schema-62709c9127c3"></a>
## SelectionReqDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `archiveId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `detailId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `diffInfoId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `questionInfo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `selectType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "archiveId": {
      "type": "integer",
      "format": "int64"
    },
    "detailId": {
      "type": "integer",
      "format": "int64"
    },
    "diffInfoId": {
      "type": "integer",
      "format": "int64"
    },
    "questionInfo": {
      "type": "string"
    },
    "selectType": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SelectionReqDto"
}
```

<a id="schema-21309e7d3455"></a>
## SqlPreviewReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `businessDomainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `calculationType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberEndTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberStartTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependIndex` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimFilterType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimKeyMap` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimTableKj` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimension` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factMeasure` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `factTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKeys` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isSupplement` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `measureWayCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pubCaliberPhaseFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `sm` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlWhere` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "businessDomainId": {
      "type": "integer",
      "format": "int64"
    },
    "calculationType": {
      "type": "string"
    },
    "caliberEndTime": {
      "type": "string"
    },
    "caliberStartTime": {
      "type": "string"
    },
    "dependIndex": {
      "type": "string"
    },
    "dimFilterType": {
      "type": "string"
    },
    "dimKey": {
      "type": "string"
    },
    "dimKeyMap": {
      "type": "string"
    },
    "dimTableKj": {
      "type": "string"
    },
    "dimTableName": {
      "type": "string"
    },
    "dimension": {
      "type": "string"
    },
    "factMeasure": {
      "type": "string"
    },
    "factTable": {
      "type": "string"
    },
    "hospitalKeys": {
      "type": "string"
    },
    "indicatorId": {
      "type": "string"
    },
    "isSupplement": {
      "type": "integer",
      "format": "int32"
    },
    "measureWayCode": {
      "type": "string"
    },
    "pubCaliberPhaseFlag": {
      "type": "integer",
      "format": "int32"
    },
    "sm": {
      "type": "string"
    },
    "sqlWhere": {
      "type": "string"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "SqlPreviewReq"
}
```

<a id="schema-4b7ddb3ac511"></a>
## SupplementDataReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dataIndex` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `fm` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `fmIndicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fz` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `fzId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `fzIndicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementYear` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dataIndex": {
      "type": "integer",
      "format": "int32"
    },
    "deptKey": {
      "type": "integer",
      "format": "int32"
    },
    "fm": {
      "type": "string"
    },
    "fmId": {
      "type": "integer",
      "format": "int64"
    },
    "fmIndicatorId": {
      "type": "string"
    },
    "fz": {
      "type": "string"
    },
    "fzId": {
      "type": "integer",
      "format": "int64"
    },
    "fzIndicatorId": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "supplementYear": {
      "type": "string"
    }
  },
  "title": "SupplementDataReq"
}
```

<a id="schema-079118b58cc6"></a>
## SupplementDetailReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dataIndex` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deptKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementYear` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dataIndex": {
      "type": "integer",
      "format": "int32"
    },
    "deptKey": {
      "type": "integer",
      "format": "int32"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorId": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "supplementYear": {
      "type": "string"
    }
  },
  "title": "SupplementDetailReq"
}
```

<a id="schema-2fddb3559224"></a>
## SupplementQueryReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementFrequency` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `supplementYear` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deptKey": {
      "type": "integer",
      "format": "int32"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32"
    },
    "indicatorId": {
      "type": "string"
    },
    "supplementFrequency": {
      "type": "string"
    },
    "supplementYear": {
      "type": "string"
    }
  },
  "title": "SupplementQueryReq"
}
```

<a id="schema-30ff35d6fe26"></a>
## SupplementVerifyReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dim1Key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim1Values` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2Key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dim2Values` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `endDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `searchName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `startDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dim1Key": {
      "type": "string"
    },
    "dim1Values": {
      "type": "string"
    },
    "dim2Key": {
      "type": "string"
    },
    "dim2Values": {
      "type": "string"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "endDate": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "searchName": {
      "type": "string"
    },
    "startDate": {
      "type": "string"
    },
    "status": {
      "type": "integer",
      "format": "int32"
    },
    "type": {
      "type": "string"
    }
  },
  "title": "SupplementVerifyReq"
}
```
