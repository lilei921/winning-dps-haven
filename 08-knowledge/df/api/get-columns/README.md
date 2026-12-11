# 查询表字段：getColumns

## 接口与实测结果

- 用途：查询指定数据源、Schema 和表的字段元数据。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getColumns`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:24:06（UTC+8）。HTTP 200、`success=true`，`data` 返回 79 个字段。
- 本次沿用已有采集记录中的数据源 `331582246938951681`、Schema `WINDBA`、表 `INPATIENT_SETTLEMENT`；采集时也返回 79 个字段。
- [完整请求](request.json) | [完整响应](response.json)。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址和组织：

```powershell
# 查询请求文件中指定数据源、Schema 和表的字段。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/basic/getColumns' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

```json
{
  "datasourceId": "331582246938951681",
  "schemaName": "WINDBA",
  "tableName": "INPATIENT_SETTLEMENT"
}
```

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `datasourceId` | string | `331582246938951681`，数据源 ID |
| `schemaName` | string | `WINDBA`，表所在 Schema |
| `tableName` | string | `INPATIENT_SETTLEMENT`，待查询表名 |

字段是否必填、默认值、大小写规则及其他数据源类型未测试。

## 返回结果

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，查询接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | array | 字段元数据数组，本次 79 项 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`；具体含义未验证 |

本次字段类型分布为 `NUMERIC` 48 个、`VARCHAR` 27 个、`TIMESTAMP` 4 个；`position` 为 1～79。返回中 `SETTLEMENT_ID` 的 `isPrimarykey=1`、`notNull=1`。完整结果见 [response.json](response.json)。

首个字段摘录：

```json
{
  "tableName": "INPATIENT_SETTLEMENT",
  "columnName": "SETTLEMENT_ID",
  "columnAlias": "SETTLEMENT_ID",
  "columnType": "NUMERIC",
  "columnJdbcType": 2,
  "columnPrecision": 19,
  "columnScale": 0,
  "isPrimarykey": 1,
  "autoIncrement1": 0,
  "notNull": 1,
  "position": 1,
  "columnTypeFlink": "DECIMAL(19, 0)"
}
```

以上仅为摘录，完整字段见响应文件。

### 字段对象 `data[]`

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id` | string | 返回的字段对象 ID；是否持久、跨次查询是否稳定未验证 |
| `orgId`、`jobId`、`taskId`、`tableId` | null | 本次均为 `null` |
| `tableName`、`columnName`、`columnAlias` | string | 表名、列名和列别名 |
| `columnComment` | null | 本次均为 `null`，列备注 |
| `columnType`、`columnJdbcType`、`columnTypeFlink` | string、number、string | 源列类型、JDBC 类型码及 Flink 类型；首列分别为 `NUMERIC`、`2`、`DECIMAL(19, 0)` |
| `columnPrecision`、`columnScale` | number | 列精度和小数位；首列为 `19`、`0` |
| `isPrimarykey`、`autoIncrement1`、`notNull` | number | 主键、自增和非空相关标志；本次首列为 `1`、`0`、`1`，完整取值规则未测试 |
| `position` | number | 字段位置；本次为 1～79 |
| `columnMin`、`columnMax`、`formerName` | null | 本次均为 `null`，具体用途未验证 |
| `analysisNode`、`analysisNodeMap`、`sortNumber` | null | 本次均为 `null`，具体用途未验证 |
| `checked` | number | 本次均为 `1`，具体判断规则未验证 |
| `defaultValue` | null | 本次均为 `null`；不能据此推断其他表或数据源的默认值行为 |
| `createTime` | string | 本次返回的字段对象时间；其持久化语义未验证 |
| `remark`、`tableAlias`、`compareResult` | null | 本次均为 `null` |
| `compareDetails` | array | 本次均为空数组；内容结构未验证 |

## 样本边界

本次只查询一个数据源中的一张表，未测试不存在的表、空表结构、无权限、其他数据源、错误认证或缺失参数。字段类型及数量是本次样本，不代表完整接口契约。HTTP 200 仍需结合 `success` 和 `errorDetail` 判断。
