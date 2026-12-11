# Schema 模型：R

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-97bbf114cc50"></a>
## RequestDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `Body` | `{"originalRef":"MdmBody","$ref":"#/definitions/MdmBody"}`<br>模型：[MdmBody](../models/M.md#schema-22447a54aa7f) | 未列为必填 | 未声明 |
| `Head` | `{"originalRef":"MdmReqHead","$ref":"#/definitions/MdmReqHead"}`<br>模型：[MdmReqHead](../models/M.md#schema-b04af41c8c2f) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "Body": {
      "originalRef": "MdmBody",
      "$ref": "#/definitions/MdmBody"
    },
    "Head": {
      "originalRef": "MdmReqHead",
      "$ref": "#/definitions/MdmReqHead"
    }
  },
  "title": "RequestDto"
}
```

<a id="schema-7533a339b1a6"></a>
## ResponseDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `Head` | `{"originalRef":"MdmResHead","$ref":"#/definitions/MdmResHead"}`<br>模型：[MdmResHead](../models/M.md#schema-b5ea4b17efb1) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "Head": {
      "originalRef": "MdmResHead",
      "$ref": "#/definitions/MdmResHead"
    }
  },
  "title": "ResponseDto"
}
```
