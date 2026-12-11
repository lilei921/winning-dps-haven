# Schema 模型：O

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-OrganizationVo"></a>
## OrganizationVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `codeSystemId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shortName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "string"
    },
    "codeSystemId": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "shortName": {
      "type": "string"
    }
  }
}
```
