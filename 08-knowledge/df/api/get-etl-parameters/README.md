# 查询 ETL 参数：getEtlParameters

## 接口与实测结果

- 用途：按参数作用域及关联对象查询 ETL 参数。本次查询指定任务的参数。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getEtlParameters`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:20:23（UTC+8）。HTTP 200，`success=true`，`data=[]`。
- 参考：页面调用采集记录（记录 84、87，未随仓库保存）；两次采集使用相同参数，响应均为空数组。
- [完整请求](request.json) | [完整响应](response.json)。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按现场替换地址及组织：

```powershell
# 查询请求文件中指定任务的 ETL 参数。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/basic/getEtlParameters' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

```json
{
  "orgId": "490029647110144",
  "paramScope": "TASK",
  "taskId": "542323724328960",
  "jobId": "542323719725056"
}
```

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `orgId` | string | `490029647110144`，任务所属组织 ID |
| `paramScope` | string | `TASK`，本次查询任务作用域；其他取值未测试 |
| `taskId` | string | `542323724328960`，任务 ID，可取自 `getTaskDetails` 的 `data[].id` 或 `getTaskDetail` 的 `data.id` |
| `jobId` | string | `542323719725056`，任务所属作业 ID |

本次仅验证上述完整组合。字段是否必填、默认值、其他作用域及跨组织行为未测试。

## 返回结果

```json
{
  "success": true,
  "errorDetail": null,
  "data": [],
  "appid": null,
  "traceid": null,
  "hostip": null,
  "hostport": null,
  "warnCode": null,
  "warnMsg": null,
  "blockInWarn": false
}
```

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，查询接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | array | 空数组，本次查询未返回任务作用域参数 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

## 样本边界

2026-12-11 样本针对 `paramScope=TASK` 返回空数组。2026-12-17 在机构 `490029647110144` 补充实测了其余 4 级作用域（`SYSTEM` 0 条、`GLOBAL` 117 条、[样本](response-global-sample.json)；`ORG` 1 条、[响应](response-org.json)；`JOB` 3 条、[响应](response-job.json)，合计 121 条与 `basic/pageEtlParameter` 一致）。非空字段确认包含 `id`、`orgId`、`paramScope`、`jobId`、`taskId`、`paramKey`、`paramDirect`（`IN`/`OUT`）、`paramType`、`paramValue`、`isEnable`、`isDel`、`remark`。

**Restish 命令名坑点**：OpenAPI 中 `/api/v1/schedule/getEtlParameters` 占用了 `getEtlParameters`，本接口的 `operationId` 为 `getEtlParameters_1`（Restish 应调用 `df-integration get-etl-parameters-1 <org-id>` 或原生相对路径 `post /dataintegration/api/v1/basic/getEtlParameters?orgId=<orgId>`）。
