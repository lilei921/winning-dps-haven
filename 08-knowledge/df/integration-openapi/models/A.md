# Schema 模型：A

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-AbstractResourceParameters"></a>
## AbstractResourceParameters

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `resourceType` | `{"type":"string"}` | 是 | 未声明 |

完整 Schema：

```json
{
  "required": [
    "resourceType"
  ],
  "type": "object",
  "properties": {
    "resourceType": {
      "type": "string"
    }
  },
  "discriminator": {
    "propertyName": "resourceType"
  }
}
```


<a id="schema-AksoCheckInfo"></a>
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
  }
}
```


<a id="schema-AlertGroup"></a>
## AlertGroup

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `alertInstanceIds` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `createUserId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "groupName": {
      "type": "string"
    },
    "alertInstanceIds": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "createUserId": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-AlertGroupDto"></a>
## AlertGroupDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `alertInstanceIds` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `createUserId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "groupName": {
      "type": "string"
    },
    "alertInstanceIds": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "createUserId": {
      "type": "integer",
      "format": "int64"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```
