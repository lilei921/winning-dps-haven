# Schema 模型：L

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-c351672f7407"></a>
## LoginBody

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `applicationType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isManagerOrgFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `keyId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `loginType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `mobileTerminalType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `password` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `terminalType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `userId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `username` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `uuid` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "applicationType": {
      "type": "integer",
      "format": "int32"
    },
    "code": {
      "type": "string"
    },
    "isManagerOrgFlag": {
      "type": "integer",
      "format": "int32"
    },
    "keyId": {
      "type": "string"
    },
    "loginType": {
      "type": "integer",
      "format": "int32"
    },
    "mobileTerminalType": {
      "type": "integer",
      "format": "int32"
    },
    "orgId": {
      "type": "string"
    },
    "password": {
      "type": "string"
    },
    "terminalType": {
      "type": "integer",
      "format": "int32"
    },
    "userId": {
      "type": "string"
    },
    "username": {
      "type": "string"
    },
    "uuid": {
      "type": "string"
    }
  },
  "title": "LoginBody"
}
```
