# Schema 模型：P

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-c3ab14def814"></a>
## PageParams«DfDiDatasource»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"DfDiDatasource","$ref":"#/definitions/DfDiDatasource"}`<br>模型：[DfDiDatasource](../models/D.md#schema-a7166501e64c) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "DfDiDatasource",
      "$ref": "#/definitions/DfDiDatasource"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«DfDiDatasource»",
  "description": "分页参数"
}
```

<a id="schema-9dbd99497a5b"></a>
## PageParams«JobGroup»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"JobGroup","$ref":"#/definitions/JobGroup"}`<br>模型：[JobGroup](../models/J.md#schema-56696720e57c) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "JobGroup",
      "$ref": "#/definitions/JobGroup"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«JobGroup»",
  "description": "分页参数"
}
```

<a id="schema-c7980dfe12f5"></a>
## PageParams«SysOrg»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"SysOrg_1","$ref":"#/definitions/SysOrg_1"}`<br>模型：[SysOrg_1](../models/S.md#schema-b9ed007b3e05) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "SysOrg_1",
      "$ref": "#/definitions/SysOrg_1"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«SysOrg»",
  "description": "分页参数"
}
```

<a id="schema-4e2dce73fa3c"></a>
## PageParams«厂商配置信息表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"厂商配置信息表","$ref":"#/definitions/厂商配置信息表"}`<br>模型：[厂商配置信息表](../models/other.md#schema-5d81dff38200) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "厂商配置信息表",
      "$ref": "#/definitions/厂商配置信息表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«厂商配置信息表»",
  "description": "分页参数"
}
```

<a id="schema-fda1cbb04736"></a>
## PageParams«参数配置表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"参数配置表","$ref":"#/definitions/参数配置表"}`<br>模型：[参数配置表](../models/other.md#schema-95c0549c156c) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "参数配置表",
      "$ref": "#/definitions/参数配置表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«参数配置表»",
  "description": "分页参数"
}
```

<a id="schema-16953cb4b2c9"></a>
## PageParams«字典数据表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"字典数据表","$ref":"#/definitions/字典数据表"}`<br>模型：[字典数据表](../models/other.md#schema-aca612d06045) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "字典数据表",
      "$ref": "#/definitions/字典数据表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«字典数据表»",
  "description": "分页参数"
}
```

<a id="schema-bf83aa84aeec"></a>
## PageParams«字典类型表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"字典类型表","$ref":"#/definitions/字典类型表"}`<br>模型：[字典类型表](../models/other.md#schema-8314560fe7fd) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "字典类型表",
      "$ref": "#/definitions/字典类型表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«字典类型表»",
  "description": "分页参数"
}
```

<a id="schema-a17ea1138596"></a>
## PageParams«定时任务调度日志表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"定时任务调度日志表","$ref":"#/definitions/定时任务调度日志表"}`<br>模型：[定时任务调度日志表](../models/other.md#schema-f83d5c8659c5) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "定时任务调度日志表",
      "$ref": "#/definitions/定时任务调度日志表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«定时任务调度日志表»",
  "description": "分页参数"
}
```

<a id="schema-142998d48468"></a>
## PageParams«定时任务调度表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"定时任务调度表","$ref":"#/definitions/定时任务调度表"}`<br>模型：[定时任务调度表](../models/other.md#schema-ea1173ca8aca) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "定时任务调度表",
      "$ref": "#/definitions/定时任务调度表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«定时任务调度表»",
  "description": "分页参数"
}
```

<a id="schema-b1b7297d9cfe"></a>
## PageParams«帮助中心详情»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"帮助中心详情","$ref":"#/definitions/帮助中心详情"}`<br>模型：[帮助中心详情](../models/other.md#schema-022bb5db1c69) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "帮助中心详情",
      "$ref": "#/definitions/帮助中心详情"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«帮助中心详情»",
  "description": "分页参数"
}
```

<a id="schema-aa15789e2e55"></a>
## PageParams«应用表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"应用表","$ref":"#/definitions/应用表"}`<br>模型：[应用表](../models/other.md#schema-92cda203b00f) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "应用表",
      "$ref": "#/definitions/应用表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«应用表»",
  "description": "分页参数"
}
```

<a id="schema-e67500935213"></a>
## PageParams«异常处理方案»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"异常处理方案","$ref":"#/definitions/异常处理方案"}`<br>模型：[异常处理方案](../models/other.md#schema-cd2f1fd20895) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "异常处理方案",
      "$ref": "#/definitions/异常处理方案"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«异常处理方案»",
  "description": "分页参数"
}
```

<a id="schema-915cc8e83214"></a>
## PageParams«操作日志记录»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"操作日志记录","$ref":"#/definitions/操作日志记录"}`<br>模型：[操作日志记录](../models/other.md#schema-7a0387a795fc) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "操作日志记录",
      "$ref": "#/definitions/操作日志记录"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«操作日志记录»",
  "description": "分页参数"
}
```

<a id="schema-e5dcdf12bb81"></a>
## PageParams«用户信息表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"用户信息表","$ref":"#/definitions/用户信息表"}`<br>模型：[用户信息表](../models/other.md#schema-288dac2abed8) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "用户信息表",
      "$ref": "#/definitions/用户信息表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«用户信息表»",
  "description": "分页参数"
}
```

<a id="schema-35a6bd3bef09"></a>
## PageParams«用户和角色关联表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"用户和角色关联表","$ref":"#/definitions/用户和角色关联表"}`<br>模型：[用户和角色关联表](../models/other.md#schema-e3e9ca5579f6) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "用户和角色关联表",
      "$ref": "#/definitions/用户和角色关联表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«用户和角色关联表»",
  "description": "分页参数"
}
```

<a id="schema-29c883d57b17"></a>
## PageParams«系统访问记录»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"系统访问记录","$ref":"#/definitions/系统访问记录"}`<br>模型：[系统访问记录](../models/other.md#schema-2d17acc5ff11) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "系统访问记录",
      "$ref": "#/definitions/系统访问记录"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«系统访问记录»",
  "description": "分页参数"
}
```

<a id="schema-2cfffbdd0aff"></a>
## PageParams«菜单表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"菜单表","$ref":"#/definitions/菜单表"}`<br>模型：[菜单表](../models/other.md#schema-da93645fc59a) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "菜单表",
      "$ref": "#/definitions/菜单表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«菜单表»",
  "description": "分页参数"
}
```

<a id="schema-3d90c4f0df17"></a>
## PageParams«角色信息表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"角色信息表","$ref":"#/definitions/角色信息表"}`<br>模型：[角色信息表](../models/other.md#schema-bd7b043a48fb) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "角色信息表",
      "$ref": "#/definitions/角色信息表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«角色信息表»",
  "description": "分页参数"
}
```

<a id="schema-c86f37f31b56"></a>
## PageParams«角色和菜单关联表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"角色和菜单关联表","$ref":"#/definitions/角色和菜单关联表"}`<br>模型：[角色和菜单关联表](../models/other.md#schema-3e85e8f8ec5a) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "角色和菜单关联表",
      "$ref": "#/definitions/角色和菜单关联表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«角色和菜单关联表»",
  "description": "分页参数"
}
```

<a id="schema-414bdb3b12dd"></a>
## PageParams«角色和部门关联表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"角色和部门关联表","$ref":"#/definitions/角色和部门关联表"}`<br>模型：[角色和部门关联表](../models/other.md#schema-4460803b8146) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "角色和部门关联表",
      "$ref": "#/definitions/角色和部门关联表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«角色和部门关联表»",
  "description": "分页参数"
}
```

<a id="schema-9da6b2a694c0"></a>
## PageParams«通知公告表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"通知公告表","$ref":"#/definitions/通知公告表"}`<br>模型：[通知公告表](../models/other.md#schema-e9d62782b529) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "通知公告表",
      "$ref": "#/definitions/通知公告表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«通知公告表»",
  "description": "分页参数"
}
```

<a id="schema-79849d52e523"></a>
## PageParams«部门表»

说明：分页参数

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `model` | `{"description":"查询参数","originalRef":"部门表","$ref":"#/definitions/部门表"}`<br>模型：[部门表](../models/other.md#schema-95d2573e5701) | 未列为必填 | 查询参数 |
| `pageNum` | `{"type":"integer","format":"int32","example":1,"description":"当前页"}` | 未列为必填 | 当前页 |
| `pageSize` | `{"type":"integer","format":"int32","example":10,"description":"页面大小"}` | 未列为必填 | 页面大小 |
| `queryParams` | `{"type":"object","description":"扩展参数"}` | 未列为必填 | 扩展参数 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "model": {
      "description": "查询参数",
      "originalRef": "部门表",
      "$ref": "#/definitions/部门表"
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
    "queryParams": {
      "type": "object",
      "description": "扩展参数"
    }
  },
  "title": "PageParams«部门表»",
  "description": "分页参数"
}
```

<a id="schema-55297d0ef719"></a>
## PlaceHolder

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `key` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `value` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "key": {
      "type": "string"
    },
    "value": {
      "type": "string"
    }
  },
  "title": "PlaceHolder"
}
```
