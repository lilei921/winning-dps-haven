# Schema 模型：L

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-7380ee9e4730"></a>
## LoginModel

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `innerOrgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jcptToken` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `password` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ticket` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `uuid` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "innerOrgId": {
      "type": "string"
    },
    "jcptToken": {
      "type": "string"
    },
    "orgId": {
      "type": "string"
    },
    "password": {
      "type": "string"
    },
    "ticket": {
      "type": "string"
    },
    "userId": {
      "type": "string"
    },
    "uuid": {
      "type": "string"
    }
  },
  "title": "LoginModel"
}
```
