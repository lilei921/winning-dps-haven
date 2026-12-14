# Schema 模型：W

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-27609161e608"></a>
## WinBaseError

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string","description":"领域服务封装的错误码"}` | 未列为必填 | 领域服务封装的错误码 |
| `detailMsg` | `{"type":"string","description":"堆信息"}` | 未列为必填 | 堆信息 |
| `fixMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ipAddress` | `{"type":"string","description":"报错服务所在的服务器IP"}` | 未列为必填 | 报错服务所在的服务器IP |
| `message` | `{"type":"string","description":"领域服务封装的错误信息"}` | 未列为必填 | 领域服务封装的错误信息 |
| `original` | `{"description":"原始调用库抛出的错误码","originalRef":"WinBaseError","$ref":"#/definitions/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-27609161e608) | 未列为必填 | 原始调用库抛出的错误码 |
| `port` | `{"type":"string","description":"报错服务所在的服务器端口"}` | 未列为必填 | 报错服务所在的服务器端口 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string",
      "description": "领域服务封装的错误码"
    },
    "detailMsg": {
      "type": "string",
      "description": "堆信息"
    },
    "fixMsg": {
      "type": "string"
    },
    "ipAddress": {
      "type": "string",
      "description": "报错服务所在的服务器IP"
    },
    "message": {
      "type": "string",
      "description": "领域服务封装的错误信息"
    },
    "original": {
      "description": "原始调用库抛出的错误码",
      "originalRef": "WinBaseError",
      "$ref": "#/definitions/WinBaseError"
    },
    "port": {
      "type": "string",
      "description": "报错服务所在的服务器端口"
    }
  },
  "title": "WinBaseError"
}
```

<a id="schema-21b6c51846fe"></a>
## WinBaseResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"object","description":"当调用成功时，返回的数据"}` | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinBaseError","$ref":"#/definitions/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-27609161e608) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "object",
      "description": "当调用成功时，返回的数据"
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinBaseError",
      "$ref": "#/definitions/WinBaseError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinBaseResponse"
}
```

<a id="schema-d4f8568d992c"></a>
## WinBaseResponseCustomer

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"originalRef":"WinBaseError","$ref":"#/definitions/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-27609161e608) | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "data": {
      "type": "object"
    },
    "errorDetail": {
      "originalRef": "WinBaseError",
      "$ref": "#/definitions/WinBaseError"
    },
    "hostip": {
      "type": "string"
    },
    "success": {
      "type": "boolean"
    },
    "traceid": {
      "type": "string"
    }
  },
  "title": "WinBaseResponseCustomer"
}
```

<a id="schema-724bc379a9bf"></a>
## WinMvcError

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string","description":"领域服务封装的错误码"}` | 未列为必填 | 领域服务封装的错误码 |
| `detailMsg` | `{"type":"string","description":"堆信息"}` | 未列为必填 | 堆信息 |
| `fixMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ipAddress` | `{"type":"string","description":"报错服务所在的服务器IP"}` | 未列为必填 | 报错服务所在的服务器IP |
| `message` | `{"type":"string","description":"领域服务封装的错误信息"}` | 未列为必填 | 领域服务封装的错误信息 |
| `original` | `{"description":"原始调用库抛出的错误码","originalRef":"WinBaseError","$ref":"#/definitions/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-27609161e608) | 未列为必填 | 原始调用库抛出的错误码 |
| `port` | `{"type":"string","description":"报错服务所在的服务器端口"}` | 未列为必填 | 报错服务所在的服务器端口 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string",
      "description": "领域服务封装的错误码"
    },
    "detailMsg": {
      "type": "string",
      "description": "堆信息"
    },
    "fixMsg": {
      "type": "string"
    },
    "ipAddress": {
      "type": "string",
      "description": "报错服务所在的服务器IP"
    },
    "message": {
      "type": "string",
      "description": "领域服务封装的错误信息"
    },
    "original": {
      "description": "原始调用库抛出的错误码",
      "originalRef": "WinBaseError",
      "$ref": "#/definitions/WinBaseError"
    },
    "port": {
      "type": "string",
      "description": "报错服务所在的服务器端口"
    }
  },
  "title": "WinMvcError"
}
```

<a id="schema-a5720a5fff15"></a>
## WinMvcResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"object","description":"当调用成功时，返回的数据"}` | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "object",
      "description": "当调用成功时，返回的数据"
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponse"
}
```

<a id="schema-e341e9ec42db"></a>
## WinMvcResponseCustomer

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"object","description":"当调用成功时，返回的数据"}` | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `responseTime` | `{"type":"integer","format":"int64","description":"响应时间"}` | 未列为必填 | 响应时间 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "object",
      "description": "当调用成功时，返回的数据"
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "responseTime": {
      "type": "integer",
      "format": "int64",
      "description": "响应时间"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponseCustomer"
}
```

<a id="schema-08743e0b1a56"></a>
## WinMvcResponse«DvScreenHistoryVo»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"description":"当调用成功时，返回的数据","originalRef":"DvScreenHistoryVo","$ref":"#/definitions/DvScreenHistoryVo"}`<br>模型：[DvScreenHistoryVo](../models/D.md#schema-575a14feefbc) | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "description": "当调用成功时，返回的数据",
      "originalRef": "DvScreenHistoryVo",
      "$ref": "#/definitions/DvScreenHistoryVo"
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponse«DvScreenHistoryVo»"
}
```

<a id="schema-0980ba134991"></a>
## WinMvcResponse«DvScreen»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"description":"当调用成功时，返回的数据","originalRef":"DvScreen","$ref":"#/definitions/DvScreen"}`<br>模型：[DvScreen](../models/D.md#schema-3e71316a14f6) | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "description": "当调用成功时，返回的数据",
      "originalRef": "DvScreen",
      "$ref": "#/definitions/DvScreen"
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponse«DvScreen»"
}
```

<a id="schema-15748351712d"></a>
## WinMvcResponse«List«AksoCheckInfo»»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"array","description":"当调用成功时，返回的数据","items":{"originalRef":"AksoCheckInfo","$ref":"#/definitions/AksoCheckInfo"}}`<br>模型：[AksoCheckInfo](../models/A.md#schema-40fa923d8c56) | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "array",
      "description": "当调用成功时，返回的数据",
      "items": {
        "originalRef": "AksoCheckInfo",
        "$ref": "#/definitions/AksoCheckInfo"
      }
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponse«List«AksoCheckInfo»»"
}
```

<a id="schema-3f7ccd5fd46a"></a>
## WinMvcResponse«List«DvScreenHistoryVo»»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"array","description":"当调用成功时，返回的数据","items":{"originalRef":"DvScreenHistoryVo","$ref":"#/definitions/DvScreenHistoryVo"}}`<br>模型：[DvScreenHistoryVo](../models/D.md#schema-575a14feefbc) | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "array",
      "description": "当调用成功时，返回的数据",
      "items": {
        "originalRef": "DvScreenHistoryVo",
        "$ref": "#/definitions/DvScreenHistoryVo"
      }
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponse«List«DvScreenHistoryVo»»"
}
```

<a id="schema-5c50717d5dd8"></a>
## WinMvcResponse«Map«string,string»»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"object","description":"当调用成功时，返回的数据","additionalProperties":{"type":"string"}}` | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinMvcError","$ref":"#/definitions/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-724bc379a9bf) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "object",
      "description": "当调用成功时，返回的数据",
      "additionalProperties": {
        "type": "string"
      }
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinMvcError",
      "$ref": "#/definitions/WinMvcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinMvcResponse«Map«string,string»»"
}
```

<a id="schema-e64b1e90cff2"></a>
## WinRpcError

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string","description":"领域服务封装的错误码"}` | 未列为必填 | 领域服务封装的错误码 |
| `detailMsg` | `{"type":"string","description":"堆信息"}` | 未列为必填 | 堆信息 |
| `fixMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ipAddress` | `{"type":"string","description":"报错服务所在的服务器IP"}` | 未列为必填 | 报错服务所在的服务器IP |
| `message` | `{"type":"string","description":"领域服务封装的错误信息"}` | 未列为必填 | 领域服务封装的错误信息 |
| `original` | `{"description":"原始调用库抛出的错误码","originalRef":"WinBaseError","$ref":"#/definitions/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-27609161e608) | 未列为必填 | 原始调用库抛出的错误码 |
| `port` | `{"type":"string","description":"报错服务所在的服务器端口"}` | 未列为必填 | 报错服务所在的服务器端口 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string",
      "description": "领域服务封装的错误码"
    },
    "detailMsg": {
      "type": "string",
      "description": "堆信息"
    },
    "fixMsg": {
      "type": "string"
    },
    "ipAddress": {
      "type": "string",
      "description": "报错服务所在的服务器IP"
    },
    "message": {
      "type": "string",
      "description": "领域服务封装的错误信息"
    },
    "original": {
      "description": "原始调用库抛出的错误码",
      "originalRef": "WinBaseError",
      "$ref": "#/definitions/WinBaseError"
    },
    "port": {
      "type": "string",
      "description": "报错服务所在的服务器端口"
    }
  },
  "title": "WinRpcError"
}
```

<a id="schema-f6bdc51bbe9d"></a>
## WinRpcResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"object","description":"当调用成功时，返回的数据"}` | 未列为必填 | 当调用成功时，返回的数据 |
| `errorDetail` | `{"description":"当调用失败时，返回的报错信息","originalRef":"WinRpcError","$ref":"#/definitions/WinRpcError"}`<br>模型：[WinRpcError](../models/W.md#schema-e64b1e90cff2) | 未列为必填 | 当调用失败时，返回的报错信息 |
| `hostip` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `hostport` | `{"type":"string","description":"响应IP地址"}` | 未列为必填 | 响应IP地址 |
| `success` | `{"type":"boolean","description":"调用是否成功"}` | 未列为必填 | 调用是否成功 |
| `traceid` | `{"type":"string","description":"消息跟踪ID"}` | 未列为必填 | 消息跟踪ID |
| `warnCode` | `{"type":"string","description":"警告代码"}` | 未列为必填 | 警告代码 |
| `warnMsg` | `{"type":"string","description":"警告消息"}` | 未列为必填 | 警告消息 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appid": {
      "type": "string",
      "description": "微服务的APPID"
    },
    "blockInWarn": {
      "type": "boolean",
      "description": "把警告当错误向外抛"
    },
    "count": {
      "type": "integer",
      "format": "int64",
      "description": "返回符合条件的总数"
    },
    "data": {
      "type": "object",
      "description": "当调用成功时，返回的数据"
    },
    "errorDetail": {
      "description": "当调用失败时，返回的报错信息",
      "originalRef": "WinRpcError",
      "$ref": "#/definitions/WinRpcError"
    },
    "hostip": {
      "type": "string",
      "description": "响应IP地址"
    },
    "hostport": {
      "type": "string",
      "description": "响应IP地址"
    },
    "success": {
      "type": "boolean",
      "description": "调用是否成功"
    },
    "traceid": {
      "type": "string",
      "description": "消息跟踪ID"
    },
    "warnCode": {
      "type": "string",
      "description": "警告代码"
    },
    "warnMsg": {
      "type": "string",
      "description": "警告消息"
    }
  },
  "title": "WinRpcResponse"
}
```

<a id="schema-5a1e165ee3c3"></a>
## WinexCopilotChartDataVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `charts_data` | `{"type":"object","additionalProperties":{"type":"object"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "charts_data": {
      "type": "object",
      "additionalProperties": {
        "type": "object"
      }
    }
  },
  "title": "WinexCopilotChartDataVo"
}
```

<a id="schema-30578f47a272"></a>
## WinexCopilotVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `question` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "question": {
      "type": "string"
    }
  },
  "title": "WinexCopilotVo"
}
```
