# 保存调度作业：saveScheduleJob

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/schedule/saveScheduleJob`；请求类型：`application/json`。
- **这是实际写入接口。** 2026-12-11 15:11（UTC+8），在组织 `490029692674048` 下，对离线调度作业 `542387322699776` 使用调用前读取的完整详情原值保存一次。
- HTTP 200，`success=true`，响应 `data` 为调度作业对象；9 条任务与 9 条关系均返回。保存后回查，作业和任务更新时间发生变化，关系的创建和更新时间也发生变化。
- [保存前请求](before-request.json) | [保存前响应](before-response.json) | [保存请求](save-request.json) | [保存响应](save-response.json) | [保存后请求](after-request.json) | [保存后响应](after-response.json)。

## 请求头和调用关系

| 请求头 | 本次值 |
|---|---|
| `Content-Type`、`Accept` | `application/json` |
| `accept-system-org` | `490029692674048` |
| `authorization` | `<authorization>`，真实凭据未保存 |

1. 通过 [pageEtlScheduleJob](../page-schedule-job/README.md) 选择目标调度作业，再使用调度作业 ID 和组织 ID 调用 [getScheduleJob](../get-schedule-job/README.md)，取得包含任务和关系的完整 `data` 对象。
2. 确认目标作业、执行状态、任务和关系后，将该 **`data` 对象**直接作为本接口请求体；不要传完整响应信封。列表响应的 `scheduleTasks`、`relations` 本次均为空，不能用列表对象替代已填充的详情对象。本次详情含 9 条任务与 9 条关系。
3. 保存后用 `getScheduleJob` 回查并对比。响应中的 `data.id` 是调度作业 ID；保存成功不表示作业已上线或已运行。

在请求文件目录执行前，将有效认证值放入当前终端环境变量 `DF_AUTHORIZATION`，并按现场替换地址和组织。此命令实际写入；`save-request.json` 是历史快照，实际操作应先重新读取并确认：

```powershell
# 提交已确认的调度作业完整详情。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/schedule/saveScheduleJob' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@save-request.json'
```

## 入参

本次请求直接使用 `getScheduleJob.data` 完整对象；示意如下，省略字段不代表允许省略：

```json
{
  "id": "542387322699776",
  "orgId": "490029692674048",
  "jobId": "542372807651328",
  "name": "5X-手术麻醉执行记录_副本_202612111400",
  "executionMode": "BATCH",
  "scheduleType": "NORMAL",
  "scheduleTasks": [{ "id": "542387323211776", "taskId": "542372910428160" }],
  "relations": [{ "id": "542387323637760", "scheduleJobId": "542387322699776" }]
}
```

| 字段 | 本次类型及说明 |
|---|---|
| `id`、`orgId`、`jobId` | string；调度作业 ID、所属组织 ID、来源集成作业 ID |
| `name`、`executionMode`、`scheduleType` | string；本次为目标作业名称、`BATCH`、`NORMAL` |
| `failureStrategy`、`processInstancePriority` | string；本次为 `CONTINUE`、`MEDIUM` |
| `workCluster`、`workerGroup`、`tenantCode` | string；本次为 `1`、`default`、`default` |
| `scheduleTasks` | array；本次为详情返回的 9 条调度任务，每条带自身 ID、所属调度作业及关联集成任务 ID |
| `relations` | array；本次为详情返回的 9 条关系，记录节点及前后关系 |
| `scheduleJobs`、`children`、`job` | array / object；本次完整详情原样传入，`scheduleJobs=[]`、`children` 有 9 项、`job` 为来源作业对象 |

本地源码显示保存普通调度作业时会比较现有任务并处理关系；现场版本是否一致未核实。不要以这次成功样本推断缺省任务、关系或部分数组是安全的。字段的最小必需集合、空数组及部分任务的处理均未测试。

## 返回结果

| 字段 | 本次类型和值 / 说明 |
|---|---|
| `success` | boolean，`true` |
| `errorDetail` | null；本次无错误 |
| `data` | object；保存后调度作业，`id=542387322699776`、`executionMode=BATCH`、`releaseState=OFFLINE`；`scheduleTasks`、`relations` 各 9 条 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null；本次均为空 |
| `blockInWarn` | boolean，`false`；具体语义未验证 |

完整字段和值见[响应](save-response.json)。HTTP 200 不等于业务成功，应检查 `success` 和 `errorDetail` 并回查。

## 保存前后对照

| 检查项 | 保存前 | 保存后 |
|---|---|---|
| 调度作业 `updateTime` | `2026-12-11 14:59:40` | `2026-12-11 15:11:28` |
| 任务 | 9 条 | 9 条；ID 不变，9 条 `updateTime` 均变为 `15:11:28` |
| 关系 | 9 条 | 9 条；ID 不变，9 条 `createTime` 和 `updateTime` 均变为 `15:11:28` |
| 作业状态 | `OFFLINE` | `OFFLINE` |

将 `scheduleTasks`、`children`、`relations` 按 ID 排序后逐字段比较，除上述时间字段外，本次回查 JSON 未发现其他差异；任务同时出现在 `children` 中，其更新时间也相应变化。回查仅覆盖查询接口暴露的数据，不证明其他内部副作用不存在。

## 样本边界

仅验证一个离线 `BATCH` 普通调度作业、完整 9 条任务和 9 条关系的原值保存。未测试修改业务字段、空或部分数组、调度编排、在线作业、并发修改、权限错误或失败响应，也未执行或上线调度。
