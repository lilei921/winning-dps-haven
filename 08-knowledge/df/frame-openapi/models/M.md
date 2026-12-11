# Schema 模型：M

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-ab478f3efc84"></a>
## Map

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "title": "Map",
  "additionalProperties": {
    "type": "object"
  }
}
```

<a id="schema-2e8e5032db1e"></a>
## Map«string,string»

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "title": "Map«string,string»",
  "additionalProperties": {
    "type": "string"
  }
}
```

<a id="schema-22447a54aa7f"></a>
## MdmBody

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `DataItem` | `{"type":"array","items":{"originalRef":"MdmOrg","$ref":"#/definitions/MdmOrg"}}`<br>模型：[MdmOrg](../models/M.md#schema-511515f8c1fe) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "DataItem": {
      "type": "array",
      "items": {
        "originalRef": "MdmOrg",
        "$ref": "#/definitions/MdmOrg"
      }
    }
  },
  "title": "MdmBody"
}
```

<a id="schema-511515f8c1fe"></a>
## MdmOrg

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `addrDetail` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `authorizationCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `bedsAmount` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `contactEmployeeOid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `contactNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extendedAttributes` | `{"type":"array","items":{"originalRef":"Map","$ref":"#/definitions/Map"}}`<br>模型：[Map](../models/M.md#schema-ab478f3efc84) | 未列为必填 | 未声明 |
| `generalHospitalFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospCommunityCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospLeaderHealthCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospLevelCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospSocInsurNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hospitalDistrictFlag` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `openingBank` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `openingBankAccount` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgAddressList` | `{"type":"array","items":{"originalRef":"Map","$ref":"#/definitions/Map"}}`<br>模型：[Map](../models/M.md#schema-ab478f3efc84) | 未列为必填 | 未声明 |
| `orgAliasList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `orgCertList` | `{"type":"array","items":{"originalRef":"Map","$ref":"#/definitions/Map"}}`<br>模型：[Map](../models/M.md#schema-ab478f3efc84) | 未列为必填 | 未声明 |
| `orgDesc` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgExtRefId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgOid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgPic` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgPicUrl` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgTelecomList` | `{"type":"array","items":{"originalRef":"Map","$ref":"#/definitions/Map"}}`<br>模型：[Map](../models/M.md#schema-ab478f3efc84) | 未列为必填 | 未声明 |
| `orgTypeCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `organizationXEmployeeList` | `{"type":"array","items":{"originalRef":"Map","$ref":"#/definitions/Map"}}`<br>模型：[Map](../models/M.md#schema-ab478f3efc84) | 未列为必填 | 未声明 |
| `parentOrgNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `parentOrgOid` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pinyin` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shortcut` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `socialCreditNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `wubi` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "addrDetail": {
      "type": "string"
    },
    "authorizationCode": {
      "type": "string"
    },
    "bedsAmount": {
      "type": "string"
    },
    "contactEmployeeOid": {
      "type": "string"
    },
    "contactNo": {
      "type": "string"
    },
    "extendedAttributes": {
      "type": "array",
      "items": {
        "originalRef": "Map",
        "$ref": "#/definitions/Map"
      }
    },
    "generalHospitalFlag": {
      "type": "string"
    },
    "hospCommunityCode": {
      "type": "string"
    },
    "hospLeaderHealthCode": {
      "type": "string"
    },
    "hospLevelCode": {
      "type": "string"
    },
    "hospSocInsurNo": {
      "type": "string"
    },
    "hospitalDistrictFlag": {
      "type": "string"
    },
    "openingBank": {
      "type": "string"
    },
    "openingBankAccount": {
      "type": "string"
    },
    "orgAddressList": {
      "type": "array",
      "items": {
        "originalRef": "Map",
        "$ref": "#/definitions/Map"
      }
    },
    "orgAliasList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "orgCertList": {
      "type": "array",
      "items": {
        "originalRef": "Map",
        "$ref": "#/definitions/Map"
      }
    },
    "orgDesc": {
      "type": "string"
    },
    "orgExtRefId": {
      "type": "string"
    },
    "orgId": {
      "type": "string"
    },
    "orgName": {
      "type": "string"
    },
    "orgNo": {
      "type": "string"
    },
    "orgOid": {
      "type": "string"
    },
    "orgPic": {
      "type": "string"
    },
    "orgPicUrl": {
      "type": "string"
    },
    "orgStatus": {
      "type": "string"
    },
    "orgTelecomList": {
      "type": "array",
      "items": {
        "originalRef": "Map",
        "$ref": "#/definitions/Map"
      }
    },
    "orgTypeCode": {
      "type": "string"
    },
    "organizationXEmployeeList": {
      "type": "array",
      "items": {
        "originalRef": "Map",
        "$ref": "#/definitions/Map"
      }
    },
    "parentOrgNo": {
      "type": "string"
    },
    "parentOrgOid": {
      "type": "string"
    },
    "pinyin": {
      "type": "string"
    },
    "shortcut": {
      "type": "string"
    },
    "socialCreditNo": {
      "type": "string"
    },
    "wubi": {
      "type": "string"
    }
  },
  "title": "MdmOrg"
}
```

<a id="schema-b04af41c8c2f"></a>
## MdmReqHead

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `AppId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ContentType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `LicId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `MessageId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `OrgIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `PublishTimeList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `RecAppId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `RecOrgIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `ServiceVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `Timestamp` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `TranCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `Version` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "AppId": {
      "type": "string"
    },
    "ContentType": {
      "type": "string"
    },
    "LicId": {
      "type": "string"
    },
    "MessageId": {
      "type": "string"
    },
    "OrgIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "PublishTimeList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "RecAppId": {
      "type": "string"
    },
    "RecOrgIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "ServiceVersion": {
      "type": "string"
    },
    "Timestamp": {
      "type": "string"
    },
    "TranCode": {
      "type": "string"
    },
    "Version": {
      "type": "string"
    }
  },
  "title": "MdmReqHead"
}
```

<a id="schema-81ebea18ad24"></a>
## MdmRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `Request` | `{"originalRef":"RequestDto","$ref":"#/definitions/RequestDto"}`<br>模型：[RequestDto](../models/R.md#schema-97bbf114cc50) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "Request": {
      "originalRef": "RequestDto",
      "$ref": "#/definitions/RequestDto"
    }
  },
  "title": "MdmRequest"
}
```

<a id="schema-b5ea4b17efb1"></a>
## MdmResHead

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `AckCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `AckMessage` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `AppId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ContentType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `MessageId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `OrgIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `PublishTimeList` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `RecAppId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `RecOrgIds` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `ServiceVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `Timestamp` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `TranCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `Version` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "AckCode": {
      "type": "string"
    },
    "AckMessage": {
      "type": "string"
    },
    "AppId": {
      "type": "string"
    },
    "ContentType": {
      "type": "string"
    },
    "MessageId": {
      "type": "string"
    },
    "OrgIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "PublishTimeList": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "RecAppId": {
      "type": "string"
    },
    "RecOrgIds": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "ServiceVersion": {
      "type": "string"
    },
    "Timestamp": {
      "type": "string"
    },
    "TranCode": {
      "type": "string"
    },
    "Version": {
      "type": "string"
    }
  },
  "title": "MdmResHead"
}
```

<a id="schema-1a4f85d7e230"></a>
## MdmResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `Response` | `{"originalRef":"ResponseDto","$ref":"#/definitions/ResponseDto"}`<br>模型：[ResponseDto](../models/R.md#schema-7533a339b1a6) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "Response": {
      "originalRef": "ResponseDto",
      "$ref": "#/definitions/ResponseDto"
    }
  },
  "title": "MdmResponse"
}
```

<a id="schema-57f5f5efbc59"></a>
## Menu

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `alwaysShow` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `children` | `{"type":"array","items":{"originalRef":"Menu","$ref":"#/definitions/Menu"}}`<br>模型：[Menu](../models/M.md#schema-57f5f5efbc59) | 未列为必填 | 未声明 |
| `component` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hidden` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isHome` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `menuType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `meta` | `{"originalRef":"Meta","$ref":"#/definitions/Meta"}`<br>模型：[Meta](../models/M.md#schema-8d546a6dea9f) | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `path` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `redirect` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "alwaysShow": {
      "type": "boolean"
    },
    "children": {
      "type": "array",
      "items": {
        "originalRef": "Menu",
        "$ref": "#/definitions/Menu"
      }
    },
    "component": {
      "type": "string"
    },
    "hidden": {
      "type": "boolean"
    },
    "icon": {
      "type": "string"
    },
    "id": {
      "type": "string"
    },
    "isHome": {
      "type": "boolean"
    },
    "menuType": {
      "type": "string"
    },
    "meta": {
      "originalRef": "Meta",
      "$ref": "#/definitions/Meta"
    },
    "name": {
      "type": "string"
    },
    "path": {
      "type": "string"
    },
    "redirect": {
      "type": "string"
    }
  },
  "title": "Menu"
}
```

<a id="schema-87bd6822ea78"></a>
## MenuCheckData

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `url` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `userName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "url": {
      "type": "string"
    },
    "userName": {
      "type": "string"
    }
  },
  "title": "MenuCheckData"
}
```

<a id="schema-8d546a6dea9f"></a>
## Meta

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `icon` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `noCache` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `tagShowTitle` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `title` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "icon": {
      "type": "string"
    },
    "noCache": {
      "type": "boolean"
    },
    "tagShowTitle": {
      "type": "string"
    },
    "title": {
      "type": "string"
    }
  },
  "title": "Meta"
}
```

<a id="schema-f359fd3759c8"></a>
## MetaDataReqExt

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `byFlink` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `collectType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dsId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `includeViews` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `places` | `{"type":"array","items":{"originalRef":"PlaceHolder","$ref":"#/definitions/PlaceHolder"}}`<br>模型：[PlaceHolder](../models/P.md#schema-55297d0ef719) | 未列为必填 | 未声明 |
| `schema` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tableName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `useCache` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `uuid` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `withSchema` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "byFlink": {
      "type": "boolean"
    },
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "collectType": {
      "type": "string"
    },
    "dsId": {
      "type": "string"
    },
    "includeViews": {
      "type": "boolean"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "places": {
      "type": "array",
      "items": {
        "originalRef": "PlaceHolder",
        "$ref": "#/definitions/PlaceHolder"
      }
    },
    "schema": {
      "type": "string"
    },
    "sql": {
      "type": "string"
    },
    "tableId": {
      "type": "string"
    },
    "tableName": {
      "type": "string"
    },
    "useCache": {
      "type": "boolean"
    },
    "uuid": {
      "type": "integer",
      "format": "int64"
    },
    "withSchema": {
      "type": "boolean"
    }
  },
  "title": "MetaDataReqExt"
}
```

<a id="schema-844c526a1bcc"></a>
## ModifyPass

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `newPassword` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `oldPassword` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "newPassword": {
      "type": "string"
    },
    "oldPassword": {
      "type": "string"
    }
  },
  "title": "ModifyPass"
}
```
