# 查询数据表：getTables

## 接口与实测结果

- 用途：查询指定数据源及 Schema 下的数据表和视图元数据。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getTables`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:32～14:33（UTC+8）。两次调用均 HTTP 200、`success=true`，各返回 11,443 项。
- 测试对象沿用此前采集涉及的数据源 `331582246938951681` 和 Schema `WINDBA`。原始采集目录当前不在工作区，无法复核本次请求与原采集请求是否逐字段相同。
- 无表名请求：[请求](request-base.json) | [完整响应](response-base.json)；附带表名请求：[请求](request-with-table-name.json) | [完整响应](response-with-table-name.json)。每份原始响应约 4.94 MB，本次均完整保存。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在本目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按现场替换地址和组织：

```powershell
# 查询请求文件中指定数据源和 Schema 的表与视图。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/basic/getTables' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request-base.json'
```

## 请求参数

本次基本请求：

```json
{
  "datasourceId": "331582246938951681",
  "schemaName": "WINDBA"
}
```

另一组请求在此基础上增加 `"tableName": "INPATIENT_SETTLEMENT"`。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `datasourceId` | string | `331582246938951681`，数据源 ID |
| `schemaName` | string | `WINDBA`，待查询 Schema |
| `tableName` | string | 对照请求传入 `INPATIENT_SETTLEMENT`；本次实测未起到筛选作用 |

基本请求和附带表名的请求均返回 11,443 项，表名集合相同；附带表名时仍返回其他 11,442 个不同名称。**因此本次环境不能依靠 `tableName` 实现服务端筛选。**

本地参考代码 [BasicController.java](D:/UserProgram/winning-platform-monorepo/winning-dps-df-dataintegration/winning-dps-df-dataintegration-hybrid/src/main/java/com/winning/dps/df/dataintegration/controller/BasicController.java:232) 的 `getTables` 当前只将数据源和 Schema 传给查询服务；该本地版本是否与现场部署完全一致未核实，现场结论以以上实测为准。字段必填性、默认值和其他环境行为未测试。

## 返回结果

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，查询接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | array | 表和视图元数据数组，本次 11,443 项 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

本次 `tableType` 分布：`TABLE` 11,013 项，`VIEW` 430 项；`schemaName` 均为 `WINDBA`。其中存在 `INPATIENT_SETTLEMENT`，可将其表名、Schema 和数据源 ID 用于 [getColumns](../get-columns/README.md) 查询字段。

### 表对象 `data[]`

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id` | string | 表对象 ID；两次请求对同名表的 ID 均不同，不能假定跨次稳定 |
| `tableName`、`schemaName`、`tableType` | string | 表名、Schema 和类型；本次类型为 `TABLE` 或 `VIEW` |
| `datasourceId` | string | `331582246938951681`，所属数据源 |
| `loadFlag`、`isDel` | number | 本次均分别为 `1`、`0`；具体业务语义未验证 |
| `orgId`、`jobId`、`stepId`、`taskId` | null | 本次均为 `null` |
| `tableGroup`、`tableAlias`、`tableComment` | null | 本次均为 `null`，表分组、别名和备注相关字段 |
| `modelSno`、`extendParam` | null | 本次均为 `null`，具体用途未验证 |
| `createTime`、`updateTime`、`remark` | null | 本次均为 `null` |
| `hasChild`、`whereString`、`columnList`、`compareResult` | null | 本次均为 `null`；不能据此认定表没有字段 |

两组结果按 `tableName` 对齐后，11,443 项仅 `id` 字段不同；这只是两次请求的观察，不代表其他表元数据永不变化。完整结果见两份响应文件。

## 样本边界

仅测试一个数据源和 Schema，以及有无 `tableName` 两种请求；未测试其他数据源、大小写、空 Schema、参数缺失、权限错误或分页能力。本次数据较大、两次请求各约 30 秒，响应大小与耗时随现场环境变化。HTTP 200 仍需结合 `success` 和 `errorDetail` 判断。
