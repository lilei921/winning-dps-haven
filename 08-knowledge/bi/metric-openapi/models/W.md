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

<a id="schema-d60ce581b142"></a>
## WinMvcResponse«List«审核详情列表响应»»

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appid` | `{"type":"string","description":"微服务的APPID"}` | 未列为必填 | 微服务的APPID |
| `blockInWarn` | `{"type":"boolean","description":"把警告当错误向外抛"}` | 未列为必填 | 把警告当错误向外抛 |
| `count` | `{"type":"integer","format":"int64","description":"返回符合条件的总数"}` | 未列为必填 | 返回符合条件的总数 |
| `data` | `{"type":"array","description":"当调用成功时，返回的数据","items":{"originalRef":"审核详情列表响应","$ref":"#/definitions/审核详情列表响应"}}`<br>模型：[审核详情列表响应](../models/other.md#schema-0c8acaed913e) | 未列为必填 | 当调用成功时，返回的数据 |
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
        "originalRef": "审核详情列表响应",
        "$ref": "#/definitions/审核详情列表响应"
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
  "title": "WinMvcResponse«List«审核详情列表响应»»"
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

<a id="schema-7e2926cd0318"></a>
## WordTableExportShenzhenDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createDate` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableA_body` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableA_head` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partA_body` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partA_firstHead` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partA_secondHead` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partB_body` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partB_firstHead` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partB_secondHead` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partC_body` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partC_firstHead` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableB_partC_secondHead` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableC_body` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `tableC_head` | `{"type":"array","items":{"type":"array","items":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `targetDate` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createDate": {
      "type": "string"
    },
    "tableA_body": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableA_head": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partA_body": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partA_firstHead": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partA_secondHead": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partB_body": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partB_firstHead": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partB_secondHead": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partC_body": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partC_firstHead": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableB_partC_secondHead": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableC_body": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "tableC_head": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "object"
        }
      }
    },
    "targetDate": {
      "type": "string"
    }
  },
  "title": "WordTableExportShenzhenDto"
}
```

<a id="schema-70ed9416421e"></a>
## where条件配置信息

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `condition` | `{"type":"string","description":"条件值（ (、)、and、or ）"}` | 未列为必填 | 条件值（ (、)、and、or ） |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `deletedTime` | `{"type":"string","format":"date-time","description":"删除时间"}` | 未列为必填 | 删除时间 |
| `expressionField` | `{"type":"string","description":"表达式字段"}` | 未列为必填 | 表达式字段 |
| `expressionFieldDesc` | `{"type":"string","description":"表达式字段描述"}` | 未列为必填 | 表达式字段描述 |
| `id` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除"}` | 未列为必填 | 是否删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用"}` | 未列为必填 | 是否启用 |
| `isPublicCaliber` | `{"type":"integer","format":"int32","description":"是否公用口径"}` | 未列为必填 | 是否公用口径 |
| `map` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `operator` | `{"type":"string","description":"运费符(大于、等于、小于等等)"}` | 未列为必填 | 运费符(大于、等于、小于等等) |
| `publicCaliberId` | `{"type":"integer","format":"int64","description":"公共口径ID"}` | 未列为必填 | 公共口径ID |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `selectPublicCaliberField` | `{"type":"string","description":"选择的公共口径字段"}` | 未列为必填 | 选择的公共口径字段 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序"}` | 未列为必填 | 排序 |
| `tableInfoId` | `{"type":"integer","format":"int64","description":"表主键"}` | 未列为必填 | 表主键 |
| `tableName` | `{"type":"string","description":"表名"}` | 未列为必填 | 表名 |
| `tableType` | `{"type":"string","description":"表类型(dws、ads)"}` | 未列为必填 | 表类型(dws、ads) |
| `targetValue` | `{"type":"string","description":"目标值"}` | 未列为必填 | 目标值 |
| `type` | `{"type":"string","description":"类型: 左括号leftBracket 、右括号rightBracket 、或or、且and、条件expression"}` | 未列为必填 | 类型: 左括号leftBracket 、右括号rightBracket 、或or、且and、条件expression |
| `updateTime` | `{"type":"string","format":"date-time","description":"修改时间"}` | 未列为必填 | 修改时间 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "condition": {
      "type": "string",
      "description": "条件值（ (、)、and、or ）"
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
    "isPublicCaliber": {
      "type": "integer",
      "format": "int32",
      "description": "是否公用口径"
    },
    "map": {
      "type": "object"
    },
    "operator": {
      "type": "string",
      "description": "运费符(大于、等于、小于等等)"
    },
    "publicCaliberId": {
      "type": "integer",
      "format": "int64",
      "description": "公共口径ID"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "selectPublicCaliberField": {
      "type": "string",
      "description": "选择的公共口径字段"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序"
    },
    "tableInfoId": {
      "type": "integer",
      "format": "int64",
      "description": "表主键"
    },
    "tableName": {
      "type": "string",
      "description": "表名"
    },
    "tableType": {
      "type": "string",
      "description": "表类型(dws、ads)"
    },
    "targetValue": {
      "type": "string",
      "description": "目标值"
    },
    "type": {
      "type": "string",
      "description": "类型: 左括号leftBracket 、右括号rightBracket 、或or、且and、条件expression"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "修改时间"
    }
  },
  "title": "where条件配置信息"
}
```
