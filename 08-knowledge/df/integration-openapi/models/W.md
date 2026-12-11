# Schema 模型：W

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-WinBaseError"></a>
## WinBaseError

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ipAddress` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `original` | `{"$ref":"#/components/schemas/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-WinBaseError) | 未列为必填 | 未声明 |
| `fixMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "message": {
      "type": "string"
    },
    "detailMsg": {
      "type": "string"
    },
    "ipAddress": {
      "type": "string"
    },
    "port": {
      "type": "string"
    },
    "original": {
      "$ref": "#/components/schemas/WinBaseError"
    },
    "fixMsg": {
      "type": "string"
    }
  }
}
```


<a id="schema-WinMvcError"></a>
## WinMvcError

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ipAddress` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `original` | `{"$ref":"#/components/schemas/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-WinBaseError) | 未列为必填 | 未声明 |
| `fixMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "message": {
      "type": "string"
    },
    "detailMsg": {
      "type": "string"
    },
    "ipAddress": {
      "type": "string"
    },
    "port": {
      "type": "string"
    },
    "original": {
      "$ref": "#/components/schemas/WinBaseError"
    },
    "fixMsg": {
      "type": "string"
    }
  }
}
```


<a id="schema-WinMvcResponse"></a>
## WinMvcResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "object"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseArrayListHashMapObjectObject"></a>
## WinMvcResponseArrayListHashMapObjectObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"type":"object","additionalProperties":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "type": "object",
        "additionalProperties": {
          "type": "object"
        }
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseBoolean"></a>
## WinMvcResponseBoolean

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "boolean"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseCaliberDetail"></a>
## WinMvcResponseCaliberDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/CaliberDetail"}`<br>模型：[CaliberDetail](../models/C.md#schema-CaliberDetail) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/CaliberDetail"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseDagDataDto"></a>
## WinMvcResponseDagDataDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DagDataDto"}`<br>模型：[DagDataDto](../models/D.md#schema-DagDataDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/DagDataDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseDatatransferClusterManager"></a>
## WinMvcResponseDatatransferClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/DatatransferClusterManager"}`<br>模型：[DatatransferClusterManager](../models/D.md#schema-DatatransferClusterManager) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/DatatransferClusterManager"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseEtlInspectionDto"></a>
## WinMvcResponseEtlInspectionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/EtlInspectionDto"}`<br>模型：[EtlInspectionDto](../models/E.md#schema-EtlInspectionDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/EtlInspectionDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseEtlMsgSource"></a>
## WinMvcResponseEtlMsgSource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/EtlMsgSource"}`<br>模型：[EtlMsgSource](../models/E.md#schema-EtlMsgSource) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/EtlMsgSource"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseEtlParameter"></a>
## WinMvcResponseEtlParameter

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/EtlParameter"}`<br>模型：[EtlParameter](../models/E.md#schema-EtlParameter) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/EtlParameter"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseEtlProduct"></a>
## WinMvcResponseEtlProduct

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/EtlProduct"}`<br>模型：[EtlProduct](../models/E.md#schema-EtlProduct) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/EtlProduct"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseEtlTopic"></a>
## WinMvcResponseEtlTopic

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/EtlTopic"}`<br>模型：[EtlTopic](../models/E.md#schema-EtlTopic) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/EtlTopic"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseInteger"></a>
## WinMvcResponseInteger

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "integer",
      "format": "int32"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseJobDetail"></a>
## WinMvcResponseJobDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/JobDetail"}`<br>模型：[JobDetail](../models/J.md#schema-JobDetail) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/JobDetail"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseLakeMetadataPageDto"></a>
## WinMvcResponseLakeMetadataPageDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/LakeMetadataPageDto"}`<br>模型：[LakeMetadataPageDto](../models/L.md#schema-LakeMetadataPageDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/LakeMetadataPageDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseLakeMetadataRefreshResultDto"></a>
## WinMvcResponseLakeMetadataRefreshResultDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/LakeMetadataRefreshResultDto"}`<br>模型：[LakeMetadataRefreshResultDto](../models/L.md#schema-LakeMetadataRefreshResultDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/LakeMetadataRefreshResultDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseLakeMetadataSummaryDto"></a>
## WinMvcResponseLakeMetadataSummaryDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/LakeMetadataSummaryDto"}`<br>模型：[LakeMetadataSummaryDto](../models/L.md#schema-LakeMetadataSummaryDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/LakeMetadataSummaryDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListAksoCheckInfo"></a>
## WinMvcResponseListAksoCheckInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/AksoCheckInfo"}}`<br>模型：[AksoCheckInfo](../models/A.md#schema-AksoCheckInfo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/AksoCheckInfo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListAlertGroup"></a>
## WinMvcResponseListAlertGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/AlertGroup"}}`<br>模型：[AlertGroup](../models/A.md#schema-AlertGroup) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/AlertGroup"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListDatabaseMetrics"></a>
## WinMvcResponseListDatabaseMetrics

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DatabaseMetrics"}}`<br>模型：[DatabaseMetrics](../models/D.md#schema-DatabaseMetrics) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatabaseMetrics"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListDatatransferClusterManager"></a>
## WinMvcResponseListDatatransferClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DatatransferClusterManager"}}`<br>模型：[DatatransferClusterManager](../models/D.md#schema-DatatransferClusterManager) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DatatransferClusterManager"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListDomainResultVo"></a>
## WinMvcResponseListDomainResultVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DomainResultVo"}}`<br>模型：[DomainResultVo](../models/D.md#schema-DomainResultVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DomainResultVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListDomainVo"></a>
## WinMvcResponseListDomainVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/DomainVo"}}`<br>模型：[DomainVo](../models/D.md#schema-DomainVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DomainVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListEtlJobShare"></a>
## WinMvcResponseListEtlJobShare

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlJobShare"}}`<br>模型：[EtlJobShare](../models/E.md#schema-EtlJobShare) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlJobShare"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListEtlParameter"></a>
## WinMvcResponseListEtlParameter

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlParameter"}}`<br>模型：[EtlParameter](../models/E.md#schema-EtlParameter) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlParameter"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListEtlProduct"></a>
## WinMvcResponseListEtlProduct

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlProduct"}}`<br>模型：[EtlProduct](../models/E.md#schema-EtlProduct) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlProduct"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListEtlTaskColumn"></a>
## WinMvcResponseListEtlTaskColumn

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskColumn"}}`<br>模型：[EtlTaskColumn](../models/E.md#schema-EtlTaskColumn) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskColumn"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListEtlTaskTable"></a>
## WinMvcResponseListEtlTaskTable

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTaskTable"}}`<br>模型：[EtlTaskTable](../models/E.md#schema-EtlTaskTable) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTaskTable"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListEtlTopicTreeVo"></a>
## WinMvcResponseListEtlTopicTreeVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/EtlTopicTreeVo"}}`<br>模型：[EtlTopicTreeVo](../models/E.md#schema-EtlTopicTreeVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/EtlTopicTreeVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListHashMapStringString"></a>
## WinMvcResponseListHashMapStringString

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"type":"object","additionalProperties":{"type":"string"}}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "type": "object",
        "additionalProperties": {
          "type": "string"
        }
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListJSONObject"></a>
## WinMvcResponseListJSONObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/JSONObject"}}`<br>模型：[JSONObject](../models/J.md#schema-JSONObject) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/JSONObject"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListJobDetail"></a>
## WinMvcResponseListJobDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/JobDetail"}}`<br>模型：[JobDetail](../models/J.md#schema-JobDetail) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/JobDetail"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListMap"></a>
## WinMvcResponseListMap

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"type":"object","additionalProperties":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "type": "object",
        "additionalProperties": {
          "type": "object"
        }
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListMapStringObject"></a>
## WinMvcResponseListMapStringObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"type":"object","additionalProperties":{"type":"object"}}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "type": "object",
        "additionalProperties": {
          "type": "object"
        }
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListOrganizationVo"></a>
## WinMvcResponseListOrganizationVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/OrganizationVo"}}`<br>模型：[OrganizationVo](../models/O.md#schema-OrganizationVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/OrganizationVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListPlatformVo"></a>
## WinMvcResponseListPlatformVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/PlatformVo"}}`<br>模型：[PlatformVo](../models/P.md#schema-PlatformVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/PlatformVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListProcessInstance"></a>
## WinMvcResponseListProcessInstance

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/ProcessInstance"}}`<br>模型：[ProcessInstance](../models/P.md#schema-ProcessInstance) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ProcessInstance"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListProcessInstanceVo"></a>
## WinMvcResponseListProcessInstanceVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/ProcessInstanceVo"}}`<br>模型：[ProcessInstanceVo](../models/P.md#schema-ProcessInstanceVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ProcessInstanceVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListScheduleJobDto"></a>
## WinMvcResponseListScheduleJobDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/ScheduleJobDto"}}`<br>模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ScheduleJobDto"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListServer"></a>
## WinMvcResponseListServer

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/Server"}}`<br>模型：[Server](../models/S.md#schema-Server) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Server"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListString"></a>
## WinMvcResponseListString

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListSysDictData"></a>
## WinMvcResponseListSysDictData

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/SysDictData"}}`<br>模型：[SysDictData](../models/S.md#schema-SysDictData) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/SysDictData"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListSysOrg"></a>
## WinMvcResponseListSysOrg

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/SysOrg"}}`<br>模型：[SysOrg](../models/S.md#schema-SysOrg) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/SysOrg"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTagSqlVersionSummary"></a>
## WinMvcResponseListTagSqlVersionSummary

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/TagSqlVersionSummary"}}`<br>模型：[TagSqlVersionSummary](../models/T.md#schema-TagSqlVersionSummary) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TagSqlVersionSummary"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTaskDetail"></a>
## WinMvcResponseListTaskDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"oneOf":[{"$ref":"#/components/schemas/TaskDetail"},{"$ref":"#/components/schemas/TaskDataxDto"},{"$ref":"#/components/schemas/TaskDfDto"},{"$ref":"#/components/schemas/TaskProcedureDto"},{"$ref":"#/components/schemas/TaskShellDto"},{"$ref":"#/components/schemas/TaskSqlDto"}]}}`<br>模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "oneOf": [
          {
            "$ref": "#/components/schemas/TaskDetail"
          },
          {
            "$ref": "#/components/schemas/TaskDataxDto"
          },
          {
            "$ref": "#/components/schemas/TaskDfDto"
          },
          {
            "$ref": "#/components/schemas/TaskProcedureDto"
          },
          {
            "$ref": "#/components/schemas/TaskShellDto"
          },
          {
            "$ref": "#/components/schemas/TaskSqlDto"
          }
        ]
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTaskGroup"></a>
## WinMvcResponseListTaskGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskGroup"}}`<br>模型：[TaskGroup](../models/T.md#schema-TaskGroup) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskGroup"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTaskInstance"></a>
## WinMvcResponseListTaskInstance

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskInstance"}}`<br>模型：[TaskInstance](../models/T.md#schema-TaskInstance) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskInstance"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTaskInstanceVo"></a>
## WinMvcResponseListTaskInstanceVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskInstanceVo"}}`<br>模型：[TaskInstanceVo](../models/T.md#schema-TaskInstanceVo) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskInstanceVo"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTaskStepDto"></a>
## WinMvcResponseListTaskStepDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskStepDto"}}`<br>模型：[TaskStepDto](../models/T.md#schema-TaskStepDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskStepDto"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListTenant"></a>
## WinMvcResponseListTenant

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/Tenant"}}`<br>模型：[Tenant](../models/T.md#schema-Tenant) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Tenant"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseListWorkerGroup"></a>
## WinMvcResponseListWorkerGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"array","items":{"$ref":"#/components/schemas/WorkerGroup"}}`<br>模型：[WorkerGroup](../models/W.md#schema-WorkerGroup) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/WorkerGroup"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseLong"></a>
## WinMvcResponseLong

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "integer",
      "format": "int64"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseMapStringLong"></a>
## WinMvcResponseMapStringLong

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"object","additionalProperties":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "object",
      "additionalProperties": {
        "type": "integer",
        "format": "int64"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseMetadataCaseAdaptResult"></a>
## WinMvcResponseMetadataCaseAdaptResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/MetadataCaseAdaptResult"}`<br>模型：[MetadataCaseAdaptResult](../models/M.md#schema-MetadataCaseAdaptResult) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/MetadataCaseAdaptResult"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseMsgTemplate"></a>
## WinMvcResponseMsgTemplate

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/MsgTemplate"}`<br>模型：[MsgTemplate](../models/M.md#schema-MsgTemplate) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/MsgTemplate"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseNlpSource"></a>
## WinMvcResponseNlpSource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/NlpSource"}`<br>模型：[NlpSource](../models/N.md#schema-NlpSource) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/NlpSource"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseObject"></a>
## WinMvcResponseObject

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "object"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponsePageResult"></a>
## WinMvcResponsePageResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/PageResult"}`<br>模型：[PageResult](../models/P.md#schema-PageResult) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/PageResult"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseResponseTaskLog"></a>
## WinMvcResponseResponseTaskLog

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/ResponseTaskLog"}`<br>模型：[ResponseTaskLog](../models/R.md#schema-ResponseTaskLog) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/ResponseTaskLog"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseScheduleJobDto"></a>
## WinMvcResponseScheduleJobDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/ScheduleJobDto"}`<br>模型：[ScheduleJobDto](../models/S.md#schema-ScheduleJobDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/ScheduleJobDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseSetString"></a>
## WinMvcResponseSetString

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"uniqueItems":true,"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "uniqueItems": true,
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseSliceExecutionCreateResponse"></a>
## WinMvcResponseSliceExecutionCreateResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SliceExecutionCreateResponse"}`<br>模型：[SliceExecutionCreateResponse](../models/S.md#schema-SliceExecutionCreateResponse) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/SliceExecutionCreateResponse"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseSlicePlanResponse"></a>
## WinMvcResponseSlicePlanResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SlicePlanResponse"}`<br>模型：[SlicePlanResponse](../models/S.md#schema-SlicePlanResponse) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/SlicePlanResponse"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseString"></a>
## WinMvcResponseString

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "type": "string"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseSwaggerActivateOutputDTO"></a>
## WinMvcResponseSwaggerActivateOutputDTO

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SwaggerActivateOutputDTO"}`<br>模型：[SwaggerActivateOutputDTO](../models/S.md#schema-SwaggerActivateOutputDTO) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/SwaggerActivateOutputDTO"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseSwaggerStatusOutputDTO"></a>
## WinMvcResponseSwaggerStatusOutputDTO

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/SwaggerStatusOutputDTO"}`<br>模型：[SwaggerStatusOutputDTO](../models/S.md#schema-SwaggerStatusOutputDTO) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/SwaggerStatusOutputDTO"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseTagSqlDetail"></a>
## WinMvcResponseTagSqlDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/TagSqlDetail"}`<br>模型：[TagSqlDetail](../models/T.md#schema-TagSqlDetail) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/TagSqlDetail"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseTagSqlVersionDetail"></a>
## WinMvcResponseTagSqlVersionDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/TagSqlVersionDetail"}`<br>模型：[TagSqlVersionDetail](../models/T.md#schema-TagSqlVersionDetail) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/TagSqlVersionDetail"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseTaskDetail"></a>
## WinMvcResponseTaskDetail

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"oneOf":[{"$ref":"#/components/schemas/TaskDetail"},{"$ref":"#/components/schemas/TaskDataxDto"},{"$ref":"#/components/schemas/TaskDfDto"},{"$ref":"#/components/schemas/TaskProcedureDto"},{"$ref":"#/components/schemas/TaskShellDto"},{"$ref":"#/components/schemas/TaskSqlDto"}]}`<br>模型：[TaskDataxDto](../models/T.md#schema-TaskDataxDto)、[TaskDetail](../models/T.md#schema-TaskDetail)、[TaskDfDto](../models/T.md#schema-TaskDfDto)、[TaskProcedureDto](../models/T.md#schema-TaskProcedureDto)、[TaskShellDto](../models/T.md#schema-TaskShellDto)、[TaskSqlDto](../models/T.md#schema-TaskSqlDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "oneOf": [
        {
          "$ref": "#/components/schemas/TaskDetail"
        },
        {
          "$ref": "#/components/schemas/TaskDataxDto"
        },
        {
          "$ref": "#/components/schemas/TaskDfDto"
        },
        {
          "$ref": "#/components/schemas/TaskProcedureDto"
        },
        {
          "$ref": "#/components/schemas/TaskShellDto"
        },
        {
          "$ref": "#/components/schemas/TaskSqlDto"
        }
      ]
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseTaskDfDto"></a>
## WinMvcResponseTaskDfDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/TaskDfDto"}`<br>模型：[TaskDfDto](../models/T.md#schema-TaskDfDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/TaskDfDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseTaskStepDto"></a>
## WinMvcResponseTaskStepDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/TaskStepDto"}`<br>模型：[TaskStepDto](../models/T.md#schema-TaskStepDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/TaskStepDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseTaskTableDto"></a>
## WinMvcResponseTaskTableDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/TaskTableDto"}`<br>模型：[TaskTableDto](../models/T.md#schema-TaskTableDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/TaskTableDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinMvcResponseUpgradeJobDto"></a>
## WinMvcResponseUpgradeJobDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinMvcError"}`<br>模型：[WinMvcError](../models/W.md#schema-WinMvcError) | 未列为必填 | 未声明 |
| `data` | `{"$ref":"#/components/schemas/UpgradeJobDto"}`<br>模型：[UpgradeJobDto](../models/U.md#schema-UpgradeJobDto) | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinMvcError"
    },
    "data": {
      "$ref": "#/components/schemas/UpgradeJobDto"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WinRpcError"></a>
## WinRpcError

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `detailMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ipAddress` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `original` | `{"$ref":"#/components/schemas/WinBaseError"}`<br>模型：[WinBaseError](../models/W.md#schema-WinBaseError) | 未列为必填 | 未声明 |
| `fixMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "message": {
      "type": "string"
    },
    "detailMsg": {
      "type": "string"
    },
    "ipAddress": {
      "type": "string"
    },
    "port": {
      "type": "string"
    },
    "original": {
      "$ref": "#/components/schemas/WinBaseError"
    },
    "fixMsg": {
      "type": "string"
    }
  }
}
```


<a id="schema-WinRpcResponse"></a>
## WinRpcResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `success` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `errorDetail` | `{"$ref":"#/components/schemas/WinRpcError"}`<br>模型：[WinRpcError](../models/W.md#schema-WinRpcError) | 未列为必填 | 未声明 |
| `data` | `{"type":"object"}` | 未列为必填 | 未声明 |
| `count` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `appid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `traceid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostport` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `warnMsg` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `blockInWarn` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "success": {
      "type": "boolean"
    },
    "errorDetail": {
      "$ref": "#/components/schemas/WinRpcError"
    },
    "data": {
      "type": "object"
    },
    "count": {
      "type": "integer",
      "format": "int64"
    },
    "appid": {
      "type": "string"
    },
    "traceid": {
      "type": "string"
    },
    "hostip": {
      "type": "string"
    },
    "hostport": {
      "type": "string"
    },
    "warnCode": {
      "type": "string"
    },
    "warnMsg": {
      "type": "string"
    },
    "blockInWarn": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-WorkerGroup"></a>
## WorkerGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `addrList` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemDefault` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `otherParamsJson` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "addrList": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "description": {
      "type": "string"
    },
    "systemDefault": {
      "type": "boolean"
    },
    "otherParamsJson": {
      "type": "string"
    }
  }
}
```


<a id="schema-WorkerGroupDto"></a>
## WorkerGroupDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `addrList` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemDefault` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `otherParamsJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "addrList": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "description": {
      "type": "string"
    },
    "systemDefault": {
      "type": "boolean"
    },
    "otherParamsJson": {
      "type": "string"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```


<a id="schema-WorkflowExecuteDto"></a>
## WorkflowExecuteDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["WorkflowExecutionStatus{code=0, desc='submit success'}","WorkflowExecutionStatus{code=1, desc='running'}","WorkflowExecutionStatus{code=2, desc='ready pause'}","WorkflowExecutionStatus{code=3, desc='pause'}","WorkflowExecutionStatus{code=4, desc='ready stop'}","WorkflowExecutionStatus{code=5, desc='stop'}","WorkflowExecutionStatus{code=6, desc='failure'}","WorkflowExecutionStatus{code=7, desc='success'}","WorkflowExecutionStatus{code=12, desc='delay execution'}","WorkflowExecutionStatus{code=14, desc='serial wait'}","WorkflowExecutionStatus{code=15, desc='ready block'}","WorkflowExecutionStatus{code=16, desc='block'}","WorkflowExecutionStatus{code=17, desc='wait to run'}"]}` | 未列为必填 | 未声明 |
| `recovery` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `runTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `commandType` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |
| `commandParam` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDependType` | `{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}` | 未列为必填 | 未声明 |
| `maxTryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `commandStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `globalParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isSubProcess` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `historyCmd` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependenceScheduleTimes` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `tenantId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextProcessInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `restartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `taskInstances` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskInstanceExecuteDto"}}`<br>模型：[TaskInstanceExecuteDto](../models/T.md#schema-TaskInstanceExecuteDto) | 未列为必填 | 未声明 |
| `blocked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "processDefinitionCode": {
      "type": "string"
    },
    "processDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "state": {
      "type": "string",
      "enum": [
        "WorkflowExecutionStatus{code=0, desc='submit success'}",
        "WorkflowExecutionStatus{code=1, desc='running'}",
        "WorkflowExecutionStatus{code=2, desc='ready pause'}",
        "WorkflowExecutionStatus{code=3, desc='pause'}",
        "WorkflowExecutionStatus{code=4, desc='ready stop'}",
        "WorkflowExecutionStatus{code=5, desc='stop'}",
        "WorkflowExecutionStatus{code=6, desc='failure'}",
        "WorkflowExecutionStatus{code=7, desc='success'}",
        "WorkflowExecutionStatus{code=12, desc='delay execution'}",
        "WorkflowExecutionStatus{code=14, desc='serial wait'}",
        "WorkflowExecutionStatus{code=15, desc='ready block'}",
        "WorkflowExecutionStatus{code=16, desc='block'}",
        "WorkflowExecutionStatus{code=17, desc='wait to run'}"
      ]
    },
    "recovery": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "runTimes": {
      "type": "integer",
      "format": "int32"
    },
    "host": {
      "type": "string"
    },
    "commandType": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    },
    "commandParam": {
      "type": "string"
    },
    "taskDependType": {
      "type": "string",
      "enum": [
        "TASK_ONLY",
        "TASK_PRE",
        "TASK_POST"
      ]
    },
    "maxTryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "failureStrategy": {
      "type": "string",
      "enum": [
        "END",
        "CONTINUE"
      ]
    },
    "warningType": {
      "type": "string",
      "enum": [
        "NONE",
        "SUCCESS",
        "FAILURE",
        "ALL",
        "GLOBAL"
      ]
    },
    "warningGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "scheduleTime": {
      "type": "string",
      "format": "date-time"
    },
    "commandStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "globalParams": {
      "type": "string"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "executorName": {
      "type": "string"
    },
    "tenantCode": {
      "type": "string"
    },
    "queue": {
      "type": "string"
    },
    "isSubProcess": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "historyCmd": {
      "type": "string"
    },
    "dependenceScheduleTimes": {
      "type": "string"
    },
    "duration": {
      "type": "string"
    },
    "processInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "tenantId": {
      "type": "integer",
      "format": "int64"
    },
    "varPool": {
      "type": "string"
    },
    "nextProcessInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "restartTime": {
      "type": "string",
      "format": "date-time"
    },
    "taskInstances": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskInstanceExecuteDto"
      }
    },
    "blocked": {
      "type": "boolean"
    }
  }
}
```
