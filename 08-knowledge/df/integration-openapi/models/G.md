# Schema 模型：G

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-GcInfo"></a>
## GcInfo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `collectionCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `collectionTime` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "name": {
      "type": "string"
    },
    "collectionCount": {
      "type": "integer",
      "format": "int64"
    },
    "collectionTime": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```
