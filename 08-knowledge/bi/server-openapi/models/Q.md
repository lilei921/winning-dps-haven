# Schema 模型：Q

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-751c59120c86"></a>
## QueryMobileDetailDeptReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `hospitalKeys` | `{"type":"array","items":{"type":"integer","format":"int32"}}` | 未列为必填 | 未声明 |
| `selectDeptKeys` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `selectDeptLevl` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "hospitalKeys": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int32"
      }
    },
    "selectDeptKeys": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "selectDeptLevl": {
      "type": "integer",
      "format": "int32"
    }
  },
  "title": "QueryMobileDetailDeptReq"
}
```
