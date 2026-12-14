# Schema 模型：Q

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-83c5417e142e"></a>
## QuerySameTempTableReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `columnId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `tempTableName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "columnId": {
      "type": "integer",
      "format": "int64"
    },
    "tableId": {
      "type": "integer",
      "format": "int64"
    },
    "tempTableName": {
      "type": "string"
    }
  },
  "title": "QuerySameTempTableReq"
}
```
