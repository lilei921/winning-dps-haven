# 查询 ETL 参数：getEtlParameters

## 接口与实测结果

- 用途：按参数作用域及关联对象查询 ETL 参数。本次查询指定任务的参数。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getEtlParameters`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:20:23（UTC+8）。HTTP 200，`success=true`，`data=[]`。
- 参考：[页面调用采集记录](../job-dev-1211/README.md)，记录 84、87；两次采集使用相同参数，响应均为空数组。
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

本次响应为空，**无法从样本确定 `data[]` 中参数对象的字段、类型或含义**；也不能据此断定其他作用域、其他任务或运行时没有参数。未测试非空结果、参数缺失、无效 ID、其他作用域及错误认证。HTTP 200 仍需结合 `success` 和 `errorDetail` 判断。
