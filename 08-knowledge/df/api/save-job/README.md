# 保存作业：saveJob

## 接口与实测结果

- 用途：保存作业及请求中携带的任务数据。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/saveJob`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:46（UTC+8）。HTTP 200，`success=true`，响应 `data` 为作业对象，包含 6 条任务。
- **这是实际写入接口。** 本次先读取当前作业和任务，以读取到的值拼装请求，没有主动更改业务字段。保存后 `updateTime` 从 `2026-12-11 13:27:55` 变为 `2026-12-11 13:46:40`。
- 完整报文：[实际请求](request.json) | [实际响应](response.json)。参考页面采集记录：[原始调用](../job-dev-1211/README.md)，记录 41。

## 请求头和调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

以下命令会提交保存；在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`。示例文件是本次快照，实际操作时应重新查询目标作业和任务，确认内容后再提交。

```powershell
# 提交当前目录中已确认的作业及任务请求体。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/saveJob' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求体的拼装

1. 调用 [pageEtlJob](../page-etl-job/README.md)，从响应的 `data` 数组中选择目标作业对象。
2. 调用 [getTaskDetails](../get-task-details/README.md)，取得该作业对应的响应 `data` 任务数组。
3. 以第 1 步的作业对象为请求体，并用第 2 步的任务数组替换其中的 `tasks`。注意 `getTaskDetails` 的整个响应信封不能直接放入 `tasks`。

结构示意（省略的字段见完整请求，不能据此认为可省略）：

```json
{
  "id": "542323719725056",
  "orgId": "490029647110144",
  "jobName": "WiNEX-住院费用_副本_202612111040",
  "remark": "x-20002",
  "tasks": [
    { "id": "542323724328960", "jobId": "542323719725056", "taskName": "inp_settlement-住院结算" }
  ]
}
```

| 字段 | 本次来源及说明 |
|---|---|
| 作业顶层字段 | 来自 `pageEtlJob` 响应 `data` 中的目标作业，字段及类型见[作业列表文档](../page-etl-job/README.md) |
| `id`、`orgId` | 顶层作业 ID、组织 ID；本次为 `542323719725056`、`490029647110144` |
| `tasks` | `getTaskDetails` 响应的 `data` 数组，本次 6 项；任务字段及类型见[任务列表文档](../get-task-details/README.md) |
| `tasks[].id`、`tasks[].jobId`、`tasks[].orgId` | 任务 ID、所属作业 ID 和组织 ID；本次均属于目标作业和组织 |

本次实际请求直接使用上述两个接口的当前响应拼装，未附加页面采集请求中的树节点字段（如 `keyId`、`children`、任务的 `_X_ROW_KEY`），保存成功。各字段是否必填、空任务数组或部分任务数组的处理方式尚未测试。

## 响应与回查

成功响应的顶层字段包括 `success`、`errorDetail`、`data`、`appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` 和 `blockInWarn`；本次 `success=true`，`errorDetail=null`，`blockInWarn=false`，其他元数据字段为 `null`。`data` 是保存后的作业对象，而非数组；`data.tasks` 包含 6 个任务。完整字段和值见 [response.json](response.json)。

| 检查项 | 保存前 | 保存后回查 |
|---|---|---|
| 作业 ID | `542323719725056` | 相同 |
| 备注 `remark` | `x-20002` | `x-20002` |
| 更新时间 `updateTime` | `2026-12-11 13:27:55` | `2026-12-11 13:46:40` |
| 任务 | 6 条 | 6 条，任务列表对象逐项一致 |
| 作业列表对象 | 当前数据 | 除 `updateTime` 外与保存前一致 |

证据：[保存前作业](before-page-response.json)、[保存前任务](before-tasks-response.json)、[保存后作业](after-page-response.json)、[保存后任务](after-tasks-response.json)。回查只能证明这两个查询接口返回的数据一致，不能证明保存过程没有触发其他内部副作用。

## 样本边界

本次仅验证指定组织、一个已有作业和完整 6 项任务的原值保存。未测试创建作业、修改业务字段、空数组、部分任务、并发修改、错误认证或失败响应。HTTP 200 仍需结合 `success`、`errorDetail` 和回查判断。
