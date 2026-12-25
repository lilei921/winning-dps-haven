# 批量加入调度：batchCreateSchedule

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/batchCreateSchedule`；请求体：`application/json`。
- **此接口实际写入调度配置。** 2026-12-11 约 14:59（UTC+8），组织 `490029692674048` 下，对作业 `5X-手术麻醉执行记录_副本_202612111400`（ID `542372807651328`）以 `BATCH` 模式、默认采集集群 `1` 提交一次。
- HTTP 200，`success=true`，`data="成功！"`。[完整请求](batch-request.json) | [完整响应](batch-response.json)
- 提交后按作业 ID 回查到 1 条 `BATCH` 调度作业，ID `542387322699776`，`releaseState=OFFLINE`；9 条任务的 `scheduleState` 均变为 `1`。加入成功不代表调度已上线或执行。

## 调用关系

1. 调用 [pageEtlJob](../page-etl-job/README.md)，在响应 `data` 数组中选择目标作业对象，确认 ID 和组织。[本次请求](page-before-request.json) | [响应](page-before-response.json)
2. 按需要选择执行模式和集群。本次使用 `BATCH`，集群 `1` 来自同组织[集群查询](../create-schedule/clusters-response.json)中的默认项；页面批量入口要求用户选择执行模式和集群。
3. 将选中的作业对象放入 `jobList` 数组，和 `executionModes`、`workCluster` 一起传给本接口。本次 `jobList` 仅一项，其中列表响应的 `tasks=[]` 和 `executionModes=[]` 均保留原样；无需手工拼入任务即可成功完成本次测试。[实际请求](batch-request.json)
4. 通过 `schedule/pageEtlScheduleJob` 回查调度作业，通过 `task/getTaskDetails` 回查任务状态。返回的 `data` 是成功消息，不包含调度作业 ID，需要另行查询。

本地源码显示，批量接口先根据作业 ID 加载任务并检查执行模式，再由批量服务调用 `createSchedule`。页面与服务的本地源码版本是否与现场部署一致尚未核实；上述运行行为以本次请求和响应为准。

## 请求头和调用

| 请求头 | 本次值 |
|---|---|
| `Content-Type`、`Accept` | `application/json` |
| `accept-system-org` | `490029692674048` |
| `authorization` | `<authorization>`；真实凭据未记录 |

以下命令会实际创建调度。应先确认目标作业、执行模式、集群和现有调度；不要直接复用历史请求快照。示例执行前将有效认证值设置到当前终端环境变量 `DF_AUTHORIZATION`：

```powershell
# 使用已确认的请求体，为选中的作业创建调度。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/batchCreateSchedule' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@batch-request.json'
```

## 请求参数

结构示意（`jobList` 中的作业对象已省略其他字段，不能据此认定它们可省略）：

```json
{
  "executionModes": ["BATCH"],
  "workCluster": "1",
  "jobList": [
    {
      "id": "542372807651328",
      "orgId": "490029692674048",
      "jobName": "5X-手术麻醉执行记录_副本_202612111400",
      "tasks": [],
      "executionModes": []
    }
  ]
}
```

| 字段 | 本次类型 | 本次值 / 说明 |
|---|---|---|
| `executionModes` | array | `["BATCH"]`，执行模式；未验证 `STREAMING` 或两种模式同时提交 |
| `workCluster` | string | `"1"`，默认采集集群 ID |
| `jobList` | array | 一条作业对象，来自 `pageEtlJob.data[0]` |
| `jobList[].id`、`jobList[].orgId` | string | 作业 ID 和所属组织 ID |
| `jobList[].tasks`、`jobList[].executionModes` | array | 本次均为空数组；其他作业字段及实际请求见 [batch-request.json](batch-request.json) |

本次没有验证最小必填字段、多个作业或已有调度模式重复提交时的处理方式。

## 返回结果

| 字段 | 本次类型和值 | 说明 |
|---|---|---|
| `success` | boolean，`true` | 本次业务成功 |
| `errorDetail` | null | 本次无错误；批量接口失败结构未实测 |
| `data` | string，`成功！` | 成功提示，不含新调度作业 ID |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean，`false` | 具体语义未验证 |

## 提交前后回查

| 检查项 | 提交前 | 提交后 |
|---|---|---|
| 作业 `scheduleState` | `0` | `1` |
| 按 `jobId` 遍历匹配调度列表 | 0 条 | 1 条，`executionMode=BATCH` |
| 任务 | 查询到 9 条（见[此前任务查询](../create-schedule/tasks-before-response.json)） | 9 条，`scheduleState` 均为 `1` |
| 调度作业 | 无匹配 | ID `542387322699776`，`releaseState=OFFLINE`，`total=9` |

证据：[提交前作业](page-before-response.json)、[提交后作业](page-after-response.json)、[提交后任务](tasks-after-response.json)、[提交前调度第 1 页](schedule-before-page1-response.json)和[第 2 页](schedule-before-page2-response.json)、[提交后调度第 1 页](schedule-after-page1-response.json)和[第 2 页](schedule-after-page2-response.json)。前后分别读取全部 131 条和 132 条调度列表记录，再按 `jobId` 匹配；分页列表中 `total=9` 是该调度作业返回的任务数，未展开调度任务逐条核对。

## 样本边界

2026-12-11 在组织 `490029692674048` 传 `tasks: []` 成功创建离线调度。2026-12-17 在组织 `490029647110144` 隔离测试中证实关键坑点：**`jobList[]` 中的作业对象必须保持 `tasks: []`（来自 `pageEtlJob` 原样），切勿预先填入 `getTaskDetails.data`**；若传入非空 `tasks`，后端会重复创建出 2 条同 `taskId` 的 `scheduleTasks`，导致后续 `getScheduleJob` 与 `deleteScheduleJob` 均报 `10001: Duplicate key EtlTask`（仅能通过 `getScheduleChild` + `deleteScheduleTask` 删除重复子任务后才可删除调度作业）。
