# Schema 模型：A

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-40fa923d8c56"></a>
## AksoCheckInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `checkName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `checkResult` | `{"type":"object"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "checkName": {
      "type": "string"
    },
    "checkResult": {
      "type": "object"
    }
  },
  "title": "AksoCheckInfo"
}
```

<a id="schema-440534833c42"></a>
## AppMenus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `appId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `menuMapIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "appId": {
      "type": "integer",
      "format": "int64"
    },
    "menuMapIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  },
  "title": "AppMenus"
}
```
