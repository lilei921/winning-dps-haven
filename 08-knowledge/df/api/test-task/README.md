# 提交任务测试：testTask

## 接口与实测结果

- 用途：提交任务测试运行。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/testTask`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:58:28（UTC+8）。HTTP 200、`success=true`、`data="成功！"`。
- **本次实际提交了一次任务测试。** 接口成功表示提交被接受；随后新产生的任务实例最终状态为 `FAILURE`，不代表任务运行成功。
- [完整请求](request.json) | [完整响应](response.json)。页面采集记录 63 的请求被截断；本次请求保留完整 JSON。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

以下命令会实际触发任务测试。在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按现场替换地址和组织。请求文件是本次快照，实际测试前应重新读取并确认任务详情。

```powershell
# 提交当前目录中已确认的完整任务详情进行测试。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/testTask' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

本次先调用 [getTaskDetail](../get-task-detail/README.md)，将响应 `data` 对象原样作为请求体，不包含 `success`、`errorDetail` 等外层字段。[保存的详情响应](before-detail-response.json)与[实际请求](request.json)可供对照。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`jobId`、`orgId` | string | 任务 `542323724328960`、作业 `542323719725056`、组织 `490029647110144` |
| `taskName`、`taskType`、`type` | string | `inp_settlement-住院结算`、`DF`、`DF` |
| `tableId`、`tableName`、`schemaName` | string | 目标表 `542323723378688`、`inp_settlement`、`public` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源及目标数据源 ID |
| `stepList` | array | 本次任务的 9 个步骤，含输入、合并和输出步骤及其字段、关联和映射配置 |
| `hopList` | array | 本次任务的 8 条步骤连接 |
| 其他字段 | 多种 | 包括任务状态、调度及步骤配置等，见[任务详情字段说明](../get-task-detail/README.md)和完整请求 |

这次仅验证完整任务详情可以提交；必填字段、最小请求体和其他任务类型未测试。

## 响应参数

本次完整响应：

```json
{
  "success": true,
  "errorDetail": null,
  "data": "成功！",
  "appid": null,
  "traceid": null,
  "hostip": null,
  "hostport": null,
  "warnCode": null,
  "warnMsg": null,
  "blockInWarn": false
}
```

| 字段 | 类型（本次） | 说明 |
|---|---|---|
| `success` | boolean | `true`，本次提交接口成功 |
| `errorDetail` | null | `null`，提交失败的响应未测试 |
| `data` | string | `成功！`；本次响应不包含任务实例 ID |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体语义未验证 |

## 运行状态与日志

提交前查询任务日志列表，未发现实例 `542372297412608`；提交后在 `getTaskLogs` 响应中出现该实例，本次据此关联到这次提交。完整列表见[提交前](before-logs-response.json)、[首次查询](logs-response-01.json)和[终态查询](logs-response-05.json)。

| 时间（UTC+8） | 观察到的状态 |
|---|---|
| 13:58:28 | `testTask` 返回提交成功 |
| 13:58:33 | `SUBMITTED_SUCCESS` |
| 13:58:42 | `RUNNING_EXECUTION`；实例记录的开始时间为 13:58:40 |
| 13:59:07 | `FAILURE`；实例记录的结束时间为 13:59:00 |

任务实例 ID：`542372297412608`，名称 `inp_settlement-住院结算_DEBUG`，`testFlag=1`。该关联依据提交前后列表变化，响应本身没有返回实例 ID；并发提交时仍需结合更多信息确认。

日志通过 `POST /dataintegration/api/v1/log/readLog` 查询，参数使用 `taskInstanceId=542372297412608`，并按采集记录分段读取。日志记录 `Submit dfEngineTask failed` 和 `JobSubmitFailedException`，错误来源 `EngineJobResult` 的内容为 `null`；仅凭这些日志无法确定更底层根因。

- [日志首段](execution-log-response.json)：`skipLineNum=0`、`limit=2000`。
- [日志后续段 1](execution-log-page-01.json)：`skipLineNum=30`、`limit=2000`。
- [日志后续段 2](execution-log-page-02.json)：`skipLineNum=961`、`limit=2000`，包含失败信息。

本次没有验证任务是否对目标数据产生了写入或其他副作用，也没有进一步排查引擎侧原因。

## 样本边界

仅对一个已有 DF 任务提交一次测试；未测试提交失败、其他任务类型、错误认证、并发运行及最小请求体。HTTP 200 和 `success=true` 不能替代任务实例终态检查。
