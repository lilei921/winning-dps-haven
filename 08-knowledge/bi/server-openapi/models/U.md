# Schema 模型：U

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-d8679b58be1e"></a>
## UpdateTemplateUserReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `templateId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `userIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "templateId": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "integer",
      "format": "int32"
    },
    "userIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    }
  },
  "title": "UpdateTemplateUserReq"
}
```

<a id="schema-60e780b12299"></a>
## UserFollowReq

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `caliberCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `caliberName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `config` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `followId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `indicatorId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `indicatorStandardName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuThemeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `menuThemeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `reportId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "caliberCode": {
      "type": "string"
    },
    "caliberName": {
      "type": "string"
    },
    "config": {
      "type": "string"
    },
    "domainId": {
      "type": "integer",
      "format": "int64"
    },
    "followId": {
      "type": "integer",
      "format": "int64"
    },
    "indicatorId": {
      "type": "string"
    },
    "indicatorName": {
      "type": "string"
    },
    "indicatorStandardName": {
      "type": "string"
    },
    "menuThemeCode": {
      "type": "string"
    },
    "menuThemeName": {
      "type": "string"
    },
    "reportId": {
      "type": "string"
    }
  },
  "title": "UserFollowReq"
}
```

<a id="schema-8b93b26361ff"></a>
## UserSwitchOrg

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `isManagerOrgFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "isManagerOrgFlag": {
      "type": "string"
    },
    "orgId": {
      "type": "string"
    }
  },
  "title": "UserSwitchOrg"
}
```
