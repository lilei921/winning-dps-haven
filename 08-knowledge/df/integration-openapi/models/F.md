# Schema 模型：F

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-FailedJob"></a>
## FailedJob

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "message": {
      "type": "string"
    }
  }
}
```
