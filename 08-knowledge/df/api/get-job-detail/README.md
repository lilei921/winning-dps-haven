# 查询单个作业详情：getJobDetail

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/getJobDetail`；请求体为 JSON。
- 实测时间：2026-12-11 约 14:45（UTC+8）；组织 `490029647110144`，作业 `542323719725056`。
- 将 [pageEtlJob 响应](../page-etl-job/response-20261211-1358.json)中的 `data[0]` 完整作业对象作为请求体，两次均返回该作业和 6 条任务。接口 `getJobDetails` 末尾多一个 `s`，返回数组，二者不同。
- HTTP 状态均为 200，业务结果要同时检查 `success`、`errorDetail` 和返回对象的 ID。

## 请求与调用关系

1. 调用 [pageEtlJob](../page-etl-job/README.md)，选择响应 `data` 数组中的目标作业对象；将该**单条对象**作为本接口请求体。此次使用 38 个字段，未验证哪些字段是必需的。[完整请求](request-full-job.json)。
2. 成功响应 `data` 为作业对象，`data.tasks` 为任务数组。本次 6 条任务 ID 与 [getTaskDetails](../get-task-details/README.md) 的样本一致；每条的 `taskDetail` 均为 `null`。若需任务步骤详情，沿用已验证的 `getTaskDetails` → [getTaskDetail](../get-task-detail/README.md) 路径；尚未验证本接口的任务对象直接作为任务详情请求。
3. [saveJob](../save-job/README.md) 的已验证请求由 `pageEtlJob` 的作业对象与 `getTaskDetails` 的任务数组拼装；尚未验证将本接口响应直接用于保存。保存会实际写入。

| 请求头 | 本次值 |
|---|---|
| `Content-Type`、`Accept` | `application/json` |
| `accept-system-org` | `490029647110144` |
| `authorization` | `<authorization>`，不保存真实凭据 |

在本目录运行前将认证值放入当前终端环境变量 `DF_AUTHORIZATION`，地址及组织按现场替换：

```powershell
# 传入已选中的完整作业对象，查询作业和任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/getJobDetail' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request-full-job.json'
```

### 入参对照

| 请求体 | 本次结果 | 报文 |
|---|---|---|
| 无请求体 | `success=false`，`WS0990003`，提示缺少请求体 | [响应](response-no-body.json) |
| `{}` | `success=false`，提示非隶属机构，无操作权限 | [请求](request-empty-object.json)、[响应](response-empty-object.json) |
| 仅 `orgId` | `success=false`，提示非隶属机构，无操作权限 | [请求](request-org-only.json)、[响应](response-org-only.json) |
| 仅 `id` | `success=true`，但 `data.id`、`data.orgId` 均为 `null`，`tasks=[]`；没有取得目标作业 | [请求](request-id-only.json)、[响应](response-id-only.json) |
| `id` 和 `orgId` | 两次均 `success=false`，错误 `10001`，包含 `Duplicate key EtlTaskTable`；具体根因未确认 | [请求](request-by-id.json)、[响应](response-by-id.json)、[重复请求](request-by-id-repeat.json)、[重复响应](response-by-id-repeat.json) |
| 完整作业对象 | 两次均 `success=true`，返回目标作业及 6 条任务 | [请求](request-full-job.json)、[响应](response-full-job.json)、[重复请求](request-full-job-repeat.json)、[重复响应](response-full-job-repeat.json) |

`id` 是作业 ID，`orgId` 是作业所属组织 ID。本次对照不能确定最小必需字段，也不能推断重复键错误由某个特定请求字段直接引起。

## 返回结果

成功响应的顶层 `success` 为 `true`、`errorDetail` 为 `null`、`data` 为对象；其余响应元数据字段参见[完整响应](response-full-job.json)。失败时本次 `data=null`，错误内容见上表。

| `data` 字段 | 本次类型和值 / 说明 |
|---|---|
| `id`、`orgId`、`jobName` | string；作业 ID、组织 ID、作业名称 |
| `topicId`、`productId`、`firmId` | string；主题、产品、厂商 ID |
| `sourceDatasourceId`、`sourceSchemaName` | string；源数据源 ID、Schema，本次 Schema 为 `WINDBA` |
| `targetDatasourceId`、`targetSchemaName` | string；目标数据源 ID、Schema，本次 Schema 为 `public` |
| `sourceSysId`、`sourceSysVersion` | string；源系统 ID 和版本 |
| `releaseState`、`etlType`、`isPublished`、`isDel` | string / number；本次为 `OFFLINE`、`0`、`0`、`0`，枚举语义未逐项验证 |
| `createTime`、`updateTime`、`remark` | string；创建时间、更新时间、备注 |
| `tasks` | array；6 条任务，包含 `id`、`orgId`、`jobId`、`taskName`、表及数据源等字段；本次 `taskDetail` 为 `null` |
| `executionModes`、`scheduleJobs`、`shareOrgIds`、`shareOrgNames` | array；本次均为空数组，不能据此推断其他样本的关联数据 |
| `workCluster`、`orgName` | string；本次为 `1`、`2604-winex` |
| `tableNameLike`、`expectedConfigDigest`、`isAll`、`refreshMeta`、`debugTaskIds`、`upgradeOperate` | null；具体语义未验证 |
| `existFlag`、`shared`、`editable` | boolean；本次为 `false`、`false`、`true`，判断规则未验证 |
| `isReplaceTgt`、`isReplaceSrc`、`scheduleState` | number；本次均为 `0`，取值语义未验证 |

## 样本边界

仅测试一个组织、一个已有作业及上述请求体；未测试不存在的作业、跨组织、认证失败或字段最小组合。重复键错误的来源、完整对象成功的必要条件及其他作业的表现均未确认；现场部署与本地 OpenAPI 版本是否一致也未核实。
