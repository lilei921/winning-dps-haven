# 查询作业列表详情：getJobDetails

## 接口与实测结果

- 用途：根据作业对象条件查询作业列表。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/getJobDetails`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:39（UTC+8）。空对象和仅传组织 ID 的请求均返回 57 条；指定作业 ID 和组织 ID 返回 1 条。
- 原始页面采集记录曾观察到返回 57 条作业；采集目录当前不在工作区，无法复核页面请求体。本次用四组请求独立验证。
- 此接口 `getJobDetails` 返回数组，与 `getJobDetail` 单条详情接口名称相近，调用时注意末尾 `s`。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在本目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址和组织：

```powershell
# 以作业 ID 和组织 ID 查询作业对象列表。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/getJobDetails' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request-by-id.json'
```

## 请求参数与对照结果

本次指定作业的请求体：

```json
{
  "id": "542323719725056",
  "orgId": "490029647110144"
}
```

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id` | string | 作业 ID；可取自 `pageEtlJob` 返回的 `data[].id` |
| `orgId` | string | 作业所属组织 ID |

| 请求方式 | HTTP / 业务结果 | 本次观察与报文 |
|---|---|---|
| 无请求体 | 200 / `success=false` | `errorDetail.code=10001`，内部原因为 `10000`；[完整响应](response-no-body.json) |
| `{}` | 200 / `success=true` | 返回 57 条；[请求](request-empty-object.json)、[响应](response-empty-object.json) |
| 仅 `orgId` | 200 / `success=true` | 返回 57 条，与空对象响应完全相同；[请求](request-org-only.json)、[响应](response-org-only.json) |
| `id` 和 `orgId` | 200 / `success=true` | 返回指定作业 1 条；[请求](request-by-id.json)、[响应](response-by-id.json) |

本次无正文失败与空对象成功，说明二者不能视为等价；失败的确切根因未确认。未验证仅传 `id`、其他字段的过滤规则、跨组织或空结果。

## 返回结果

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | 成功请求为 `true`，无正文请求为 `false` |
| `errorDetail` | null / object | 成功时为 `null`；失败时包含 `code`、`message`、`detailMsg`、`original` 等 |
| `data` | array / null | 成功时为作业对象数组；失败时为 `null` |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

### 作业对象 `data[]`

| 字段 | 类型（本次） | 本次指定作业的值 / 说明 |
|---|---|---|
| `id`、`orgId` | string | `542323719725056`、`490029647110144`，作业及组织 ID |
| `jobName` | string | `WiNEX-住院费用_副本_202612111040` |
| `topicId`、`productId`、`firmId` | string / null | 主题、产品和厂商 ID；57 条样本中 `firmId` 有空值 |
| `sourceDatasourceId`、`sourceSchemaName` | string | `331582246938951681`、`WINDBA`，源数据源和 Schema |
| `targetDatasourceId`、`targetSchemaName` | string | `331555549422239744`、`public`，目标数据源和 Schema |
| `sourceSysId`、`sourceSysVersion` | string / null | 源系统 ID 和版本；57 条样本中均出现空值 |
| `releaseState` | string | `OFFLINE`，发布状态，其他枚举未验证 |
| `etlType`、`isPublished`、`isDel` | number | 指定作业均为 `0`；类型、发布和删除标志含义未逐项验证 |
| `createTime`、`updateTime` | string | `2026-12-11 10:40:51`、`2026-12-11 13:46:40` |
| `remark` | string / null | 指定作业为 `x-20002`，其他样本可为 `null` |
| `tableNameLike` | string | 本次指定作业为空字符串，具体用途未验证 |
| `tasks`、`executionModes`、`scheduleJobs` | array | 指定作业均为空数组；不能据此断定没有任务或调度 |
| `workCluster`、`isAll`、`refreshMeta`、`debugTaskIds`、`expectedConfigDigest` | null | 本次指定作业均为 `null` |
| `existFlag`、`shared`、`editable` | boolean | 指定作业均为 `false`；判断规则未验证 |
| `upgradeOperate`、`shareOrgIds`、`orgName`、`shareOrgNames` | null | 本次指定作业均为 `null` |
| `isReplaceTgt`、`isReplaceSrc`、`scheduleState` | number | 指定作业均为 `0`；具体取值语义未验证 |

指定作业在本接口中 `tasks=[]`，而 [getTaskDetails](../get-task-details/README.md) 的实测返回 6 条任务；需要任务列表时应使用对应接口。此处 `editable=false`、`workCluster=null` 等结果也不应直接与其他接口的同名字段视为等价。

## 样本边界

仅在一个组织下测试上述四种请求。未测试分页、排序、其他条件、任务列表加载、跨组织和认证失败；本地代码版本与现场部署是否一致未核实。HTTP 200 不等于业务成功，应检查 `success` 和 `errorDetail`。
