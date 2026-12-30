# Schema 模型：other

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-954f35032df3"></a>
## 从画布解析映射请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 是 | 画布ID |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "screenId"
  ],
  "properties": {
    "screenId": {
      "type": "integer",
      "format": "int64",
      "description": "画布ID"
    }
  },
  "title": "从画布解析映射请求"
}
```

<a id="schema-f07d17507f0d"></a>
## 保存全部指标审核角色分配请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `firstReviewJsdm` | `{"type":"string","description":"一级审核角色代码"}` | 未列为必填 | 一级审核角色代码 |
| `firstReviewJsmc` | `{"type":"string","description":"一级审核角色名称"}` | 未列为必填 | 一级审核角色名称 |
| `firstReviewRoleId` | `{"type":"string","description":"一级审核角色ID"}` | 未列为必填 | 一级审核角色ID |
| `secondReviewJsdm` | `{"type":"string","description":"二级审核角色代码"}` | 未列为必填 | 二级审核角色代码 |
| `secondReviewJsmc` | `{"type":"string","description":"二级审核角色名称"}` | 未列为必填 | 二级审核角色名称 |
| `secondReviewRoleId` | `{"type":"string","description":"二级审核角色ID"}` | 未列为必填 | 二级审核角色ID |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "firstReviewJsdm": {
      "type": "string",
      "description": "一级审核角色代码"
    },
    "firstReviewJsmc": {
      "type": "string",
      "description": "一级审核角色名称"
    },
    "firstReviewRoleId": {
      "type": "string",
      "description": "一级审核角色ID"
    },
    "secondReviewJsdm": {
      "type": "string",
      "description": "二级审核角色代码"
    },
    "secondReviewJsmc": {
      "type": "string",
      "description": "二级审核角色名称"
    },
    "secondReviewRoleId": {
      "type": "string",
      "description": "二级审核角色ID"
    }
  },
  "title": "保存全部指标审核角色分配请求"
}
```

<a id="schema-f6a960d31536"></a>
## 全院目标值

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"integer","format":"int64","description":"科室key"}` | 未列为必填 | 科室key |
| `deptName` | `{"type":"string","description":"科室名称"}` | 未列为必填 | 科室名称 |
| `dimMonth` | `{"type":"string","format":"date","description":"月度(YYYY-01-01)"}` | 未列为必填 | 月度(YYYY-01-01) |
| `dimYear` | `{"type":"string","format":"date"}` | 未列为必填 | 未声明 |
| `domainRuleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院key"}` | 未列为必填 | 医院key |
| `hospitalName` | `{"type":"string","description":"医院名称"}` | 未列为必填 | 医院名称 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `targetValue` | `{"type":"number","format":"double","description":"目标值"}` | 未列为必填 | 目标值 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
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
    "deptKey": {
      "type": "integer",
      "format": "int64",
      "description": "科室key"
    },
    "deptName": {
      "type": "string",
      "description": "科室名称"
    },
    "dimMonth": {
      "type": "string",
      "format": "date",
      "description": "月度(YYYY-01-01)"
    },
    "dimYear": {
      "type": "string",
      "format": "date"
    },
    "domainRuleCode": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院key"
    },
    "hospitalName": {
      "type": "string",
      "description": "医院名称"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "targetValue": {
      "type": "number",
      "format": "double",
      "description": "目标值"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "全院目标值"
}
```

<a id="schema-d900967f9a50"></a>
## 全院目标值_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径编码"}` | 未列为必填 | 口径编码 |
| `ceilingValue` | `{"type":"number","format":"double","description":"上限值"}` | 未列为必填 | 上限值 |
| `configId` | `{"type":"integer","format":"int64","description":"配置表id"}` | 未列为必填 | 配置表id |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dateType` | `{"type":"integer","format":"int32","description":"时间类型"}` | 未列为必填 | 时间类型 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimKey` | `{"type":"integer","format":"int64","description":"维度key"}` | 未列为必填 | 维度key |
| `dimKeys` | `{"type":"string","description":"维度过滤"}` | 未列为必填 | 维度过滤 |
| `dimMappingId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimMonth` | `{"type":"string","format":"date","description":"年度(YYYY-MM-dd)"}` | 未列为必填 | 年度(YYYY-MM-dd) |
| `dimYear` | `{"type":"string","format":"date","description":"年度(YYYY-01-01)"}` | 未列为必填 | 年度(YYYY-01-01) |
| `domainRuleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `floorValue` | `{"type":"number","format":"double","description":"下限值"}` | 未列为必填 | 下限值 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院key"}` | 未列为必填 | 医院key |
| `hospitalName` | `{"type":"string","description":"医院名称"}` | 未列为必填 | 医院名称 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `parentCaliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `referValue` | `{"type":"number","format":"double","description":"参考值"}` | 未列为必填 | 参考值 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `targetValue` | `{"type":"number","format":"double","description":"目标值"}` | 未列为必填 | 目标值 |
| `themeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径编码"
    },
    "ceilingValue": {
      "type": "number",
      "format": "double",
      "description": "上限值"
    },
    "configId": {
      "type": "integer",
      "format": "int64",
      "description": "配置表id"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dateType": {
      "type": "integer",
      "format": "int32",
      "description": "时间类型"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "deptKey": {
      "type": "integer",
      "format": "int64"
    },
    "dimKey": {
      "type": "integer",
      "format": "int64",
      "description": "维度key"
    },
    "dimKeys": {
      "type": "string",
      "description": "维度过滤"
    },
    "dimMappingId": {
      "type": "integer",
      "format": "int64"
    },
    "dimMonth": {
      "type": "string",
      "format": "date",
      "description": "年度(YYYY-MM-dd)"
    },
    "dimYear": {
      "type": "string",
      "format": "date",
      "description": "年度(YYYY-01-01)"
    },
    "domainRuleCode": {
      "type": "string"
    },
    "floorValue": {
      "type": "number",
      "format": "double",
      "description": "下限值"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院key"
    },
    "hospitalName": {
      "type": "string",
      "description": "医院名称"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
    "parentCaliberCode": {
      "type": "string"
    },
    "referValue": {
      "type": "number",
      "format": "double",
      "description": "参考值"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "targetValue": {
      "type": "number",
      "format": "double",
      "description": "目标值"
    },
    "themeCode": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "全院目标值_1"
}
```

<a id="schema-515cdbaa93a3"></a>
## 全院目标值_2

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `deptKey` | `{"type":"integer","format":"int64","description":"科室key"}` | 未列为必填 | 科室key |
| `deptName` | `{"type":"string","description":"科室名称"}` | 未列为必填 | 科室名称 |
| `dimYear` | `{"type":"string","format":"date","description":"年度(YYYY-01-01)"}` | 未列为必填 | 年度(YYYY-01-01) |
| `domainRuleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院key"}` | 未列为必填 | 医院key |
| `hospitalName` | `{"type":"string","description":"医院名称"}` | 未列为必填 | 医院名称 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `targetValue` | `{"type":"number","format":"double","description":"目标值"}` | 未列为必填 | 目标值 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "deptKey": {
      "type": "integer",
      "format": "int64",
      "description": "科室key"
    },
    "deptName": {
      "type": "string",
      "description": "科室名称"
    },
    "dimYear": {
      "type": "string",
      "format": "date",
      "description": "年度(YYYY-01-01)"
    },
    "domainRuleCode": {
      "type": "string"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院key"
    },
    "hospitalName": {
      "type": "string",
      "description": "医院名称"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "searchKeyWord": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "targetValue": {
      "type": "number",
      "format": "double",
      "description": "目标值"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "全院目标值_2"
}
```

<a id="schema-eb993c50b536"></a>
## 公共口径主表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicRef` | `{"type":"array","items":{"originalRef":"AppCaliberPublicRef","$ref":"#/definitions/AppCaliberPublicRef"}}`<br>模型：[AppCaliberPublicRef](../models/A.md#schema-4c44a5faab12) | 未列为必填 | 未声明 |
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberPublicType` | `{"type":"integer","format":"int32","description":"公共口径分类(1 基于业务，2基于维度)"}` | 未列为必填 | 公共口径分类(1 基于业务，2基于维度) |
| `children` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32","description":"配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"}` | 未列为必填 | 配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 ) |
| `confirmTime` | `{"type":"string","format":"date-time","description":"确认时间"}` | 未列为必填 | 确认时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dveAssociationFlag` | `{"type":"integer","format":"int32","description":"dve关联标识(1关联 2未关联)"}` | 未列为必填 | dve关联标识(1关联 2未关联) |
| `dveIndicatorName` | `{"type":"string","description":"dve对应的指标名称"}` | 未列为必填 | dve对应的指标名称 |
| `dveReqParams` | `{"type":"string","description":"dve请求参数"}` | 未列为必填 | dve请求参数 |
| `dveRespParams` | `{"type":"string","description":"dve响应参数"}` | 未列为必填 | dve响应参数 |
| `dveTableNames` | `{"type":"string","description":"dve涉及到的表(多个逗号,分割),供数据开发跑数据用"}` | 未列为必填 | dve涉及到的表(多个逗号,分割),供数据开发跑数据用 |
| `extendList` | `{"type":"array","items":{"originalRef":"公共口径扩展表_2","$ref":"#/definitions/公共口径扩展表_2"}}`<br>模型：[公共口径扩展表_2](../models/other.md#schema-e7a99a3729a6) | 未列为必填 | 未声明 |
| `firstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `hasRef` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32","description":"节点类型"}` | 未列为必填 | 节点类型 |
| `pid` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `primaryFieldConfig` | `{"type":"string","description":"主键字段json配置"}` | 未列为必填 | 主键字段json配置 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `pubCaliberType` | `{"type":"integer","format":"int32","description":"公共口径类型(0,null配置类，1规则类)"}` | 未列为必填 | 公共口径类型(0,null配置类，1规则类) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultCol` | `{"type":"string","description":"结果列"}` | 未列为必填 | 结果列 |
| `resultColDesc` | `{"type":"string","description":"结果列描述"}` | 未列为必填 | 结果列描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sqlValidateFlag` | `{"type":"integer","format":"int32","description":"sql验证状态(1成功 0失败)"}` | 未列为必填 | sql验证状态(1成功 0失败) |
| `timeField` | `{"type":"string","description":"时间字段(table1.column1)"}` | 未列为必填 | 时间字段(table1.column1) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `viewFlag` | `{"type":"integer","format":"int32","description":"视图标识(1生成视图 0不生成视图)"}` | 未列为必填 | 视图标识(1生成视图 0不生成视图) |
| `viewName` | `{"type":"string","description":"视图名"}` | 未列为必填 | 视图名 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicRef": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberPublicRef",
        "$ref": "#/definitions/AppCaliberPublicRef"
      }
    },
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径分类(1 基于业务，2基于维度)"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32",
      "description": "配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"
    },
    "confirmTime": {
      "type": "string",
      "format": "date-time",
      "description": "确认时间"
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
    "dveAssociationFlag": {
      "type": "integer",
      "format": "int32",
      "description": "dve关联标识(1关联 2未关联)"
    },
    "dveIndicatorName": {
      "type": "string",
      "description": "dve对应的指标名称"
    },
    "dveReqParams": {
      "type": "string",
      "description": "dve请求参数"
    },
    "dveRespParams": {
      "type": "string",
      "description": "dve响应参数"
    },
    "dveTableNames": {
      "type": "string",
      "description": "dve涉及到的表(多个逗号,分割),供数据开发跑数据用"
    },
    "extendList": {
      "type": "array",
      "items": {
        "originalRef": "公共口径扩展表_2",
        "$ref": "#/definitions/公共口径扩展表_2"
      }
    },
    "firstFlag": {
      "type": "boolean"
    },
    "hasRef": {
      "type": "boolean"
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
    "noteType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型"
    },
    "pid": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "primaryFieldConfig": {
      "type": "string",
      "description": "主键字段json配置"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径类型(0,null配置类，1规则类)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "resultCol": {
      "type": "string",
      "description": "结果列"
    },
    "resultColDesc": {
      "type": "string",
      "description": "结果列描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sqlValidateFlag": {
      "type": "integer",
      "format": "int32",
      "description": "sql验证状态(1成功 0失败)"
    },
    "timeField": {
      "type": "string",
      "description": "时间字段(table1.column1)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "viewFlag": {
      "type": "integer",
      "format": "int32",
      "description": "视图标识(1生成视图 0不生成视图)"
    },
    "viewName": {
      "type": "string",
      "description": "视图名"
    }
  },
  "title": "公共口径主表"
}
```

<a id="schema-ea498d85c9c6"></a>
## 公共口径主表_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicRef` | `{"type":"array","items":{"originalRef":"AppCaliberPublicRef","$ref":"#/definitions/AppCaliberPublicRef"}}`<br>模型：[AppCaliberPublicRef](../models/A.md#schema-4c44a5faab12) | 未列为必填 | 未声明 |
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberPublicType` | `{"type":"integer","format":"int32","description":"公共口径分类(1 基于业务，2基于维度)"}` | 未列为必填 | 公共口径分类(1 基于业务，2基于维度) |
| `children` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32","description":"配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"}` | 未列为必填 | 配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 ) |
| `confirmTime` | `{"type":"string","format":"date-time","description":"确认时间"}` | 未列为必填 | 确认时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dveAssociationFlag` | `{"type":"integer","format":"int32","description":"dve关联标识(1关联 2未关联)"}` | 未列为必填 | dve关联标识(1关联 2未关联) |
| `dveIndicatorName` | `{"type":"string","description":"dve对应的指标名称"}` | 未列为必填 | dve对应的指标名称 |
| `dveReqParams` | `{"type":"string","description":"dve请求参数"}` | 未列为必填 | dve请求参数 |
| `dveRespParams` | `{"type":"string","description":"dve响应参数"}` | 未列为必填 | dve响应参数 |
| `dveTableNames` | `{"type":"string","description":"dve涉及到的表(多个逗号,分割),供数据开发跑数据用"}` | 未列为必填 | dve涉及到的表(多个逗号,分割),供数据开发跑数据用 |
| `extendList` | `{"type":"array","items":{"originalRef":"公共口径扩展表_2","$ref":"#/definitions/公共口径扩展表_2"}}`<br>模型：[公共口径扩展表_2](../models/other.md#schema-e7a99a3729a6) | 未列为必填 | 未声明 |
| `firstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `hasRef` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32","description":"节点类型"}` | 未列为必填 | 节点类型 |
| `pid` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `primaryFieldConfig` | `{"type":"string","description":"主键字段json配置"}` | 未列为必填 | 主键字段json配置 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `pubCaliberType` | `{"type":"integer","format":"int32","description":"公共口径类型(0,null配置类，1规则类)"}` | 未列为必填 | 公共口径类型(0,null配置类，1规则类) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultCol` | `{"type":"string","description":"结果列"}` | 未列为必填 | 结果列 |
| `resultColDesc` | `{"type":"string","description":"结果列描述"}` | 未列为必填 | 结果列描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sqlValidateFlag` | `{"type":"integer","format":"int32","description":"sql验证状态(1成功 0失败)"}` | 未列为必填 | sql验证状态(1成功 0失败) |
| `timeField` | `{"type":"string","description":"时间字段(table1.column1)"}` | 未列为必填 | 时间字段(table1.column1) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `viewFlag` | `{"type":"integer","format":"int32","description":"视图标识(1生成视图 0不生成视图)"}` | 未列为必填 | 视图标识(1生成视图 0不生成视图) |
| `viewName` | `{"type":"string","description":"视图名"}` | 未列为必填 | 视图名 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicRef": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberPublicRef",
        "$ref": "#/definitions/AppCaliberPublicRef"
      }
    },
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径分类(1 基于业务，2基于维度)"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32",
      "description": "配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"
    },
    "confirmTime": {
      "type": "string",
      "format": "date-time",
      "description": "确认时间"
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
    "dveAssociationFlag": {
      "type": "integer",
      "format": "int32",
      "description": "dve关联标识(1关联 2未关联)"
    },
    "dveIndicatorName": {
      "type": "string",
      "description": "dve对应的指标名称"
    },
    "dveReqParams": {
      "type": "string",
      "description": "dve请求参数"
    },
    "dveRespParams": {
      "type": "string",
      "description": "dve响应参数"
    },
    "dveTableNames": {
      "type": "string",
      "description": "dve涉及到的表(多个逗号,分割),供数据开发跑数据用"
    },
    "extendList": {
      "type": "array",
      "items": {
        "originalRef": "公共口径扩展表_2",
        "$ref": "#/definitions/公共口径扩展表_2"
      }
    },
    "firstFlag": {
      "type": "boolean"
    },
    "hasRef": {
      "type": "boolean"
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
    "noteType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型"
    },
    "pid": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "primaryFieldConfig": {
      "type": "string",
      "description": "主键字段json配置"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径类型(0,null配置类，1规则类)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "resultCol": {
      "type": "string",
      "description": "结果列"
    },
    "resultColDesc": {
      "type": "string",
      "description": "结果列描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sqlValidateFlag": {
      "type": "integer",
      "format": "int32",
      "description": "sql验证状态(1成功 0失败)"
    },
    "timeField": {
      "type": "string",
      "description": "时间字段(table1.column1)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "viewFlag": {
      "type": "integer",
      "format": "int32",
      "description": "视图标识(1生成视图 0不生成视图)"
    },
    "viewName": {
      "type": "string",
      "description": "视图名"
    }
  },
  "title": "公共口径主表_1"
}
```

<a id="schema-0264c33382cf"></a>
## 公共口径主表_2

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicRef` | `{"type":"array","items":{"originalRef":"AppCaliberPublicRef","$ref":"#/definitions/AppCaliberPublicRef"}}`<br>模型：[AppCaliberPublicRef](../models/A.md#schema-4c44a5faab12) | 未列为必填 | 未声明 |
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberPublicType` | `{"type":"integer","format":"int32","description":"公共口径分类(1 基于业务，2基于维度)"}` | 未列为必填 | 公共口径分类(1 基于业务，2基于维度) |
| `children` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32","description":"配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"}` | 未列为必填 | 配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 ) |
| `confirmTime` | `{"type":"string","format":"date-time","description":"确认时间"}` | 未列为必填 | 确认时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dveAssociationFlag` | `{"type":"integer","format":"int32","description":"dve关联标识(1关联 2未关联)"}` | 未列为必填 | dve关联标识(1关联 2未关联) |
| `dveIndicatorName` | `{"type":"string","description":"dve对应的指标名称"}` | 未列为必填 | dve对应的指标名称 |
| `dveReqParams` | `{"type":"string","description":"dve请求参数"}` | 未列为必填 | dve请求参数 |
| `dveRespParams` | `{"type":"string","description":"dve响应参数"}` | 未列为必填 | dve响应参数 |
| `dveTableNames` | `{"type":"string","description":"dve涉及到的表(多个逗号,分割),供数据开发跑数据用"}` | 未列为必填 | dve涉及到的表(多个逗号,分割),供数据开发跑数据用 |
| `extendList` | `{"type":"array","items":{"originalRef":"公共口径扩展表_2","$ref":"#/definitions/公共口径扩展表_2"}}`<br>模型：[公共口径扩展表_2](../models/other.md#schema-e7a99a3729a6) | 未列为必填 | 未声明 |
| `firstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `hasRef` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32","description":"节点类型"}` | 未列为必填 | 节点类型 |
| `pid` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `primaryFieldConfig` | `{"type":"string","description":"主键字段json配置"}` | 未列为必填 | 主键字段json配置 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `pubCaliberType` | `{"type":"integer","format":"int32","description":"公共口径类型(0,null配置类，1规则类)"}` | 未列为必填 | 公共口径类型(0,null配置类，1规则类) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultCol` | `{"type":"string","description":"结果列"}` | 未列为必填 | 结果列 |
| `resultColDesc` | `{"type":"string","description":"结果列描述"}` | 未列为必填 | 结果列描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sqlValidateFlag` | `{"type":"integer","format":"int32","description":"sql验证状态(1成功 0失败)"}` | 未列为必填 | sql验证状态(1成功 0失败) |
| `timeField` | `{"type":"string","description":"时间字段(table1.column1)"}` | 未列为必填 | 时间字段(table1.column1) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `viewFlag` | `{"type":"integer","format":"int32","description":"视图标识(1生成视图 0不生成视图)"}` | 未列为必填 | 视图标识(1生成视图 0不生成视图) |
| `viewName` | `{"type":"string","description":"视图名"}` | 未列为必填 | 视图名 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicRef": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberPublicRef",
        "$ref": "#/definitions/AppCaliberPublicRef"
      }
    },
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径分类(1 基于业务，2基于维度)"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32",
      "description": "配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"
    },
    "confirmTime": {
      "type": "string",
      "format": "date-time",
      "description": "确认时间"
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
    "dveAssociationFlag": {
      "type": "integer",
      "format": "int32",
      "description": "dve关联标识(1关联 2未关联)"
    },
    "dveIndicatorName": {
      "type": "string",
      "description": "dve对应的指标名称"
    },
    "dveReqParams": {
      "type": "string",
      "description": "dve请求参数"
    },
    "dveRespParams": {
      "type": "string",
      "description": "dve响应参数"
    },
    "dveTableNames": {
      "type": "string",
      "description": "dve涉及到的表(多个逗号,分割),供数据开发跑数据用"
    },
    "extendList": {
      "type": "array",
      "items": {
        "originalRef": "公共口径扩展表_2",
        "$ref": "#/definitions/公共口径扩展表_2"
      }
    },
    "firstFlag": {
      "type": "boolean"
    },
    "hasRef": {
      "type": "boolean"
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
    "noteType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型"
    },
    "pid": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "primaryFieldConfig": {
      "type": "string",
      "description": "主键字段json配置"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径类型(0,null配置类，1规则类)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "resultCol": {
      "type": "string",
      "description": "结果列"
    },
    "resultColDesc": {
      "type": "string",
      "description": "结果列描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "sqlValidateFlag": {
      "type": "integer",
      "format": "int32",
      "description": "sql验证状态(1成功 0失败)"
    },
    "timeField": {
      "type": "string",
      "description": "时间字段(table1.column1)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "viewFlag": {
      "type": "integer",
      "format": "int32",
      "description": "视图标识(1生成视图 0不生成视图)"
    },
    "viewName": {
      "type": "string",
      "description": "视图名"
    }
  },
  "title": "公共口径主表_2"
}
```

<a id="schema-399bc2b30694"></a>
## 公共口径手动引用表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径id"}` | 未列为必填 | 公共口径id |
| `colDesc` | `{"type":"string","description":"列描述"}` | 未列为必填 | 列描述 |
| `colName` | `{"type":"string","description":"列名"}` | 未列为必填 | 列名 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `refType` | `{"type":"string","description":"引用类型"}` | 未列为必填 | 引用类型 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableDesc` | `{"type":"string","description":"引用表描述"}` | 未列为必填 | 引用表描述 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"表id"}` | 未列为必填 | 表id |
| `tableName` | `{"type":"string","description":"引用表名"}` | 未列为必填 | 引用表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径id"
    },
    "colDesc": {
      "type": "string",
      "description": "列描述"
    },
    "colName": {
      "type": "string",
      "description": "列名"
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
    "map": {
      "type": "object"
    },
    "refType": {
      "type": "string",
      "description": "引用类型"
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
    "tableDesc": {
      "type": "string",
      "description": "引用表描述"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "表id"
    },
    "tableName": {
      "type": "string",
      "description": "引用表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径手动引用表"
}
```

<a id="schema-4b939aa60583"></a>
## 公共口径扩展表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicRef` | `{"type":"array","items":{"originalRef":"AppCaliberPublicRef","$ref":"#/definitions/AppCaliberPublicRef"}}`<br>模型：[AppCaliberPublicRef](../models/A.md#schema-4c44a5faab12) | 未列为必填 | 未声明 |
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径id"}` | 未列为必填 | 公共口径id |
| `caliberPublicType` | `{"type":"integer","format":"int32","description":"公共口径分类(1 基于业务，2基于维度)"}` | 未列为必填 | 公共口径分类(1 基于业务，2基于维度) |
| `children` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32","description":"配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"}` | 未列为必填 | 配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 ) |
| `confirmTime` | `{"type":"string","format":"date-time","description":"确认时间"}` | 未列为必填 | 确认时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dveAssociationFlag` | `{"type":"integer","format":"int32","description":"dve关联标识(1关联 2未关联)"}` | 未列为必填 | dve关联标识(1关联 2未关联) |
| `dveIndicatorName` | `{"type":"string","description":"dve对应的指标名称"}` | 未列为必填 | dve对应的指标名称 |
| `dveReqParams` | `{"type":"string","description":"dve请求参数"}` | 未列为必填 | dve请求参数 |
| `dveRespParams` | `{"type":"string","description":"dve响应参数"}` | 未列为必填 | dve响应参数 |
| `dveTableNames` | `{"type":"string","description":"dve涉及到的表(多个逗号,分割),供数据开发跑数据用"}` | 未列为必填 | dve涉及到的表(多个逗号,分割),供数据开发跑数据用 |
| `extendDimKey` | `{"type":"string","description":"公共口径扩展维度key"}` | 未列为必填 | 公共口径扩展维度key |
| `extendDimName` | `{"type":"string","description":"公共口径扩展维度name"}` | 未列为必填 | 公共口径扩展维度name |
| `extendDimTable` | `{"type":"string","description":"公共口径扩展维度表"}` | 未列为必填 | 公共口径扩展维度表 |
| `extendDimValue` | `{"type":"string","description":"公共口径扩展维度value"}` | 未列为必填 | 公共口径扩展维度value |
| `firstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `hasRef` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32","description":"节点类型"}` | 未列为必填 | 节点类型 |
| `pid` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `primaryFieldConfig` | `{"type":"string","description":"主键字段json配置"}` | 未列为必填 | 主键字段json配置 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `pubCaliberType` | `{"type":"integer","format":"int32","description":"公共口径类型(0,null配置类，1规则类)"}` | 未列为必填 | 公共口径类型(0,null配置类，1规则类) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultCol` | `{"type":"string","description":"结果列"}` | 未列为必填 | 结果列 |
| `resultColDesc` | `{"type":"string","description":"结果列描述"}` | 未列为必填 | 结果列描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeField` | `{"type":"string","description":"时间字段(table1.column1)"}` | 未列为必填 | 时间字段(table1.column1) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicRef": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberPublicRef",
        "$ref": "#/definitions/AppCaliberPublicRef"
      }
    },
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径id"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径分类(1 基于业务，2基于维度)"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32",
      "description": "配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"
    },
    "confirmTime": {
      "type": "string",
      "format": "date-time",
      "description": "确认时间"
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
    "dveAssociationFlag": {
      "type": "integer",
      "format": "int32",
      "description": "dve关联标识(1关联 2未关联)"
    },
    "dveIndicatorName": {
      "type": "string",
      "description": "dve对应的指标名称"
    },
    "dveReqParams": {
      "type": "string",
      "description": "dve请求参数"
    },
    "dveRespParams": {
      "type": "string",
      "description": "dve响应参数"
    },
    "dveTableNames": {
      "type": "string",
      "description": "dve涉及到的表(多个逗号,分割),供数据开发跑数据用"
    },
    "extendDimKey": {
      "type": "string",
      "description": "公共口径扩展维度key"
    },
    "extendDimName": {
      "type": "string",
      "description": "公共口径扩展维度name"
    },
    "extendDimTable": {
      "type": "string",
      "description": "公共口径扩展维度表"
    },
    "extendDimValue": {
      "type": "string",
      "description": "公共口径扩展维度value"
    },
    "firstFlag": {
      "type": "boolean"
    },
    "hasRef": {
      "type": "boolean"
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
    "noteType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型"
    },
    "pid": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "primaryFieldConfig": {
      "type": "string",
      "description": "主键字段json配置"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径类型(0,null配置类，1规则类)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "resultCol": {
      "type": "string",
      "description": "结果列"
    },
    "resultColDesc": {
      "type": "string",
      "description": "结果列描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "timeField": {
      "type": "string",
      "description": "时间字段(table1.column1)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径扩展表"
}
```

<a id="schema-e1c8193f1e6c"></a>
## 公共口径扩展表_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicRef` | `{"type":"array","items":{"originalRef":"AppCaliberPublicRef","$ref":"#/definitions/AppCaliberPublicRef"}}`<br>模型：[AppCaliberPublicRef](../models/A.md#schema-4c44a5faab12) | 未列为必填 | 未声明 |
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径id"}` | 未列为必填 | 公共口径id |
| `caliberPublicType` | `{"type":"integer","format":"int32","description":"公共口径分类(1 基于业务，2基于维度)"}` | 未列为必填 | 公共口径分类(1 基于业务，2基于维度) |
| `children` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32","description":"配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"}` | 未列为必填 | 配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 ) |
| `confirmTime` | `{"type":"string","format":"date-time","description":"确认时间"}` | 未列为必填 | 确认时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dveAssociationFlag` | `{"type":"integer","format":"int32","description":"dve关联标识(1关联 2未关联)"}` | 未列为必填 | dve关联标识(1关联 2未关联) |
| `dveIndicatorName` | `{"type":"string","description":"dve对应的指标名称"}` | 未列为必填 | dve对应的指标名称 |
| `dveReqParams` | `{"type":"string","description":"dve请求参数"}` | 未列为必填 | dve请求参数 |
| `dveRespParams` | `{"type":"string","description":"dve响应参数"}` | 未列为必填 | dve响应参数 |
| `dveTableNames` | `{"type":"string","description":"dve涉及到的表(多个逗号,分割),供数据开发跑数据用"}` | 未列为必填 | dve涉及到的表(多个逗号,分割),供数据开发跑数据用 |
| `extendDimKey` | `{"type":"string","description":"公共口径扩展维度key"}` | 未列为必填 | 公共口径扩展维度key |
| `extendDimName` | `{"type":"string","description":"公共口径扩展维度name"}` | 未列为必填 | 公共口径扩展维度name |
| `extendDimTable` | `{"type":"string","description":"公共口径扩展维度表"}` | 未列为必填 | 公共口径扩展维度表 |
| `extendDimValue` | `{"type":"string","description":"公共口径扩展维度value"}` | 未列为必填 | 公共口径扩展维度value |
| `firstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `hasRef` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32","description":"节点类型"}` | 未列为必填 | 节点类型 |
| `pid` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `primaryFieldConfig` | `{"type":"string","description":"主键字段json配置"}` | 未列为必填 | 主键字段json配置 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `pubCaliberType` | `{"type":"integer","format":"int32","description":"公共口径类型(0,null配置类，1规则类)"}` | 未列为必填 | 公共口径类型(0,null配置类，1规则类) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultCol` | `{"type":"string","description":"结果列"}` | 未列为必填 | 结果列 |
| `resultColDesc` | `{"type":"string","description":"结果列描述"}` | 未列为必填 | 结果列描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeField` | `{"type":"string","description":"时间字段(table1.column1)"}` | 未列为必填 | 时间字段(table1.column1) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicRef": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberPublicRef",
        "$ref": "#/definitions/AppCaliberPublicRef"
      }
    },
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径id"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径分类(1 基于业务，2基于维度)"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32",
      "description": "配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"
    },
    "confirmTime": {
      "type": "string",
      "format": "date-time",
      "description": "确认时间"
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
    "dveAssociationFlag": {
      "type": "integer",
      "format": "int32",
      "description": "dve关联标识(1关联 2未关联)"
    },
    "dveIndicatorName": {
      "type": "string",
      "description": "dve对应的指标名称"
    },
    "dveReqParams": {
      "type": "string",
      "description": "dve请求参数"
    },
    "dveRespParams": {
      "type": "string",
      "description": "dve响应参数"
    },
    "dveTableNames": {
      "type": "string",
      "description": "dve涉及到的表(多个逗号,分割),供数据开发跑数据用"
    },
    "extendDimKey": {
      "type": "string",
      "description": "公共口径扩展维度key"
    },
    "extendDimName": {
      "type": "string",
      "description": "公共口径扩展维度name"
    },
    "extendDimTable": {
      "type": "string",
      "description": "公共口径扩展维度表"
    },
    "extendDimValue": {
      "type": "string",
      "description": "公共口径扩展维度value"
    },
    "firstFlag": {
      "type": "boolean"
    },
    "hasRef": {
      "type": "boolean"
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
    "noteType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型"
    },
    "pid": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "primaryFieldConfig": {
      "type": "string",
      "description": "主键字段json配置"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径类型(0,null配置类，1规则类)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "resultCol": {
      "type": "string",
      "description": "结果列"
    },
    "resultColDesc": {
      "type": "string",
      "description": "结果列描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "timeField": {
      "type": "string",
      "description": "时间字段(table1.column1)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径扩展表_1"
}
```

<a id="schema-e7a99a3729a6"></a>
## 公共口径扩展表_2

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appCaliberPublicRef` | `{"type":"array","items":{"originalRef":"AppCaliberPublicRef","$ref":"#/definitions/AppCaliberPublicRef"}}`<br>模型：[AppCaliberPublicRef](../models/A.md#schema-4c44a5faab12) | 未列为必填 | 未声明 |
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `caliberDesc` | `{"type":"string","description":"口径描述"}` | 未列为必填 | 口径描述 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径id"}` | 未列为必填 | 公共口径id |
| `caliberPublicType` | `{"type":"integer","format":"int32","description":"公共口径分类(1 基于业务，2基于维度)"}` | 未列为必填 | 公共口径分类(1 基于业务，2基于维度) |
| `children` | `{"type":"array","items":{"originalRef":"公共口径主表_2","$ref":"#/definitions/公共口径主表_2"}}`<br>模型：[公共口径主表_2](../models/other.md#schema-0264c33382cf) | 未列为必填 | 未声明 |
| `configModule` | `{"type":"integer","format":"int32","description":"配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"}` | 未列为必填 | 配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 ) |
| `confirmTime` | `{"type":"string","format":"date-time","description":"确认时间"}` | 未列为必填 | 确认时间 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dveAssociationFlag` | `{"type":"integer","format":"int32","description":"dve关联标识(1关联 2未关联)"}` | 未列为必填 | dve关联标识(1关联 2未关联) |
| `dveIndicatorName` | `{"type":"string","description":"dve对应的指标名称"}` | 未列为必填 | dve对应的指标名称 |
| `dveReqParams` | `{"type":"string","description":"dve请求参数"}` | 未列为必填 | dve请求参数 |
| `dveRespParams` | `{"type":"string","description":"dve响应参数"}` | 未列为必填 | dve响应参数 |
| `dveTableNames` | `{"type":"string","description":"dve涉及到的表(多个逗号,分割),供数据开发跑数据用"}` | 未列为必填 | dve涉及到的表(多个逗号,分割),供数据开发跑数据用 |
| `extendDimKey` | `{"type":"string","description":"公共口径扩展维度key"}` | 未列为必填 | 公共口径扩展维度key |
| `extendDimName` | `{"type":"string","description":"公共口径扩展维度name"}` | 未列为必填 | 公共口径扩展维度name |
| `extendDimTable` | `{"type":"string","description":"公共口径扩展维度表"}` | 未列为必填 | 公共口径扩展维度表 |
| `extendDimValue` | `{"type":"string","description":"公共口径扩展维度value"}` | 未列为必填 | 公共口径扩展维度value |
| `firstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `hasRef` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `noteType` | `{"type":"integer","format":"int32","description":"节点类型"}` | 未列为必填 | 节点类型 |
| `pid` | `{"type":"integer","format":"int64","description":"父级id"}` | 未列为必填 | 父级id |
| `primaryFieldConfig` | `{"type":"string","description":"主键字段json配置"}` | 未列为必填 | 主键字段json配置 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `pubCaliberSql` | `{"type":"string","description":"公共口径sql"}` | 未列为必填 | 公共口径sql |
| `pubCaliberType` | `{"type":"integer","format":"int32","description":"公共口径类型(0,null配置类，1规则类)"}` | 未列为必填 | 公共口径类型(0,null配置类，1规则类) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `resultCol` | `{"type":"string","description":"结果列"}` | 未列为必填 | 结果列 |
| `resultColDesc` | `{"type":"string","description":"结果列描述"}` | 未列为必填 | 结果列描述 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeField` | `{"type":"string","description":"时间字段(table1.column1)"}` | 未列为必填 | 时间字段(table1.column1) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appCaliberPublicRef": {
      "type": "array",
      "items": {
        "originalRef": "AppCaliberPublicRef",
        "$ref": "#/definitions/AppCaliberPublicRef"
      }
    },
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "caliberDesc": {
      "type": "string",
      "description": "口径描述"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径id"
    },
    "caliberPublicType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径分类(1 基于业务，2基于维度)"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "公共口径主表_2",
        "$ref": "#/definitions/公共口径主表_2"
      }
    },
    "configModule": {
      "type": "integer",
      "format": "int32",
      "description": "配置模式 (1 通过脚本配置实现  2通过导入方式实现  3维度/固定值配置 )"
    },
    "confirmTime": {
      "type": "string",
      "format": "date-time",
      "description": "确认时间"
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
    "dveAssociationFlag": {
      "type": "integer",
      "format": "int32",
      "description": "dve关联标识(1关联 2未关联)"
    },
    "dveIndicatorName": {
      "type": "string",
      "description": "dve对应的指标名称"
    },
    "dveReqParams": {
      "type": "string",
      "description": "dve请求参数"
    },
    "dveRespParams": {
      "type": "string",
      "description": "dve响应参数"
    },
    "dveTableNames": {
      "type": "string",
      "description": "dve涉及到的表(多个逗号,分割),供数据开发跑数据用"
    },
    "extendDimKey": {
      "type": "string",
      "description": "公共口径扩展维度key"
    },
    "extendDimName": {
      "type": "string",
      "description": "公共口径扩展维度name"
    },
    "extendDimTable": {
      "type": "string",
      "description": "公共口径扩展维度表"
    },
    "extendDimValue": {
      "type": "string",
      "description": "公共口径扩展维度value"
    },
    "firstFlag": {
      "type": "boolean"
    },
    "hasRef": {
      "type": "boolean"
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
    "noteType": {
      "type": "integer",
      "format": "int32",
      "description": "节点类型"
    },
    "pid": {
      "type": "integer",
      "format": "int64",
      "description": "父级id"
    },
    "primaryFieldConfig": {
      "type": "string",
      "description": "主键字段json配置"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
    },
    "pubCaliberSql": {
      "type": "string",
      "description": "公共口径sql"
    },
    "pubCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "公共口径类型(0,null配置类，1规则类)"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "resultCol": {
      "type": "string",
      "description": "结果列"
    },
    "resultColDesc": {
      "type": "string",
      "description": "结果列描述"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "timeField": {
      "type": "string",
      "description": "时间字段(table1.column1)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径扩展表_2"
}
```

<a id="schema-d12f56d04c62"></a>
## 公共口径条件

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicExtendId` | `{"type":"integer","format":"int64","description":"app_caliber_public_extend表的主键"}` | 未列为必填 | app_caliber_public_extend表的主键 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"app_caliber_public表主键"}` | 未列为必填 | app_caliber_public表主键 |
| `condition` | `{"type":"string","description":"条件值"}` | 未列为必填 | 条件值 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `depends` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expressionField` | `{"type":"string","description":"表达式字段"}` | 未列为必填 | 表达式字段 |
| `expressionFieldDesc` | `{"type":"string","description":"表达式字段描述"}` | 未列为必填 | 表达式字段描述 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string","description":"运费符(大于、等于、小于等等)"}` | 未列为必填 | 运费符(大于、等于、小于等等) |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `targetValue` | `{"type":"string","description":"目标值"}` | 未列为必填 | 目标值 |
| `targetValueDesc` | `{"type":"string","description":"值域中文描述"}` | 未列为必填 | 值域中文描述 |
| `type` | `{"type":"string","description":"类型"}` | 未列为必填 | 类型 |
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
      "description": "app_caliber_public表主键"
    },
    "condition": {
      "type": "string",
      "description": "条件值"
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
    "depends": {
      "type": "string"
    },
    "expressionField": {
      "type": "string",
      "description": "表达式字段"
    },
    "expressionFieldDesc": {
      "type": "string",
      "description": "表达式字段描述"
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
    "operator": {
      "type": "string",
      "description": "运费符(大于、等于、小于等等)"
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
    "targetValue": {
      "type": "string",
      "description": "目标值"
    },
    "targetValueDesc": {
      "type": "string",
      "description": "值域中文描述"
    },
    "type": {
      "type": "string",
      "description": "类型"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径条件"
}
```

<a id="schema-fb4c9ab55db1"></a>
## 公共口径条件_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicExtendId` | `{"type":"integer","format":"int64","description":"app_caliber_public_extend表的主键"}` | 未列为必填 | app_caliber_public_extend表的主键 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"app_caliber_public表主键"}` | 未列为必填 | app_caliber_public表主键 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `primary1Data` | `{"type":"string","description":"主键1字段"}` | 未列为必填 | 主键1字段 |
| `primary2Data` | `{"type":"string","description":"主键2字段"}` | 未列为必填 | 主键2字段 |
| `primary3Data` | `{"type":"string","description":"主键3字段"}` | 未列为必填 | 主键3字段 |
| `primary4Data` | `{"type":"string","description":"主键4字段"}` | 未列为必填 | 主键4字段 |
| `primary5Data` | `{"type":"string","description":"主键5字段"}` | 未列为必填 | 主键5字段 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeData` | `{"type":"string","description":"时间字段"}` | 未列为必填 | 时间字段 |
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
      "description": "app_caliber_public表主键"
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
    "map": {
      "type": "object"
    },
    "primary1Data": {
      "type": "string",
      "description": "主键1字段"
    },
    "primary2Data": {
      "type": "string",
      "description": "主键2字段"
    },
    "primary3Data": {
      "type": "string",
      "description": "主键3字段"
    },
    "primary4Data": {
      "type": "string",
      "description": "主键4字段"
    },
    "primary5Data": {
      "type": "string",
      "description": "主键5字段"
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
    "timeData": {
      "type": "string",
      "description": "时间字段"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径条件_1"
}
```

<a id="schema-e4746dd6db6a"></a>
## 公共口径确认日志表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `confirmContent` | `{"type":"string","description":"确认内容详情json(固化数据)"}` | 未列为必填 | 确认内容详情json(固化数据) |
| `confirmDept` | `{"type":"string","description":"院方确认科室"}` | 未列为必填 | 院方确认科室 |
| `confirmStatus` | `{"type":"integer","format":"int32","description":"确认状态（1确认 0取消确认）"}` | 未列为必填 | 确认状态（1确认 0取消确认） |
| `confirmUser` | `{"type":"string","description":"确认人"}` | 未列为必填 | 确认人 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalConfirmUser` | `{"type":"string","description":"院方确认人"}` | 未列为必填 | 院方确认人 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
    },
    "confirmContent": {
      "type": "string",
      "description": "确认内容详情json(固化数据)"
    },
    "confirmDept": {
      "type": "string",
      "description": "院方确认科室"
    },
    "confirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "确认状态（1确认 0取消确认）"
    },
    "confirmUser": {
      "type": "string",
      "description": "确认人"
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
    "hospitalConfirmUser": {
      "type": "string",
      "description": "院方确认人"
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
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径确认日志表"
}
```

<a id="schema-56e1cc8df0be"></a>
## 公共口径确认表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string","description":"计算条件"}` | 未列为必填 | 计算条件 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `exportPath` | `{"type":"string","description":"导出文件路径"}` | 未列为必填 | 导出文件路径 |
| `exportUser` | `{"type":"string","description":"导出人"}` | 未列为必填 | 导出人 |
| `exportUserName` | `{"type":"string","description":"导出人名称"}` | 未列为必填 | 导出人名称 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"状态： 1 正在导出，0 导出完成"}` | 未列为必填 | 状态： 1 正在导出，0 导出完成 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string",
      "description": "计算条件"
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
    "exportPath": {
      "type": "string",
      "description": "导出文件路径"
    },
    "exportUser": {
      "type": "string",
      "description": "导出人"
    },
    "exportUserName": {
      "type": "string",
      "description": "导出人名称"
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
      "type": "integer",
      "format": "int32",
      "description": "状态： 1 正在导出，0 导出完成"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径确认表"
}
```

<a id="schema-76131915a270"></a>
## 公共口径确认表_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `confirmContent` | `{"type":"string","description":"确认内容详情json(固化数据)"}` | 未列为必填 | 确认内容详情json(固化数据) |
| `confirmDept` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `confirmStatus` | `{"type":"integer","format":"int32","description":"确认状态（1确认 0未确认）"}` | 未列为必填 | 确认状态（1确认 0未确认） |
| `confirmUser` | `{"type":"string","description":"确认人"}` | 未列为必填 | 确认人 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalConfirmUser` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
    },
    "confirmContent": {
      "type": "string",
      "description": "确认内容详情json(固化数据)"
    },
    "confirmDept": {
      "type": "string"
    },
    "confirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "确认状态（1确认 0未确认）"
    },
    "confirmUser": {
      "type": "string",
      "description": "确认人"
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
    "hospitalConfirmUser": {
      "type": "string"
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
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径确认表_1"
}
```

<a id="schema-d93efe919ec6"></a>
## 公共口径表映射关系

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicExtendId` | `{"type":"integer","format":"int64","description":"app_caliber_public_extend表的主键"}` | 未列为必填 | app_caliber_public_extend表的主键 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"app_caliber_public表的主键"}` | 未列为必填 | app_caliber_public表的主键 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dwd、dim)"}` | 未列为必填 | 表类型(dwd、dim) |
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
      "description": "app_caliber_public表的主键"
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
    "map": {
      "type": "object"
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
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dwd、dim)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "公共口径表映射关系"
}
```

<a id="schema-4d5b8d82fc05"></a>
## 口径配置主表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `baseTableName` | `{"type":"string","description":"基础表(主表)"}` | 未列为必填 | 基础表(主表) |
| `busActivityId` | `{"type":"integer","format":"int64","description":"业务活动ID"}` | 未列为必填 | 业务活动ID |
| `busActivityName` | `{"type":"string","description":"业务活动名字"}` | 未列为必填 | 业务活动名字 |
| `caliberConfigType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTableSql` | `{"type":"string","description":"建表sql"}` | 未列为必填 | 建表sql |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimSequenceColumn` | `{"type":"string","description":"dim维度表序列字段"}` | 未列为必填 | dim维度表序列字段 |
| `distinctFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dorisDistributedColumn` | `{"type":"string","description":"doris 分桶算法"}` | 未列为必填 | doris 分桶算法 |
| `dorisKeyColumn` | `{"type":"string","description":"doris key模型对应的字段"}` | 未列为必填 | doris key模型对应的字段 |
| `dorisKeyType` | `{"type":"string","description":"doris 模型类型"}` | 未列为必填 | doris 模型类型 |
| `dorisModifyFlag` | `{"type":"string","description":"是否修改状态(1不能修改 0可以修改)"}` | 未列为必填 | 是否修改状态(1不能修改 0可以修改) |
| `hasSync` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hdwDimTableName` | `{"type":"string","description":"dim模型配置使用(和hdw的维度表映射关系,F5改造使用)"}` | 未列为必填 | dim模型配置使用(和hdw的维度表映射关系,F5改造使用) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `incrementSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isIncrementTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isUsed` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `masterTempIndexSql` | `{"type":"string","description":"主临时表索引"}` | 未列为必填 | 主临时表索引 |
| `otherTempIndexSql` | `{"type":"string","description":"其他临时表索引"}` | 未列为必填 | 其他临时表索引 |
| `publicCaliberSyncTime` | `{"type":"string","format":"date-time","description":"公共口径手动同步时间"}` | 未列为必填 | 公共口径手动同步时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `setFirstFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `tableDataInsertSql` | `{"type":"string","description":"表数据insert sql"}` | 未列为必填 | 表数据insert sql |
| `tableDataSelectSql` | `{"type":"string","description":"表数据select sql"}` | 未列为必填 | 表数据select sql |
| `tableDataSql` | `{"type":"string","description":"表数据sql"}` | 未列为必填 | 表数据sql |
| `tableDesc` | `{"type":"string","description":"表描述"}` | 未列为必填 | 表描述 |
| `tableGroupId` | `{"type":"integer","format":"int64","description":"表所属组"}` | 未列为必填 | 表所属组 |
| `tableGroupName` | `{"type":"string","description":"表所属组"}` | 未列为必填 | 表所属组 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `tempGroupSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateUserNickName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "baseTableName": {
      "type": "string",
      "description": "基础表(主表)"
    },
    "busActivityId": {
      "type": "integer",
      "format": "int64",
      "description": "业务活动ID"
    },
    "busActivityName": {
      "type": "string",
      "description": "业务活动名字"
    },
    "caliberConfigType": {
      "type": "integer",
      "format": "int32"
    },
    "createTableSql": {
      "type": "string",
      "description": "建表sql"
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
    "dimSequenceColumn": {
      "type": "string",
      "description": "dim维度表序列字段"
    },
    "distinctFlag": {
      "type": "string"
    },
    "dorisDistributedColumn": {
      "type": "string",
      "description": "doris 分桶算法"
    },
    "dorisKeyColumn": {
      "type": "string",
      "description": "doris key模型对应的字段"
    },
    "dorisKeyType": {
      "type": "string",
      "description": "doris 模型类型"
    },
    "dorisModifyFlag": {
      "type": "string",
      "description": "是否修改状态(1不能修改 0可以修改)"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32"
    },
    "hdwDimTableName": {
      "type": "string",
      "description": "dim模型配置使用(和hdw的维度表映射关系,F5改造使用)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "incrementSql": {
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
    "isIncrementTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "isUsed": {
      "type": "boolean"
    },
    "map": {
      "type": "object"
    },
    "masterTempIndexSql": {
      "type": "string",
      "description": "主临时表索引"
    },
    "otherTempIndexSql": {
      "type": "string",
      "description": "其他临时表索引"
    },
    "publicCaliberSyncTime": {
      "type": "string",
      "format": "date-time",
      "description": "公共口径手动同步时间"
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
    "setFirstFlag": {
      "type": "boolean"
    },
    "tableDataInsertSql": {
      "type": "string",
      "description": "表数据insert sql"
    },
    "tableDataSelectSql": {
      "type": "string",
      "description": "表数据select sql"
    },
    "tableDataSql": {
      "type": "string",
      "description": "表数据sql"
    },
    "tableDesc": {
      "type": "string",
      "description": "表描述"
    },
    "tableGroupId": {
      "type": "integer",
      "format": "int64",
      "description": "表所属组"
    },
    "tableGroupName": {
      "type": "string",
      "description": "表所属组"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws、ads)"
    },
    "tempGroupSql": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string"
    },
    "updateUserNickName": {
      "type": "string"
    }
  },
  "title": "口径配置主表"
}
```

<a id="schema-adbdb1cb3213"></a>
## 口径配置主表_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTableSql` | `{"type":"string","description":"表创建sql"}` | 未列为必填 | 表创建sql |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataInsertSql` | `{"type":"string","description":"表insert语句"}` | 未列为必填 | 表insert语句 |
| `dataSelectSql` | `{"type":"string","description":"表select语句"}` | 未列为必填 | 表select语句 |
| `dataSource` | `{"type":"integer","format":"int32","description":"数据来源(1 HDW  2ODR)"}` | 未列为必填 | 数据来源(1 HDW  2ODR) |
| `dataSql` | `{"type":"string","description":"表数据sql"}` | 未列为必填 | 表数据sql |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `executeParameter` | `{"type":"string","description":"执行参数"}` | 未列为必填 | 执行参数 |
| `hasSync` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indexSql` | `{"type":"string","description":"索引sql"}` | 未列为必填 | 索引sql |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `masterTableId` | `{"type":"integer","format":"int64","description":"主表ID"}` | 未列为必填 | 主表ID |
| `masterTableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `masterTableType` | `{"type":"string","description":"表类型(dws/ads)"}` | 未列为必填 | 表类型(dws/ads) |
| `pubCalibers` | `{"type":"string","description":"涉及的公共口径"}` | 未列为必填 | 涉及的公共口径 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `stepDesc` | `{"type":"string","description":"步骤描述"}` | 未列为必填 | 步骤描述 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"表子节点ID（DWD多口径使用）"}` | 未列为必填 | 表子节点ID（DWD多口径使用） |
| `tempTableId` | `{"type":"integer","format":"int32","description":"临时表ID"}` | 未列为必填 | 临时表ID |
| `tempTableName` | `{"type":"string","description":"临时表名"}` | 未列为必填 | 临时表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTableSql": {
      "type": "string",
      "description": "表创建sql"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataInsertSql": {
      "type": "string",
      "description": "表insert语句"
    },
    "dataSelectSql": {
      "type": "string",
      "description": "表select语句"
    },
    "dataSource": {
      "type": "integer",
      "format": "int32",
      "description": "数据来源(1 HDW  2ODR)"
    },
    "dataSql": {
      "type": "string",
      "description": "表数据sql"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "executeParameter": {
      "type": "string",
      "description": "执行参数"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indexSql": {
      "type": "string",
      "description": "索引sql"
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
    "masterTableId": {
      "type": "integer",
      "format": "int64",
      "description": "主表ID"
    },
    "masterTableName": {
      "type": "string",
      "description": "表名"
    },
    "masterTableType": {
      "type": "string",
      "description": "表类型(dws/ads)"
    },
    "pubCalibers": {
      "type": "string",
      "description": "涉及的公共口径"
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
    "stepDesc": {
      "type": "string",
      "description": "步骤描述"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "表子节点ID（DWD多口径使用）"
    },
    "tempTableId": {
      "type": "integer",
      "format": "int32",
      "description": "临时表ID"
    },
    "tempTableName": {
      "type": "string",
      "description": "临时表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "口径配置主表_1"
}
```

<a id="schema-5c5061ddfbcd"></a>
## 口径配置列

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attributeName` | `{"type":"string","description":"属性名称(维度、度量)"}` | 未列为必填 | 属性名称(维度、度量) |
| `calculateFormula` | `{"type":"string","description":"计算公式(a.ghrc+b.ghrc)"}` | 未列为必填 | 计算公式(a.ghrc+b.ghrc) |
| `calculateFormulaName` | `{"type":"string","description":"计算公式中文描述"}` | 未列为必填 | 计算公式中文描述 |
| `calculateMethod` | `{"type":"string","description":"计算方法(sum、max等)"}` | 未列为必填 | 计算方法(sum、max等) |
| `calculateType` | `{"type":"integer","format":"int32","description":"计算类型(0复合计算 1引用类型  2自定义sql)"}` | 未列为必填 | 计算类型(0复合计算 1引用类型  2自定义sql) |
| `colDesc` | `{"type":"string","description":"字段描述"}` | 未列为必填 | 字段描述 |
| `colLength` | `{"type":"string","description":"字段长度"}` | 未列为必填 | 字段长度 |
| `colName` | `{"type":"string","description":"字段名"}` | 未列为必填 | 字段名 |
| `colType` | `{"type":"string","description":"字段类型"}` | 未列为必填 | 字段类型 |
| `columnAlias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `conditionSql` | `{"type":"string","description":"条件sql"}` | 未列为必填 | 条件sql |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `decimalDigits` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `defaultValue` | `{"type":"string","description":"字段默认值"}` | 未列为必填 | 字段默认值 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hasSync` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isDynamic` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isMultiple` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isPrimary` | `{"type":"integer","format":"int32","description":"是否主键(1是 0否)"}` | 未列为必填 | 是否主键(1是 0否) |
| `isTempFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isUsed` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `masterCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nullAble` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"app_caliber_table_info表主键"}` | 未列为必填 | app_caliber_table_info表主键 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempCalculateMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempGroupSql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tempTableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `updateUserAccount` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateUserNickName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `valueFormula` | `{"type":"string","description":"字段取值"}` | 未列为必填 | 字段取值 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "attributeName": {
      "type": "string",
      "description": "属性名称(维度、度量)"
    },
    "calculateFormula": {
      "type": "string",
      "description": "计算公式(a.ghrc+b.ghrc)"
    },
    "calculateFormulaName": {
      "type": "string",
      "description": "计算公式中文描述"
    },
    "calculateMethod": {
      "type": "string",
      "description": "计算方法(sum、max等)"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32",
      "description": "计算类型(0复合计算 1引用类型  2自定义sql)"
    },
    "colDesc": {
      "type": "string",
      "description": "字段描述"
    },
    "colLength": {
      "type": "string",
      "description": "字段长度"
    },
    "colName": {
      "type": "string",
      "description": "字段名"
    },
    "colType": {
      "type": "string",
      "description": "字段类型"
    },
    "columnAlias": {
      "type": "string"
    },
    "conditionSql": {
      "type": "string",
      "description": "条件sql"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "decimalDigits": {
      "type": "integer",
      "format": "int32"
    },
    "defaultValue": {
      "type": "string",
      "description": "字段默认值"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hasSync": {
      "type": "integer",
      "format": "int32"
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
    "isDynamic": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用"
    },
    "isMultiple": {
      "type": "integer",
      "format": "int32"
    },
    "isPrimary": {
      "type": "integer",
      "format": "int32",
      "description": "是否主键(1是 0否)"
    },
    "isTempFlag": {
      "type": "integer",
      "format": "int32"
    },
    "isUsed": {
      "type": "integer",
      "format": "int32"
    },
    "map": {
      "type": "object"
    },
    "masterCalculateMethod": {
      "type": "string"
    },
    "nullAble": {
      "type": "integer",
      "format": "int32"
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
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "app_caliber_table_info表主键"
    },
    "tableName": {
      "type": "string"
    },
    "tempCalculateMethod": {
      "type": "string"
    },
    "tempGroupSql": {
      "type": "string"
    },
    "tempTableId": {
      "type": "integer",
      "format": "int64"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "updateUserAccount": {
      "type": "string"
    },
    "updateUserNickName": {
      "type": "string"
    },
    "valueFormula": {
      "type": "string",
      "description": "字段取值"
    }
  },
  "title": "口径配置列"
}
```

<a id="schema-d475031b4316"></a>
## 固化审核查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `keyword` | `{"type":"string","description":"搜索关键字(模糊匹配指标ID/指标名称)"}` | 未列为必填 | 搜索关键字(模糊匹配指标ID/指标名称) |
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `reviewStatus` | `{"type":"integer","format":"int32","description":"审核状态筛选"}` | 未列为必填 | 审核状态筛选 |
| `sourceTableName` | `{"type":"string","description":"数据源（源表名称，模糊匹配）"}` | 未列为必填 | 数据源（源表名称，模糊匹配） |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "monthDate"
  ],
  "properties": {
    "keyword": {
      "type": "string",
      "description": "搜索关键字(模糊匹配指标ID/指标名称)"
    },
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 10,
      "description": "页面大小"
    },
    "reviewStatus": {
      "type": "integer",
      "format": "int32",
      "description": "审核状态筛选"
    },
    "sourceTableName": {
      "type": "string",
      "description": "数据源（源表名称，模糊匹配）"
    }
  },
  "title": "固化审核查询请求"
}
```

<a id="schema-d703cf10ac9c"></a>
## 固化审核通过请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 是 | 口径代码 |
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCode",
    "monthDate"
  ],
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    }
  },
  "title": "固化审核通过请求"
}
```

<a id="schema-45d8da006f9e"></a>
## 固化审核驳回请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `attachment` | `{"type":"array","description":"附件","items":{"type":"string"}}` | 未列为必填 | 附件 |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 是 | 口径代码 |
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |
| `opinion` | `{"type":"string","description":"驳回意见"}` | 是 | 驳回意见 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCode",
    "monthDate",
    "opinion"
  ],
  "properties": {
    "attachment": {
      "type": "array",
      "description": "附件",
      "items": {
        "type": "string"
      }
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    },
    "opinion": {
      "type": "string",
      "description": "驳回意见"
    }
  },
  "title": "固化审核驳回请求"
}
```

<a id="schema-9c10e0e94a5e"></a>
## 固化批量审核通过请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","description":"口径代码列表","items":{"type":"string"}}` | 是 | 口径代码列表 |
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCodes",
    "monthDate"
  ],
  "properties": {
    "caliberCodes": {
      "type": "array",
      "description": "口径代码列表",
      "items": {
        "type": "string"
      }
    },
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    }
  },
  "title": "固化批量审核通过请求"
}
```

<a id="schema-3f3f22b42058"></a>
## 固化指标同步请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "monthDate"
  ],
  "properties": {
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    }
  },
  "title": "固化指标同步请求"
}
```

<a id="schema-e97538a72fab"></a>
## 固化指标清单查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `deptDomainId` | `{"type":"string","description":"负责部门ID(单选, 与快照表 dept_domain_id 多值字段精确包含匹配)"}` | 未列为必填 | 负责部门ID(单选, 与快照表 dept_domain_id 多值字段精确包含匹配) |
| `director` | `{"type":"string","description":"负责人(模糊搜索)"}` | 未列为必填 | 负责人(模糊搜索) |
| `isRoleAssigned` | `{"type":"integer","format":"int32","description":"是否已完成角色分配 0否 1是"}` | 未列为必填 | 是否已完成角色分配 0否 1是 |
| `keyword` | `{"type":"string","description":"指标ID或名称(模糊搜索)"}` | 未列为必填 | 指标ID或名称(模糊搜索) |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "deptDomainId": {
      "type": "string",
      "description": "负责部门ID(单选, 与快照表 dept_domain_id 多值字段精确包含匹配)"
    },
    "director": {
      "type": "string",
      "description": "负责人(模糊搜索)"
    },
    "isRoleAssigned": {
      "type": "integer",
      "format": "int32",
      "description": "是否已完成角色分配 0否 1是"
    },
    "keyword": {
      "type": "string",
      "description": "指标ID或名称(模糊搜索)"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 10,
      "description": "页面大小"
    }
  },
  "title": "固化指标清单查询请求"
}
```

<a id="schema-e7bf33853588"></a>
## 固化日志查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径编码(模糊搜索)"}` | 未列为必填 | 口径编码(模糊搜索) |
| `caliberName` | `{"type":"string","description":"口径名称(模糊搜索)"}` | 未列为必填 | 口径名称(模糊搜索) |
| `dataSource` | `{"type":"string","description":"数据源(模糊搜索)"}` | 未列为必填 | 数据源(模糊搜索) |
| `indicatorId` | `{"type":"string","description":"指标ID(模糊搜索)"}` | 未列为必填 | 指标ID(模糊搜索) |
| `indicatorName` | `{"type":"string","description":"指标名称(模糊搜索)"}` | 未列为必填 | 指标名称(模糊搜索) |
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |
| `monthDateEnd` | `{"type":"string","description":"月份日期-结束(yyyy-MM)"}` | 未列为必填 | 月份日期-结束(yyyy-MM) |
| `monthDateStart` | `{"type":"string","description":"月份日期-开始(yyyy-MM)"}` | 未列为必填 | 月份日期-开始(yyyy-MM) |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `reviewOpinion` | `{"type":"string","description":"审核意见(模糊搜索)"}` | 未列为必填 | 审核意见(模糊搜索) |
| `reviewStatus` | `{"type":"integer","format":"int32","description":"审核状态"}` | 未列为必填 | 审核状态 |
| `reviewTimeEnd` | `{"type":"string","description":"审核时间-结束(yyyy-MM-dd)"}` | 未列为必填 | 审核时间-结束(yyyy-MM-dd) |
| `reviewTimeStart` | `{"type":"string","description":"审核时间-开始(yyyy-MM-dd)"}` | 未列为必填 | 审核时间-开始(yyyy-MM-dd) |
| `reviewer` | `{"type":"string","description":"审核人(模糊搜索)"}` | 未列为必填 | 审核人(模糊搜索) |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "monthDate"
  ],
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径编码(模糊搜索)"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称(模糊搜索)"
    },
    "dataSource": {
      "type": "string",
      "description": "数据源(模糊搜索)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID(模糊搜索)"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称(模糊搜索)"
    },
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    },
    "monthDateEnd": {
      "type": "string",
      "description": "月份日期-结束(yyyy-MM)"
    },
    "monthDateStart": {
      "type": "string",
      "description": "月份日期-开始(yyyy-MM)"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 10,
      "description": "页面大小"
    },
    "reviewOpinion": {
      "type": "string",
      "description": "审核意见(模糊搜索)"
    },
    "reviewStatus": {
      "type": "integer",
      "format": "int32",
      "description": "审核状态"
    },
    "reviewTimeEnd": {
      "type": "string",
      "description": "审核时间-结束(yyyy-MM-dd)"
    },
    "reviewTimeStart": {
      "type": "string",
      "description": "审核时间-开始(yyyy-MM-dd)"
    },
    "reviewer": {
      "type": "string",
      "description": "审核人(模糊搜索)"
    }
  },
  "title": "固化日志查询请求"
}
```

<a id="schema-92972400d262"></a>
## 固化表映射关系查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","description":"口径编码集合(按画布筛选时由BI服务解析传入)","items":{"type":"string"}}` | 未列为必填 | 口径编码集合(按画布筛选时由BI服务解析传入) |
| `indicatorCode` | `{"type":"string","description":"指标代码(模糊搜索)"}` | 未列为必填 | 指标代码(模糊搜索) |
| `indicatorName` | `{"type":"string","description":"指标名称(模糊搜索)"}` | 未列为必填 | 指标名称(模糊搜索) |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":20,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `tableEnglishName` | `{"type":"string","description":"表英文名(模糊搜索)"}` | 未列为必填 | 表英文名(模糊搜索) |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCodes": {
      "type": "array",
      "description": "口径编码集合(按画布筛选时由BI服务解析传入)",
      "items": {
        "type": "string"
      }
    },
    "indicatorCode": {
      "type": "string",
      "description": "指标代码(模糊搜索)"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称(模糊搜索)"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 20,
      "description": "页面大小"
    },
    "tableEnglishName": {
      "type": "string",
      "description": "表英文名(模糊搜索)"
    }
  },
  "title": "固化表映射关系查询请求"
}
```

<a id="schema-4997c85ffc2b"></a>
## 固化表映射关系表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `depTableDesc` | `{"type":"string","description":"依赖表描述"}` | 未列为必填 | 依赖表描述 |
| `depTableName` | `{"type":"string","description":"依赖表名"}` | 未列为必填 | 依赖表名 |
| `id` | `{"type":"integer","format":"int64","description":"主键ID"}` | 未列为必填 | 主键ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableDesc` | `{"type":"string","description":"表描述"}` | 未列为必填 | 表描述 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "depTableDesc": {
      "type": "string",
      "description": "依赖表描述"
    },
    "depTableName": {
      "type": "string",
      "description": "依赖表名"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键ID"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableDesc": {
      "type": "string",
      "description": "表描述"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "固化表映射关系表"
}
```

<a id="schema-b8303cc63fa6"></a>
## 固化表清单查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `fieldCheckStatus` | `{"type":"integer","format":"int32","description":"字段检查状态(0未检查 1检查通过 2检查不通过)"}` | 未列为必填 | 字段检查状态(0未检查 1检查通过 2检查不通过) |
| `frozenTableName` | `{"type":"string","description":"固化表表名(模糊搜索)"}` | 未列为必填 | 固化表表名(模糊搜索) |
| `frozenTableStatus` | `{"type":"string","description":"固化表状态"}` | 未列为必填 | 固化表状态 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `sourceTableName` | `{"type":"string","description":"源表表名(模糊搜索)"}` | 未列为必填 | 源表表名(模糊搜索) |
| `tableExists` | `{"type":"string","description":"物理表是否存在(true/false)"}` | 未列为必填 | 物理表是否存在(true/false) |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "fieldCheckStatus": {
      "type": "integer",
      "format": "int32",
      "description": "字段检查状态(0未检查 1检查通过 2检查不通过)"
    },
    "frozenTableName": {
      "type": "string",
      "description": "固化表表名(模糊搜索)"
    },
    "frozenTableStatus": {
      "type": "string",
      "description": "固化表状态"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 10,
      "description": "页面大小"
    },
    "sourceTableName": {
      "type": "string",
      "description": "源表表名(模糊搜索)"
    },
    "tableExists": {
      "type": "string",
      "description": "物理表是否存在(true/false)"
    }
  },
  "title": "固化表清单查询请求"
}
```

<a id="schema-b6726a07dcba"></a>
## 固化重新生成待审核请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCodes` | `{"type":"array","description":"口径代码列表","items":{"type":"string"}}` | 是 | 口径代码列表 |
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCodes",
    "monthDate"
  ],
  "properties": {
    "caliberCodes": {
      "type": "array",
      "description": "口径代码列表",
      "items": {
        "type": "string"
      }
    },
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    }
  },
  "title": "固化重新生成待审核请求"
}
```

<a id="schema-b7705bde8695"></a>
## 备份历史记录查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `cycleType` | `{"type":"string","description":"周期类型: monthly/quarterly/yearly/manual"}` | 未列为必填 | 周期类型: monthly/quarterly/yearly/manual |
| `endDate` | `{"type":"string","description":"结束时间(yyyy-MM-dd)"}` | 未列为必填 | 结束时间(yyyy-MM-dd) |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":20,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `startDate` | `{"type":"string","description":"开始时间(yyyy-MM-dd)"}` | 未列为必填 | 开始时间(yyyy-MM-dd) |
| `status` | `{"type":"string","description":"状态: success/running/failed"}` | 未列为必填 | 状态: success/running/failed |
| `versionName` | `{"type":"string","description":"版本号(模糊搜索)"}` | 未列为必填 | 版本号(模糊搜索) |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "cycleType": {
      "type": "string",
      "description": "周期类型: monthly/quarterly/yearly/manual"
    },
    "endDate": {
      "type": "string",
      "description": "结束时间(yyyy-MM-dd)"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 20,
      "description": "页面大小"
    },
    "startDate": {
      "type": "string",
      "description": "开始时间(yyyy-MM-dd)"
    },
    "status": {
      "type": "string",
      "description": "状态: success/running/failed"
    },
    "versionName": {
      "type": "string",
      "description": "版本号(模糊搜索)"
    }
  },
  "title": "备份历史记录查询请求"
}
```

<a id="schema-5bd70061a0e5"></a>
## 备份记录回写请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `backupTime` | `{"type":"string","description":"备份执行时间"}` | 未列为必填 | 备份执行时间 |
| `cycleType` | `{"type":"string","description":"周期类型: monthly/quarterly/yearly/manual"}` | 未列为必填 | 周期类型: monthly/quarterly/yearly/manual |
| `status` | `{"type":"string","description":"备份状态: success/failed"}` | 未列为必填 | 备份状态: success/failed |
| `tableCount` | `{"type":"integer","format":"int32","description":"备份表数量"}` | 未列为必填 | 备份表数量 |
| `tableDetail` | `{"type":"string","description":"备份表明细（JSON格式）"}` | 未列为必填 | 备份表明细（JSON格式） |
| `versionName` | `{"type":"string","description":"备份版本号"}` | 是 | 备份版本号 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "versionName"
  ],
  "properties": {
    "backupTime": {
      "type": "string",
      "description": "备份执行时间"
    },
    "cycleType": {
      "type": "string",
      "description": "周期类型: monthly/quarterly/yearly/manual"
    },
    "status": {
      "type": "string",
      "description": "备份状态: success/failed"
    },
    "tableCount": {
      "type": "integer",
      "format": "int32",
      "description": "备份表数量"
    },
    "tableDetail": {
      "type": "string",
      "description": "备份表明细（JSON格式）"
    },
    "versionName": {
      "type": "string",
      "description": "备份版本号"
    }
  },
  "title": "备份记录回写请求"
}
```

<a id="schema-eff65703b411"></a>
## 备份配置保存请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `autoBackup` | `{"type":"integer","format":"int32","description":"自动备份是否开启: 0-关闭, 1-开启"}` | 未列为必填 | 自动备份是否开启: 0-关闭, 1-开启 |
| `backupCycle` | `{"type":"string","description":"备份周期: monthly/quarterly/yearly（必填，标识保存哪个周期的配置）"}` | 未列为必填 | 备份周期: monthly/quarterly/yearly（必填，标识保存哪个周期的配置） |
| `backupDay` | `{"type":"integer","format":"int32","description":"备份日期：该周期内的第N天"}` | 未列为必填 | 备份日期：该周期内的第N天 |
| `backupTime` | `{"type":"string","description":"备份时段（如 02:00）"}` | 未列为必填 | 备份时段（如 02:00） |
| `changeReason` | `{"type":"string","description":"变更原因"}` | 未列为必填 | 变更原因 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "autoBackup": {
      "type": "integer",
      "format": "int32",
      "description": "自动备份是否开启: 0-关闭, 1-开启"
    },
    "backupCycle": {
      "type": "string",
      "description": "备份周期: monthly/quarterly/yearly（必填，标识保存哪个周期的配置）"
    },
    "backupDay": {
      "type": "integer",
      "format": "int32",
      "description": "备份日期：该周期内的第N天"
    },
    "backupTime": {
      "type": "string",
      "description": "备份时段（如 02:00）"
    },
    "changeReason": {
      "type": "string",
      "description": "变更原因"
    }
  },
  "title": "备份配置保存请求"
}
```

<a id="schema-980b2433218c"></a>
## 备份配置变更记录查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `changeType` | `{"type":"string","description":"变更类型: 备份周期/备份日期/备份时段/自动备份"}` | 未列为必填 | 变更类型: 备份周期/备份日期/备份时段/自动备份 |
| `month` | `{"type":"string","description":"查询月份(yyyy-MM)"}` | 未列为必填 | 查询月份(yyyy-MM) |
| `operator` | `{"type":"string","description":"操作人"}` | 未列为必填 | 操作人 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":20,"description":"页面大小"}` | 未列为必填 | 页面大小 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "changeType": {
      "type": "string",
      "description": "变更类型: 备份周期/备份日期/备份时段/自动备份"
    },
    "month": {
      "type": "string",
      "description": "查询月份(yyyy-MM)"
    },
    "operator": {
      "type": "string",
      "description": "操作人"
    },
    "pageNum": {
      "type": "integer",
      "format": "int32",
      "example": 1,
      "description": "当前页"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32",
      "example": 20,
      "description": "页面大小"
    }
  },
  "title": "备份配置变更记录查询请求"
}
```

<a id="schema-0c8acaed913e"></a>
## 审核详情列表响应

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `reviewStatus` | `{"type":"string","description":"审核状态（中文描述）"}` | 未列为必填 | 审核状态（中文描述） |
| `roleName` | `{"type":"string","description":"角色名称"}` | 未列为必填 | 角色名称 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
    },
    "reviewStatus": {
      "type": "string",
      "description": "审核状态（中文描述）"
    },
    "roleName": {
      "type": "string",
      "description": "角色名称"
    }
  },
  "title": "审核详情列表响应"
}
```

<a id="schema-a1f301300211"></a>
## 审核进度查询请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `monthDate` | `{"type":"string","description":"月份(yyyy-MM或yyyy-MM-dd格式)"}` | 是 | 月份(yyyy-MM或yyyy-MM-dd格式) |
| `reviewStatus` | `{"type":"integer","format":"int32","description":"审核状态筛选 0未开始 1进行中 2已完成"}` | 未列为必填 | 审核状态筛选 0未开始 1进行中 2已完成 |
| `roleId` | `{"type":"string","description":"审核角色ID"}` | 未列为必填 | 审核角色ID |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "monthDate"
  ],
  "properties": {
    "monthDate": {
      "type": "string",
      "description": "月份(yyyy-MM或yyyy-MM-dd格式)"
    },
    "reviewStatus": {
      "type": "integer",
      "format": "int32",
      "description": "审核状态筛选 0未开始 1进行中 2已完成"
    },
    "roleId": {
      "type": "string",
      "description": "审核角色ID"
    }
  },
  "title": "审核进度查询请求"
}
```

<a id="schema-4d70e6c7f36b"></a>
## 批量保存审核角色分配请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `roleList` | `{"type":"array","description":"角色分配列表","items":{"originalRef":"角色分配项","$ref":"#/definitions/角色分配项"}}`<br>模型：[角色分配项](../models/other.md#schema-ceedc1df7b85) | 未列为必填 | 角色分配列表 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "roleList": {
      "type": "array",
      "description": "角色分配列表",
      "items": {
        "originalRef": "角色分配项",
        "$ref": "#/definitions/角色分配项"
      }
    }
  },
  "title": "批量保存审核角色分配请求"
}
```

<a id="schema-94922cf4ee7d"></a>
## 指标-公共口径关联关系表(字段级)

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"指标口径代码"}` | 未列为必填 | 指标口径代码 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "指标口径代码"
    },
    "caliberName": {
      "type": "string"
    },
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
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
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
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
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "指标-公共口径关联关系表(字段级)"
}
```

<a id="schema-5920a1d0d40c"></a>
## 指标下钻结果表(带维度)

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `calculateErrorReason` | `{"type":"string","description":"计算失败原因"}` | 未列为必填 | 计算失败原因 |
| `calculateStatus` | `{"type":"integer","format":"int32","description":"计算状态(1正常 2异常 )"}` | 未列为必填 | 计算状态(1正常 2异常 ) |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `defineConfirmId` | `{"type":"integer","format":"int64","description":"链路确认表ID"}` | 未列为必填 | 链路确认表ID |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimConfirmContent` | `{"type":"string","description":"维度确认内容详情json(固化数据)"}` | 未列为必填 | 维度确认内容详情json(固化数据) |
| `dimConfirmUser` | `{"type":"string","description":"维度确认人"}` | 未列为必填 | 维度确认人 |
| `drillDownDim` | `{"type":"string","description":"下钻维度(院区、时间、科室)"}` | 未列为必填 | 下钻维度(院区、时间、科室) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `queryDataEndTime` | `{"type":"string","description":"查询数据的结束时间"}` | 未列为必填 | 查询数据的结束时间 |
| `queryDataStartTime` | `{"type":"string","description":"查询数据的开始时间"}` | 未列为必填 | 查询数据的开始时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "calculateErrorReason": {
      "type": "string",
      "description": "计算失败原因"
    },
    "calculateStatus": {
      "type": "integer",
      "format": "int32",
      "description": "计算状态(1正常 2异常 )"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "defineConfirmId": {
      "type": "integer",
      "format": "int64",
      "description": "链路确认表ID"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dimConfirmContent": {
      "type": "string",
      "description": "维度确认内容详情json(固化数据)"
    },
    "dimConfirmUser": {
      "type": "string",
      "description": "维度确认人"
    },
    "drillDownDim": {
      "type": "string",
      "description": "下钻维度(院区、时间、科室)"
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
    "queryDataEndTime": {
      "type": "string",
      "description": "查询数据的结束时间"
    },
    "queryDataStartTime": {
      "type": "string",
      "description": "查询数据的开始时间"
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
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "指标下钻结果表(带维度)"
}
```

<a id="schema-c0bd6a0e0c0f"></a>
## 指标二级下钻维度表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `charType` | `{"type":"string","description":"组件类型"}` | 未列为必填 | 组件类型 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dimKey` | `{"type":"string","description":"维度key"}` | 未列为必填 | 维度key |
| `dimMemo` | `{"type":"string","description":"维度名称"}` | 未列为必填 | 维度名称 |
| `dimName` | `{"type":"string","description":"维度名称"}` | 未列为必填 | 维度名称 |
| `dimTable` | `{"type":"string","description":"维度表"}` | 未列为必填 | 维度表 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `level` | `{"type":"integer","format":"int32","description":"下钻级别"}` | 未列为必填 | 下钻级别 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `preDimKey` | `{"type":"string","description":"上级维度key"}` | 未列为必填 | 上级维度key |
| `preDimMemo` | `{"type":"string","description":"上级维度名称"}` | 未列为必填 | 上级维度名称 |
| `preDimName` | `{"type":"string","description":"上级维度名称"}` | 未列为必填 | 上级维度名称 |
| `preDimTable` | `{"type":"string","description":"上级维度表"}` | 未列为必填 | 上级维度表 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `wdkzKey` | `{"type":"string","description":"扩展维度key"}` | 未列为必填 | 扩展维度key |
| `wdkzLb` | `{"type":"string","description":"1： 扩展维度"}` | 未列为必填 | 1： 扩展维度 |
| `wdkzName` | `{"type":"string","description":"扩展维度名称"}` | 未列为必填 | 扩展维度名称 |
| `wdkzTable` | `{"type":"string","description":"扩展维度表"}` | 未列为必填 | 扩展维度表 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "charType": {
      "type": "string",
      "description": "组件类型"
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
    "dimKey": {
      "type": "string",
      "description": "维度key"
    },
    "dimMemo": {
      "type": "string",
      "description": "维度名称"
    },
    "dimName": {
      "type": "string",
      "description": "维度名称"
    },
    "dimTable": {
      "type": "string",
      "description": "维度表"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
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
    "level": {
      "type": "integer",
      "format": "int32",
      "description": "下钻级别"
    },
    "map": {
      "type": "object"
    },
    "preDimKey": {
      "type": "string",
      "description": "上级维度key"
    },
    "preDimMemo": {
      "type": "string",
      "description": "上级维度名称"
    },
    "preDimName": {
      "type": "string",
      "description": "上级维度名称"
    },
    "preDimTable": {
      "type": "string",
      "description": "上级维度表"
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
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "wdkzKey": {
      "type": "string",
      "description": "扩展维度key"
    },
    "wdkzLb": {
      "type": "string",
      "description": "1： 扩展维度"
    },
    "wdkzName": {
      "type": "string",
      "description": "扩展维度名称"
    },
    "wdkzTable": {
      "type": "string",
      "description": "扩展维度表"
    }
  },
  "title": "指标二级下钻维度表"
}
```

<a id="schema-b9b735de0efc"></a>
## 指标信息表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `additionalComment` | `{"type":"string","description":"补充说明"}` | 未列为必填 | 补充说明 |
| `busiDesc` | `{"type":"string","description":"业务描述"}` | 未列为必填 | 业务描述 |
| `businessActivityId` | `{"type":"integer","format":"int64","description":"业务活动ID"}` | 未列为必填 | 业务活动ID |
| `businessDomainId` | `{"type":"integer","format":"int64","description":"业务域ID"}` | 未列为必填 | 业务域ID |
| `businessSceneId` | `{"type":"integer","format":"int64","description":"业务场景ID"}` | 未列为必填 | 业务场景ID |
| `caliberNum` | `{"type":"integer","format":"int32","description":"口径数量(指标配置了多少口径)"}` | 未列为必填 | 口径数量(指标配置了多少口径) |
| `checkState` | `{"type":"integer","format":"int32","description":"检查状态（进展状态）0未配置，1已配置，2已完成"}` | 未列为必填 | 检查状态（进展状态）0未配置，1已配置，2已完成 |
| `compositeType` | `{"type":"string","description":"复合指标类型(RATE、AVG、SUM、DIFF、GROWTH、IDX)"}` | 未列为必填 | 复合指标类型(RATE、AVG、SUM、DIFF、GROWTH、IDX) |
| `copySourceIndicatorId` | `{"type":"string","description":"复制来源的指标id"}` | 未列为必填 | 复制来源的指标id |
| `createSource` | `{"type":"string","description":"创建来源（系统，skills_麻醉）"}` | 未列为必填 | 创建来源（系统，skills_麻醉） |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataSourceId` | `{"type":"string","description":"数据源字典id"}` | 未列为必填 | 数据源字典id |
| `dataSourceTypeId` | `{"type":"string","description":"指标数据来源类型字典 id"}` | 未列为必填 | 指标数据来源类型字典 id |
| `dataSourceTypeValue` | `{"type":"string","description":"指标数据来源类型字典值"}` | 未列为必填 | 指标数据来源类型字典值 |
| `dataSourceValue` | `{"type":"string","description":"数据源字典值"}` | 未列为必填 | 数据源字典值 |
| `dataTypeId` | `{"type":"string","description":"数据类型字典id"}` | 未列为必填 | 数据类型字典id |
| `dataTypeValue` | `{"type":"string","description":"数据类型字典值"}` | 未列为必填 | 数据类型字典值 |
| `decimalDigit` | `{"type":"integer","format":"int32","description":"小数位数"}` | 未列为必填 | 小数位数 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `evaluationId` | `{"type":"integer","format":"int64","description":"评价标准字典id"}` | 未列为必填 | 评价标准字典id |
| `evaluationValue` | `{"type":"string","description":"评价标准字典值"}` | 未列为必填 | 评价标准字典值 |
| `haveDecimal` | `{"type":"integer","format":"int32","description":"有无小数(0 无  1有)"}` | 未列为必填 | 有无小数(0 无  1有) |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorBusinessCode` | `{"type":"string","description":"指标代码(新指标体系外码)"}` | 未列为必填 | 指标代码(新指标体系外码) |
| `indicatorBusinessName` | `{"type":"string","description":"指标中文名称"}` | 未列为必填 | 指标中文名称 |
| `indicatorCategoryId` | `{"type":"integer","format":"int64","description":"分类id(domain表类型4)"}` | 未列为必填 | 分类id(domain表类型4) |
| `indicatorClassificationFullName` | `{"type":"string","description":"业务域全路径名称"}` | 未列为必填 | 业务域全路径名称 |
| `indicatorClassificationId` | `{"type":"integer","format":"int64","description":"分类id(业务域ID)"}` | 未列为必填 | 分类id(业务域ID) |
| `indicatorId` | `{"type":"string","description":"指标id"}` | 未列为必填 | 指标id |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `indicatorNatureCode` | `{"type":"string","description":"指标性质代码(字典配置代码,如: time_of_period、time_of_point)"}` | 未列为必填 | 指标性质代码(字典配置代码,如: time_of_period、time_of_point) |
| `indicatorOrgId` | `{"type":"integer","format":"int64","description":"归属机构id(domain表类型5)"}` | 未列为必填 | 归属机构id(domain表类型5) |
| `indicatorStandardName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStatus` | `{"type":"integer","format":"int32","description":"指标状态[0待定、1发版、2停用];默认0待定"}` | 未列为必填 | 指标状态[0待定、1发版、2停用];默认0待定 |
| `indicatorType` | `{"type":"integer","format":"int32","description":"指标类型  0原子、1衍生、2复合"}` | 未列为必填 | 指标类型  0原子、1衍生、2复合 |
| `isActual` | `{"type":"integer","format":"int32","description":"是否实时指标 ( 0非 1是)"}` | 未列为必填 | 是否实时指标 ( 0非 1是) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isIncrease` | `{"type":"integer","format":"int32","description":"是否增幅类指标(1是 0否)"}` | 未列为必填 | 是否增幅类指标(1是 0否) |
| `isState` | `{"type":"integer","format":"int32","description":"是否状态指标 ( 0非 1是)"}` | 未列为必填 | 是否状态指标 ( 0非 1是) |
| `logCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `measureObjCode` | `{"type":"string","description":"度量对象编码"}` | 未列为必填 | 度量对象编码 |
| `measureWayCode` | `{"type":"string","description":"度量方式编码"}` | 未列为必填 | 度量方式编码 |
| `parentBusinessCode` | `{"type":"string","description":"父级指标代码"}` | 未列为必填 | 父级指标代码 |
| `parentId` | `{"type":"integer","format":"int64","description":"父指标编码"}` | 未列为必填 | 父指标编码 |
| `parentIndicatorCode` | `{"type":"string","description":"父级指标代码(内码)"}` | 未列为必填 | 父级指标代码(内码) |
| `percentType` | `{"type":"integer","format":"int32","description":"比率类型"}` | 未列为必填 | 比率类型 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `searchKeyWord` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `stateType` | `{"type":"integer","format":"int32","description":"如果是状态指标，数据类型：1平均值，2最后一天"}` | 未列为必填 | 如果是状态指标，数据类型：1平均值，2最后一天 |
| `statisticalFrequencyId` | `{"type":"integer","format":"int64","description":"采集频率字典id"}` | 未列为必填 | 采集频率字典id |
| `statisticalFrequencyValue` | `{"type":"string","description":"采集频率字典值"}` | 未列为必填 | 采集频率字典值 |
| `supplementRuleValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `timeSumWayCode` | `{"type":"string","description":"时间汇总方式代码(字典配置代码)"}` | 未列为必填 | 时间汇总方式代码(字典配置代码) |
| `type` | `{"type":"integer","format":"int32","description":"类别(1 当前生效指标  2 待上线指标)"}` | 未列为必填 | 类别(1 当前生效指标  2 待上线指标) |
| `unitId` | `{"type":"integer","format":"int64","description":"指标单位字典id"}` | 未列为必填 | 指标单位字典id |
| `unitValue` | `{"type":"string","description":"指标单位字典值"}` | 未列为必填 | 指标单位字典值 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `usedParentDatasource` | `{"type":"integer","format":"int32","description":"是否沿用原子指标数据源配置(1是 0否)"}` | 未列为必填 | 是否沿用原子指标数据源配置(1是 0否) |
| `yearonyearAlgorithm` | `{"type":"integer","format":"int32","description":"同比算法 0 bq-tq/tq  1bq-tq"}` | 未列为必填 | 同比算法 0 bq-tq/tq  1bq-tq |
| `zbRuleCode` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "additionalComment": {
      "type": "string",
      "description": "补充说明"
    },
    "busiDesc": {
      "type": "string",
      "description": "业务描述"
    },
    "businessActivityId": {
      "type": "integer",
      "format": "int64",
      "description": "业务活动ID"
    },
    "businessDomainId": {
      "type": "integer",
      "format": "int64",
      "description": "业务域ID"
    },
    "businessSceneId": {
      "type": "integer",
      "format": "int64",
      "description": "业务场景ID"
    },
    "caliberNum": {
      "type": "integer",
      "format": "int32",
      "description": "口径数量(指标配置了多少口径)"
    },
    "checkState": {
      "type": "integer",
      "format": "int32",
      "description": "检查状态（进展状态）0未配置，1已配置，2已完成"
    },
    "compositeType": {
      "type": "string",
      "description": "复合指标类型(RATE、AVG、SUM、DIFF、GROWTH、IDX)"
    },
    "copySourceIndicatorId": {
      "type": "string",
      "description": "复制来源的指标id"
    },
    "createSource": {
      "type": "string",
      "description": "创建来源（系统，skills_麻醉）"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataSourceId": {
      "type": "string",
      "description": "数据源字典id"
    },
    "dataSourceTypeId": {
      "type": "string",
      "description": "指标数据来源类型字典 id"
    },
    "dataSourceTypeValue": {
      "type": "string",
      "description": "指标数据来源类型字典值"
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
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "evaluationId": {
      "type": "integer",
      "format": "int64",
      "description": "评价标准字典id"
    },
    "evaluationValue": {
      "type": "string",
      "description": "评价标准字典值"
    },
    "haveDecimal": {
      "type": "integer",
      "format": "int32",
      "description": "有无小数(0 无  1有)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorBusinessCode": {
      "type": "string",
      "description": "指标代码(新指标体系外码)"
    },
    "indicatorBusinessName": {
      "type": "string",
      "description": "指标中文名称"
    },
    "indicatorCategoryId": {
      "type": "integer",
      "format": "int64",
      "description": "分类id(domain表类型4)"
    },
    "indicatorClassificationFullName": {
      "type": "string",
      "description": "业务域全路径名称"
    },
    "indicatorClassificationId": {
      "type": "integer",
      "format": "int64",
      "description": "分类id(业务域ID)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标id"
    },
    "indicatorName": {
      "type": "string",
      "description": "指标名称"
    },
    "indicatorNatureCode": {
      "type": "string",
      "description": "指标性质代码(字典配置代码,如: time_of_period、time_of_point)"
    },
    "indicatorOrgId": {
      "type": "integer",
      "format": "int64",
      "description": "归属机构id(domain表类型5)"
    },
    "indicatorStandardName": {
      "type": "string"
    },
    "indicatorStatus": {
      "type": "integer",
      "format": "int32",
      "description": "指标状态[0待定、1发版、2停用];默认0待定"
    },
    "indicatorType": {
      "type": "integer",
      "format": "int32",
      "description": "指标类型  0原子、1衍生、2复合"
    },
    "isActual": {
      "type": "integer",
      "format": "int32",
      "description": "是否实时指标 ( 0非 1是)"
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
    "isIncrease": {
      "type": "integer",
      "format": "int32",
      "description": "是否增幅类指标(1是 0否)"
    },
    "isState": {
      "type": "integer",
      "format": "int32",
      "description": "是否状态指标 ( 0非 1是)"
    },
    "logCount": {
      "type": "integer",
      "format": "int64"
    },
    "map": {
      "type": "object"
    },
    "measureObjCode": {
      "type": "string",
      "description": "度量对象编码"
    },
    "measureWayCode": {
      "type": "string",
      "description": "度量方式编码"
    },
    "parentBusinessCode": {
      "type": "string",
      "description": "父级指标代码"
    },
    "parentId": {
      "type": "integer",
      "format": "int64",
      "description": "父指标编码"
    },
    "parentIndicatorCode": {
      "type": "string",
      "description": "父级指标代码(内码)"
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
    "searchKeyWord": {
      "type": "string"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "stateType": {
      "type": "integer",
      "format": "int32",
      "description": "如果是状态指标，数据类型：1平均值，2最后一天"
    },
    "statisticalFrequencyId": {
      "type": "integer",
      "format": "int64",
      "description": "采集频率字典id"
    },
    "statisticalFrequencyValue": {
      "type": "string",
      "description": "采集频率字典值"
    },
    "supplementRuleValue": {
      "type": "string"
    },
    "timeSumWayCode": {
      "type": "string",
      "description": "时间汇总方式代码(字典配置代码)"
    },
    "type": {
      "type": "integer",
      "format": "int32",
      "description": "类别(1 当前生效指标  2 待上线指标)"
    },
    "unitId": {
      "type": "integer",
      "format": "int64",
      "description": "指标单位字典id"
    },
    "unitValue": {
      "type": "string",
      "description": "指标单位字典值"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "usedParentDatasource": {
      "type": "integer",
      "format": "int32",
      "description": "是否沿用原子指标数据源配置(1是 0否)"
    },
    "yearonyearAlgorithm": {
      "type": "integer",
      "format": "int32",
      "description": "同比算法 0 bq-tq/tq  1bq-tq"
    },
    "zbRuleCode": {
      "type": "string"
    }
  },
  "title": "指标信息表"
}
```

<a id="schema-c241c31325b7"></a>
## 指标口径确认表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberConfirmContent` | `{"type":"string","description":"口径确认内容详情json(固化数据)"}` | 未列为必填 | 口径确认内容详情json(固化数据) |
| `caliberConfirmStatus` | `{"type":"integer","format":"int32","description":"口径确认状态（1确认 0未确认）"}` | 未列为必填 | 口径确认状态（1确认 0未确认） |
| `caliberConfirmUser` | `{"type":"string","description":"口径确认人"}` | 未列为必填 | 口径确认人 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"口径类型(0原子、2复合)"}` | 未列为必填 | 口径类型(0原子、2复合) |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isSegmentCaliber` | `{"type":"integer","format":"int32","description":"是否多段子口径(1是 0否)"}` | 未列为必填 | 是否多段子口径(1是 0否) |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberConfirmContent": {
      "type": "string",
      "description": "口径确认内容详情json(固化数据)"
    },
    "caliberConfirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "口径确认状态（1确认 0未确认）"
    },
    "caliberConfirmUser": {
      "type": "string",
      "description": "口径确认人"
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
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "口径类型(0原子、2复合)"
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
    "isSegmentCaliber": {
      "type": "integer",
      "format": "int32",
      "description": "是否多段子口径(1是 0否)"
    },
    "map": {
      "type": "object"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "指标口径确认表"
}
```

<a id="schema-9487560ab92e"></a>
## 指标数据版本对比-单个版本值请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"主口径编码"}` | 是 | 主口径编码 |
| `monthDate` | `{"type":"string","example":"2026-08","description":"月度时间(yyyy-MM)"}` | 是 | 月度时间(yyyy-MM) |
| `recordId` | `{"type":"integer","format":"int64","description":"备份记录ID"}` | 是 | 备份记录ID |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "caliberCode",
    "monthDate",
    "recordId"
  ],
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "主口径编码"
    },
    "monthDate": {
      "type": "string",
      "example": "2026-08",
      "description": "月度时间(yyyy-MM)"
    },
    "recordId": {
      "type": "integer",
      "format": "int64",
      "description": "备份记录ID"
    }
  },
  "title": "指标数据版本对比-单个版本值请求"
}
```

<a id="schema-1d854ab23dc5"></a>
## 指标数据版本对比-可对比指标下拉列表请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `keyword` | `{"type":"string","description":"关键字过滤（口径编码/名称模糊匹配）"}` | 未列为必填 | 关键字过滤（口径编码/名称模糊匹配） |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "keyword": {
      "type": "string",
      "description": "关键字过滤（口径编码/名称模糊匹配）"
    }
  },
  "title": "指标数据版本对比-可对比指标下拉列表请求"
}
```

<a id="schema-3b617823ecbf"></a>
## 指标模型关联关系表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableName` | `{"type":"string","description":"模型表名"}` | 未列为必填 | 模型表名 |
| `tableType` | `{"type":"string","description":"表类型(ads/dws)"}` | 未列为必填 | 表类型(ads/dws) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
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
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableName": {
      "type": "string",
      "description": "模型表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(ads/dws)"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "指标模型关联关系表"
}
```

<a id="schema-d6bc6ec41fe2"></a>
## 数据核对确认日志表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `confirmDept` | `{"type":"string","description":"院方确认科室"}` | 未列为必填 | 院方确认科室 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataCheckContent` | `{"type":"string","description":"数据核对内容详情json(固化数据)"}` | 未列为必填 | 数据核对内容详情json(固化数据) |
| `dataCheckStatus` | `{"type":"integer","format":"int32","description":"数据核对状态（1确认 0取消确认）"}` | 未列为必填 | 数据核对状态（1确认 0取消确认） |
| `dataCheckUser` | `{"type":"string","description":"数据核对人"}` | 未列为必填 | 数据核对人 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalConfirmUser` | `{"type":"string","description":"院方确认人"}` | 未列为必填 | 院方确认人 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"口径类型(0原子、2复合)"}` | 未列为必填 | 口径类型(0原子、2复合) |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorValue` | `{"type":"string","description":"指标值(只有首页的全院维度展示值)"}` | 未列为必填 | 指标值(只有首页的全院维度展示值) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `queryDataEndTime` | `{"type":"string","description":"查询数据的结束时间"}` | 未列为必填 | 查询数据的结束时间 |
| `queryDataStartTime` | `{"type":"string","description":"查询数据的开始时间"}` | 未列为必填 | 查询数据的开始时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `responsibilityDept` | `{"type":"string","description":"负责部门"}` | 未列为必填 | 负责部门 |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "confirmDept": {
      "type": "string",
      "description": "院方确认科室"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataCheckContent": {
      "type": "string",
      "description": "数据核对内容详情json(固化数据)"
    },
    "dataCheckStatus": {
      "type": "integer",
      "format": "int32",
      "description": "数据核对状态（1确认 0取消确认）"
    },
    "dataCheckUser": {
      "type": "string",
      "description": "数据核对人"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hospitalConfirmUser": {
      "type": "string",
      "description": "院方确认人"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "口径类型(0原子、2复合)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorValue": {
      "type": "string",
      "description": "指标值(只有首页的全院维度展示值)"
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
    "queryDataEndTime": {
      "type": "string",
      "description": "查询数据的结束时间"
    },
    "queryDataStartTime": {
      "type": "string",
      "description": "查询数据的开始时间"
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
    "responsibilityDept": {
      "type": "string",
      "description": "负责部门"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "数据核对确认日志表"
}
```

<a id="schema-bc5379ca0cdd"></a>
## 数据核对确认表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `confirmDept` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dataCheckContent` | `{"type":"string","description":"数据核对内容详情json(固化数据)"}` | 未列为必填 | 数据核对内容详情json(固化数据) |
| `dataCheckStatus` | `{"type":"integer","format":"int32","description":"数据核对状态（1确认 0未确认）"}` | 未列为必填 | 数据核对状态（1确认 0未确认） |
| `dataCheckUser` | `{"type":"string","description":"数据核对人"}` | 未列为必填 | 数据核对人 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `hospitalConfirmUser` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"口径类型(0原子、2复合)"}` | 未列为必填 | 口径类型(0原子、2复合) |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorValue` | `{"type":"string","description":"指标值(只有首页的全院维度展示值)"}` | 未列为必填 | 指标值(只有首页的全院维度展示值) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `queryDataEndTime` | `{"type":"string","description":"查询数据的结束时间"}` | 未列为必填 | 查询数据的结束时间 |
| `queryDataStartTime` | `{"type":"string","description":"查询数据的开始时间"}` | 未列为必填 | 查询数据的开始时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `responsibilityDept` | `{"type":"string","description":"负责部门"}` | 未列为必填 | 负责部门 |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "confirmDept": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dataCheckContent": {
      "type": "string",
      "description": "数据核对内容详情json(固化数据)"
    },
    "dataCheckStatus": {
      "type": "integer",
      "format": "int32",
      "description": "数据核对状态（1确认 0未确认）"
    },
    "dataCheckUser": {
      "type": "string",
      "description": "数据核对人"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "hospitalConfirmUser": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "口径类型(0原子、2复合)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorValue": {
      "type": "string",
      "description": "指标值(只有首页的全院维度展示值)"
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
    "queryDataEndTime": {
      "type": "string",
      "description": "查询数据的结束时间"
    },
    "queryDataStartTime": {
      "type": "string",
      "description": "查询数据的开始时间"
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
    "responsibilityDept": {
      "type": "string",
      "description": "负责部门"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "数据核对确认表"
}
```

<a id="schema-c2c24a9f7af4"></a>
## 更新数据截止日期请求

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `depTableName` | `{"type":"string","description":"依赖表名"}` | 是 | 依赖表名 |
| `persistDate` | `{"description":"数据截止日期","originalRef":"Timestamp","$ref":"#/definitions/Timestamp"}`<br>模型：[Timestamp](../models/T.md#schema-19eabc961735) | 是 | 数据截止日期 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |

完整 Schema：

```json
{
  "type": "object",
  "required": [
    "depTableName",
    "persistDate"
  ],
  "properties": {
    "depTableName": {
      "type": "string",
      "description": "依赖表名"
    },
    "persistDate": {
      "description": "数据截止日期",
      "originalRef": "Timestamp",
      "$ref": "#/definitions/Timestamp"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    }
  },
  "title": "更新数据截止日期请求"
}
```

<a id="schema-962e1f8aca0b"></a>
## 权限菜单表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `children` | `{"type":"array","items":{"originalRef":"权限菜单表","$ref":"#/definitions/权限菜单表"}}`<br>模型：[权限菜单表](../models/other.md#schema-962e1f8aca0b) | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string","description":"菜单名称"}` | 未列为必填 | 菜单名称 |
| `nodeStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentId` | `{"type":"integer","format":"int64","description":"父级ID"}` | 未列为必填 | 父级ID |
| `platMenuId` | `{"type":"string","description":"权限系统菜单ID"}` | 未列为必填 | 权限系统菜单ID |
| `platMenuUrl` | `{"type":"string","description":"权限系统菜单URL"}` | 未列为必填 | 权限系统菜单URL |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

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
    "map": {
      "type": "object"
    },
    "menuName": {
      "type": "string",
      "description": "菜单名称"
    },
    "nodeStatus": {
      "type": "string"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "权限菜单表"
}
```

<a id="schema-3ae09d672c4d"></a>
## 模型-公共口径关联关系表(表级)

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"节点ID"}` | 未列为必填 | 节点ID |
| `tableName` | `{"type":"string","description":"模型表名"}` | 未列为必填 | 模型表名 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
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
    "map": {
      "type": "object"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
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
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "节点ID"
    },
    "tableName": {
      "type": "string",
      "description": "模型表名"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "模型-公共口径关联关系表(表级)"
}
```

<a id="schema-e775ce4b76b0"></a>
## 模型所使用的源表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `masterTableId` | `{"type":"integer","format":"int64","description":"主表ID"}` | 未列为必填 | 主表ID |
| `masterTableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `masterTableType` | `{"type":"string","description":"表类型(dws/ads)"}` | 未列为必填 | 表类型(dws/ads) |
| `planStepId` | `{"type":"integer","format":"int64","description":"步骤对应的ID"}` | 未列为必填 | 步骤对应的ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sourceTableId` | `{"type":"integer","format":"int64","description":"来源表ID"}` | 未列为必填 | 来源表ID |
| `sourceTableName` | `{"type":"string","description":"来源表名"}` | 未列为必填 | 来源表名 |
| `tableChildItemId` | `{"type":"integer","format":"int64","description":"表子节点ID"}` | 未列为必填 | 表子节点ID |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "masterTableId": {
      "type": "integer",
      "format": "int64",
      "description": "主表ID"
    },
    "masterTableName": {
      "type": "string",
      "description": "表名"
    },
    "masterTableType": {
      "type": "string",
      "description": "表类型(dws/ads)"
    },
    "planStepId": {
      "type": "integer",
      "format": "int64",
      "description": "步骤对应的ID"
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
    "sourceTableId": {
      "type": "integer",
      "format": "int64",
      "description": "来源表ID"
    },
    "sourceTableName": {
      "type": "string",
      "description": "来源表名"
    },
    "tableChildItemId": {
      "type": "integer",
      "format": "int64",
      "description": "表子节点ID"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "模型所使用的源表"
}
```

<a id="schema-406f978173a5"></a>
## 系统总览配置表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `menuName` | `{"type":"string","description":"父级菜单名称"}` | 未列为必填 | 父级菜单名称 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码(yyjc/zlzb/jxkh)"}` | 未列为必填 | 系统代码(yyjc/zlzb/jxkh) |
| `sysMenuId` | `{"type":"string","description":"父级菜单ID(权限平台系统对应的根菜单ID)"}` | 未列为必填 | 父级菜单ID(权限平台系统对应的根菜单ID) |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "map": {
      "type": "object"
    },
    "menuName": {
      "type": "string",
      "description": "父级菜单名称"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "系统总览配置表"
}
```

<a id="schema-2867390a18c6"></a>
## 菜单-公共口径关联关系表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberPublicId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `pubCaliberCode` | `{"type":"string","description":"公共口径代码"}` | 未列为必填 | 公共口径代码 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberPublicId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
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
    "map": {
      "type": "object"
    },
    "pubCaliberCode": {
      "type": "string",
      "description": "公共口径代码"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "菜单-公共口径关联关系表"
}
```

<a id="schema-54787191d18c"></a>
## 菜单-画布-指标关联关系表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "菜单-画布-指标关联关系表"
}
```

<a id="schema-ceedc1df7b85"></a>
## 角色分配项

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `firstReviewJsdm` | `{"type":"string","description":"一级审核角色代码"}` | 未列为必填 | 一级审核角色代码 |
| `firstReviewJsmc` | `{"type":"string","description":"一级审核角色名称"}` | 未列为必填 | 一级审核角色名称 |
| `firstReviewRoleId` | `{"type":"string","description":"一级审核角色ID"}` | 未列为必填 | 一级审核角色ID |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `secondReviewJsdm` | `{"type":"string","description":"二级审核角色代码"}` | 未列为必填 | 二级审核角色代码 |
| `secondReviewJsmc` | `{"type":"string","description":"二级审核角色名称"}` | 未列为必填 | 二级审核角色名称 |
| `secondReviewRoleId` | `{"type":"string","description":"二级审核角色ID"}` | 未列为必填 | 二级审核角色ID |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "firstReviewJsdm": {
      "type": "string",
      "description": "一级审核角色代码"
    },
    "firstReviewJsmc": {
      "type": "string",
      "description": "一级审核角色名称"
    },
    "firstReviewRoleId": {
      "type": "string",
      "description": "一级审核角色ID"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "secondReviewJsdm": {
      "type": "string",
      "description": "二级审核角色代码"
    },
    "secondReviewJsmc": {
      "type": "string",
      "description": "二级审核角色名称"
    },
    "secondReviewRoleId": {
      "type": "string",
      "description": "二级审核角色ID"
    }
  },
  "title": "角色分配项"
}
```

<a id="schema-b3bbcbece641"></a>
## 质量指标补录日志表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `dateType` | `{"type":"string","description":"日期类型(month 月度、quarter 季度、year 年度)"}` | 未列为必填 | 日期类型(month 月度、quarter 季度、year 年度) |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dim1Key` | `{"type":"string","description":"维度key1"}` | 未列为必填 | 维度key1 |
| `dim1Name` | `{"type":"string","description":"维度1名称"}` | 未列为必填 | 维度1名称 |
| `dim1Value` | `{"type":"integer","format":"int64","description":"维度1值"}` | 未列为必填 | 维度1值 |
| `dim1ValueName` | `{"type":"string","description":"维度1值的名称"}` | 未列为必填 | 维度1值的名称 |
| `dim2Key` | `{"type":"string","description":"维度key2"}` | 未列为必填 | 维度key2 |
| `dim2Name` | `{"type":"string","description":"维度2名称"}` | 未列为必填 | 维度2名称 |
| `dim2Value` | `{"type":"integer","format":"int64","description":"维度2值"}` | 未列为必填 | 维度2值 |
| `dim2ValueName` | `{"type":"string","description":"维度2值的名称"}` | 未列为必填 | 维度2值的名称 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimRelationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimSupplementDate` | `{"type":"string","format":"date-time","description":"月份(YYYY-MM-01)"}` | 未列为必填 | 月份(YYYY-MM-01) |
| `filledBy` | `{"type":"string","description":"填报人"}` | 未列为必填 | 填报人 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"0未提交、1待审核、2审核通过、3审核未通过"}` | 未列为必填 | 0未提交、1待审核、2审核通过、3审核未通过 |
| `suppletmentRemark` | `{"type":"string","description":"补录说明"}` | 未列为必填 | 补录说明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `value` | `{"type":"number","format":"double","description":"补录值"}` | 未列为必填 | 补录值 |
| `verifyBy` | `{"type":"string","description":"审核人"}` | 未列为必填 | 审核人 |
| `verifyTime` | `{"type":"string","format":"date-time","description":"审核时间"}` | 未列为必填 | 审核时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "dateType": {
      "type": "string",
      "description": "日期类型(month 月度、quarter 季度、year 年度)"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "dim1Key": {
      "type": "string",
      "description": "维度key1"
    },
    "dim1Name": {
      "type": "string",
      "description": "维度1名称"
    },
    "dim1Value": {
      "type": "integer",
      "format": "int64",
      "description": "维度1值"
    },
    "dim1ValueName": {
      "type": "string",
      "description": "维度1值的名称"
    },
    "dim2Key": {
      "type": "string",
      "description": "维度key2"
    },
    "dim2Name": {
      "type": "string",
      "description": "维度2名称"
    },
    "dim2Value": {
      "type": "integer",
      "format": "int64",
      "description": "维度2值"
    },
    "dim2ValueName": {
      "type": "string",
      "description": "维度2值的名称"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64"
    },
    "dimSupplementDate": {
      "type": "string",
      "format": "date-time",
      "description": "月份(YYYY-MM-01)"
    },
    "filledBy": {
      "type": "string",
      "description": "填报人"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院代理键"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
      "type": "integer",
      "format": "int32",
      "description": "0未提交、1待审核、2审核通过、3审核未通过"
    },
    "suppletmentRemark": {
      "type": "string",
      "description": "补录说明"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "value": {
      "type": "number",
      "format": "double",
      "description": "补录值"
    },
    "verifyBy": {
      "type": "string",
      "description": "审核人"
    },
    "verifyTime": {
      "type": "string",
      "format": "date-time",
      "description": "审核时间"
    }
  },
  "title": "质量指标补录日志表"
}
```

<a id="schema-4e1ca43e5781"></a>
## 质量指标补录结果表--分院分月

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `denominatorValue` | `{"type":"number","description":"分母"}` | 未列为必填 | 分母 |
| `dimMonth` | `{"type":"string","format":"date-time","description":"月份(YYYY-MM-01)"}` | 未列为必填 | 月份(YYYY-MM-01) |
| `hospitalKey` | `{"type":"integer","format":"int32","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `hospitalSoid` | `{"type":"string","description":"医院soid"}` | 未列为必填 | 医院soid |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `moleculeValue` | `{"type":"number","description":"分子"}` | 未列为必填 | 分子 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeKey` | `{"type":"string","format":"date-time","description":"时间代理键"}` | 未列为必填 | 时间代理键 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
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
    "denominatorValue": {
      "type": "number",
      "description": "分母"
    },
    "dimMonth": {
      "type": "string",
      "format": "date-time",
      "description": "月份(YYYY-MM-01)"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32",
      "description": "医院代理键"
    },
    "hospitalSoid": {
      "type": "string",
      "description": "医院soid"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
    "moleculeValue": {
      "type": "number",
      "description": "分子"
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
    "timeKey": {
      "type": "string",
      "format": "date-time",
      "description": "时间代理键"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "质量指标补录结果表--分院分月"
}
```

<a id="schema-3330d2b34115"></a>
## 质量指标补录结果表--分院分月_1

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dim1Key` | `{"type":"string","description":"维度key1"}` | 未列为必填 | 维度key1 |
| `dim1Name` | `{"type":"string","description":"维度1名称"}` | 未列为必填 | 维度1名称 |
| `dim1Value` | `{"type":"integer","format":"int64","description":"维度1值"}` | 未列为必填 | 维度1值 |
| `dim1ValueName` | `{"type":"string","description":"维度1值的名称"}` | 未列为必填 | 维度1值的名称 |
| `dim2Key` | `{"type":"string","description":"维度key2"}` | 未列为必填 | 维度key2 |
| `dim2Name` | `{"type":"string","description":"维度2名称"}` | 未列为必填 | 维度2名称 |
| `dim2Value` | `{"type":"integer","format":"int64","description":"维度2值"}` | 未列为必填 | 维度2值 |
| `dim2ValueName` | `{"type":"string","description":"维度2值的名称"}` | 未列为必填 | 维度2值的名称 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimMonth` | `{"type":"string","format":"date-time","description":"月份(YYYY-MM-01)"}` | 未列为必填 | 月份(YYYY-MM-01) |
| `dimRelationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `filledBy` | `{"type":"string","description":"填报人"}` | 未列为必填 | 填报人 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"0未提交、1待审核、2审核通过、3审核未通过"}` | 未列为必填 | 0未提交、1待审核、2审核通过、3审核未通过 |
| `suppletmentRemark` | `{"type":"string","description":"补录说明"}` | 未列为必填 | 补录说明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `value` | `{"type":"number","format":"double","description":"补录值"}` | 未列为必填 | 补录值 |
| `verifyBy` | `{"type":"string","description":"审核人"}` | 未列为必填 | 审核人 |
| `verifyTime` | `{"type":"string","format":"date-time","description":"审核时间"}` | 未列为必填 | 审核时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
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
    "dim1Key": {
      "type": "string",
      "description": "维度key1"
    },
    "dim1Name": {
      "type": "string",
      "description": "维度1名称"
    },
    "dim1Value": {
      "type": "integer",
      "format": "int64",
      "description": "维度1值"
    },
    "dim1ValueName": {
      "type": "string",
      "description": "维度1值的名称"
    },
    "dim2Key": {
      "type": "string",
      "description": "维度key2"
    },
    "dim2Name": {
      "type": "string",
      "description": "维度2名称"
    },
    "dim2Value": {
      "type": "integer",
      "format": "int64",
      "description": "维度2值"
    },
    "dim2ValueName": {
      "type": "string",
      "description": "维度2值的名称"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimMonth": {
      "type": "string",
      "format": "date-time",
      "description": "月份(YYYY-MM-01)"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64"
    },
    "filledBy": {
      "type": "string",
      "description": "填报人"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院代理键"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
      "type": "integer",
      "format": "int32",
      "description": "0未提交、1待审核、2审核通过、3审核未通过"
    },
    "suppletmentRemark": {
      "type": "string",
      "description": "补录说明"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "value": {
      "type": "number",
      "format": "double",
      "description": "补录值"
    },
    "verifyBy": {
      "type": "string",
      "description": "审核人"
    },
    "verifyTime": {
      "type": "string",
      "format": "date-time",
      "description": "审核时间"
    }
  },
  "title": "质量指标补录结果表--分院分月_1"
}
```

<a id="schema-bc9a59b25f98"></a>
## 质量指标补录结果表--分院分月_2

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `caliberName` | `{"type":"string","description":"口径名称"}` | 未列为必填 | 口径名称 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dim1Key` | `{"type":"string","description":"维度key1"}` | 未列为必填 | 维度key1 |
| `dim1Name` | `{"type":"string","description":"维度1名称"}` | 未列为必填 | 维度1名称 |
| `dim1Value` | `{"type":"integer","format":"int64","description":"维度1值"}` | 未列为必填 | 维度1值 |
| `dim1ValueName` | `{"type":"string","description":"维度1值的名称"}` | 未列为必填 | 维度1值的名称 |
| `dim2Key` | `{"type":"string","description":"维度key2"}` | 未列为必填 | 维度key2 |
| `dim2Name` | `{"type":"string","description":"维度2名称"}` | 未列为必填 | 维度2名称 |
| `dim2Value` | `{"type":"integer","format":"int64","description":"维度2值"}` | 未列为必填 | 维度2值 |
| `dim2ValueName` | `{"type":"string","description":"维度2值的名称"}` | 未列为必填 | 维度2值的名称 |
| `dimConfigId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dimQuarter` | `{"type":"string","format":"date-time","description":"月份(YYYY-MM-01)"}` | 未列为必填 | 月份(YYYY-MM-01) |
| `dimRelationId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `filledBy` | `{"type":"string","description":"填报人"}` | 未列为必填 | 填报人 |
| `hospitalKey` | `{"type":"integer","format":"int64","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `indicatorName` | `{"type":"string","description":"指标名称"}` | 未列为必填 | 指标名称 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `status` | `{"type":"integer","format":"int32","description":"0未提交、1待审核、2审核通过、3审核未通过"}` | 未列为必填 | 0未提交、1待审核、2审核通过、3审核未通过 |
| `suppletmentRemark` | `{"type":"string","description":"补录说明"}` | 未列为必填 | 补录说明 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |
| `value` | `{"type":"number","format":"double","description":"补录值"}` | 未列为必填 | 补录值 |
| `verifyBy` | `{"type":"string","description":"审核人"}` | 未列为必填 | 审核人 |
| `verifyTime` | `{"type":"string","format":"date-time","description":"审核时间"}` | 未列为必填 | 审核时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "caliberName": {
      "type": "string",
      "description": "口径名称"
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
    "dim1Key": {
      "type": "string",
      "description": "维度key1"
    },
    "dim1Name": {
      "type": "string",
      "description": "维度1名称"
    },
    "dim1Value": {
      "type": "integer",
      "format": "int64",
      "description": "维度1值"
    },
    "dim1ValueName": {
      "type": "string",
      "description": "维度1值的名称"
    },
    "dim2Key": {
      "type": "string",
      "description": "维度key2"
    },
    "dim2Name": {
      "type": "string",
      "description": "维度2名称"
    },
    "dim2Value": {
      "type": "integer",
      "format": "int64",
      "description": "维度2值"
    },
    "dim2ValueName": {
      "type": "string",
      "description": "维度2值的名称"
    },
    "dimConfigId": {
      "type": "integer",
      "format": "int64"
    },
    "dimQuarter": {
      "type": "string",
      "format": "date-time",
      "description": "月份(YYYY-MM-01)"
    },
    "dimRelationId": {
      "type": "integer",
      "format": "int64"
    },
    "filledBy": {
      "type": "string",
      "description": "填报人"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int64",
      "description": "医院代理键"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
      "type": "integer",
      "format": "int32",
      "description": "0未提交、1待审核、2审核通过、3审核未通过"
    },
    "suppletmentRemark": {
      "type": "string",
      "description": "补录说明"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    },
    "value": {
      "type": "number",
      "format": "double",
      "description": "补录值"
    },
    "verifyBy": {
      "type": "string",
      "description": "审核人"
    },
    "verifyTime": {
      "type": "string",
      "format": "date-time",
      "description": "审核时间"
    }
  },
  "title": "质量指标补录结果表--分院分月_2"
}
```

<a id="schema-d524e156cb92"></a>
## 质量指标补录结果表--科室按月补录

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createTime` | `{"type":"string","format":"date-time","description":"createTime"}` | 未列为必填 | createTime |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `denominatorValue` | `{"type":"number","description":"分母"}` | 未列为必填 | 分母 |
| `deptKey` | `{"type":"integer","format":"int32","description":"科室代理键"}` | 未列为必填 | 科室代理键 |
| `dimMonth` | `{"type":"string","format":"date-time","description":"月份(YYYY-MM-01)"}` | 未列为必填 | 月份(YYYY-MM-01) |
| `hospitalKey` | `{"type":"integer","format":"int32","description":"医院代理键"}` | 未列为必填 | 医院代理键 |
| `hospitalSoid` | `{"type":"string","description":"医院soid"}` | 未列为必填 | 医院soid |
| `id` | `{"type":"integer","format":"int64","description":"id"}` | 未列为必填 | id |
| `indicatorId` | `{"type":"string","description":"指标编码"}` | 未列为必填 | 指标编码 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `moleculeValue` | `{"type":"number","description":"分子"}` | 未列为必填 | 分子 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `timeKey` | `{"type":"string","format":"date-time","description":"时间代理键"}` | 未列为必填 | 时间代理键 |
| `updateTime` | `{"type":"string","format":"date-time","description":"updateTime"}` | 未列为必填 | updateTime |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "createTime"
    },
    "deletedTime": {
      "type": "string",
      "format": "date-time",
      "description": "删除时间"
    },
    "denominatorValue": {
      "type": "number",
      "description": "分母"
    },
    "deptKey": {
      "type": "integer",
      "format": "int32",
      "description": "科室代理键"
    },
    "dimMonth": {
      "type": "string",
      "format": "date-time",
      "description": "月份(YYYY-MM-01)"
    },
    "hospitalKey": {
      "type": "integer",
      "format": "int32",
      "description": "医院代理键"
    },
    "hospitalSoid": {
      "type": "string",
      "description": "医院soid"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "id"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标编码"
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
    "moleculeValue": {
      "type": "number",
      "description": "分子"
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
    "timeKey": {
      "type": "string",
      "format": "date-time",
      "description": "时间代理键"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "updateTime"
    }
  },
  "title": "质量指标补录结果表--科室按月补录"
}
```

<a id="schema-da96da254370"></a>
## 链路确认表

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `calculateErrorReason` | `{"type":"string","description":"计算失败原因"}` | 未列为必填 | 计算失败原因 |
| `calculateStatus` | `{"type":"integer","format":"int32","description":"计算状态(1正常 2异常 )"}` | 未列为必填 | 计算状态(1正常 2异常 ) |
| `calculateType` | `{"type":"integer","format":"int32","description":"计算类型(1首页指标计算、2下钻计算 3明细计算)"}` | 未列为必填 | 计算类型(1首页指标计算、2下钻计算 3明细计算) |
| `caliberCode` | `{"type":"string","description":"口径代码"}` | 未列为必填 | 口径代码 |
| `chainConfirmContent` | `{"type":"string","description":"链路确认内容详情json(固化数据)"}` | 未列为必填 | 链路确认内容详情json(固化数据) |
| `chainConfirmStatus` | `{"type":"integer","format":"int32","description":"链路确认状态（1确认 0未确认）"}` | 未列为必填 | 链路确认状态（1确认 0未确认） |
| `chainConfirmUser` | `{"type":"string","description":"链路确认人"}` | 未列为必填 | 链路确认人 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `dfSyncStatus` | `{"type":"integer","format":"int32","description":"DF同步状态(0未同步 1已同步)"}` | 未列为必填 | DF同步状态(0未同步 1已同步) |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `indicatorCaliberType` | `{"type":"integer","format":"int32","description":"口径类型(0原子、2复合)"}` | 未列为必填 | 口径类型(0原子、2复合) |
| `indicatorId` | `{"type":"string","description":"指标ID"}` | 未列为必填 | 指标ID |
| `indicatorValue` | `{"type":"string","description":"指标值(只有首页的全院维度展示值)"}` | 未列为必填 | 指标值(只有首页的全院维度展示值) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `nextStepProcess` | `{"type":"string","description":"下一步处理"}` | 未列为必填 | 下一步处理 |
| `problemDetail` | `{"type":"string","description":"问题详情"}` | 未列为必填 | 问题详情 |
| `problemSegment` | `{"type":"string","description":"问题段(ads/dws/hdw/ods)"}` | 未列为必填 | 问题段(ads/dws/hdw/ods) |
| `queryDataEndTime` | `{"type":"string","description":"查询数据的结束时间"}` | 未列为必填 | 查询数据的结束时间 |
| `queryDataStartTime` | `{"type":"string","description":"查询数据的开始时间"}` | 未列为必填 | 查询数据的开始时间 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `reportId` | `{"type":"integer","format":"int64","description":"菜单ID"}` | 未列为必填 | 菜单ID |
| `screenId` | `{"type":"integer","format":"int64","description":"画布ID"}` | 未列为必填 | 画布ID |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `sysCode` | `{"type":"string","description":"系统代码"}` | 未列为必填 | 系统代码 |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "calculateErrorReason": {
      "type": "string",
      "description": "计算失败原因"
    },
    "calculateStatus": {
      "type": "integer",
      "format": "int32",
      "description": "计算状态(1正常 2异常 )"
    },
    "calculateType": {
      "type": "integer",
      "format": "int32",
      "description": "计算类型(1首页指标计算、2下钻计算 3明细计算)"
    },
    "caliberCode": {
      "type": "string",
      "description": "口径代码"
    },
    "chainConfirmContent": {
      "type": "string",
      "description": "链路确认内容详情json(固化数据)"
    },
    "chainConfirmStatus": {
      "type": "integer",
      "format": "int32",
      "description": "链路确认状态（1确认 0未确认）"
    },
    "chainConfirmUser": {
      "type": "string",
      "description": "链路确认人"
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
    "dfSyncStatus": {
      "type": "integer",
      "format": "int32",
      "description": "DF同步状态(0未同步 1已同步)"
    },
    "id": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "indicatorCaliberType": {
      "type": "integer",
      "format": "int32",
      "description": "口径类型(0原子、2复合)"
    },
    "indicatorId": {
      "type": "string",
      "description": "指标ID"
    },
    "indicatorValue": {
      "type": "string",
      "description": "指标值(只有首页的全院维度展示值)"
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
    "nextStepProcess": {
      "type": "string",
      "description": "下一步处理"
    },
    "problemDetail": {
      "type": "string",
      "description": "问题详情"
    },
    "problemSegment": {
      "type": "string",
      "description": "问题段(ads/dws/hdw/ods)"
    },
    "queryDataEndTime": {
      "type": "string",
      "description": "查询数据的结束时间"
    },
    "queryDataStartTime": {
      "type": "string",
      "description": "查询数据的开始时间"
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
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "链路确认表"
}
```
