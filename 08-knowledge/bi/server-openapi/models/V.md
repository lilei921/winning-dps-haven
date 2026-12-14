# Schema 模型：V

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-62fa08d32964"></a>
## VerifyCalDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `createAt` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "createAt": {
      "type": "string",
      "format": "date-time"
    },
    "userName": {
      "type": "string"
    }
  },
  "title": "VerifyCalDto"
}
```
