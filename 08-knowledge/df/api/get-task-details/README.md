# 查询作业下的任务：getTaskDetails

## 接口与实测结果

- 用途：页面展开作业时，查询该作业下的任务列表。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/getTaskDetails`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:23（UTC+8）。采集的完整请求返回 HTTP 200、`success=true`，`data` 包含 6 个任务。
- 参考：[页面操作采集记录](../job-dev-1211/README.md)，记录 35、39；作业来自 [pageEtlJob](../page-etl-job/README.md)。
- 本次完整报文：[请求 JSON](request.json) | [响应 JSON](response.json)。请求沿用记录 35 的作业 DTO 和前端树节点字段。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址及组织：

```powershell
# 使用采集的完整请求体查询作业下的任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/getTaskDetails' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

完整请求见 [request.json](request.json)。其主体是作业 DTO，`id` 对应上游 `pageEtlJob` 返回的作业 ID，`orgId` 对应作业所属组织；采集时页面还附带树节点字段。

### 直接使用作业查询结果

2026-12-11 约 14:21（UTC+8），将 [pageEtlJob 本次响应](../page-etl-job/response-20261211-1358.json) 的 `data[0]` 原样作为 `POST /dataintegration/api/v1/task/getTaskDetails` 的 JSON 请求体，使用上文列出的组织和认证请求头。此请求包含 38 个字段，没有附加 `keyId`、`hasChild`、`parentIndex`、`children` 或 `_X_ROW_CHILD`。

- [实际请求 JSON](request-page-result.json) | [完整响应 JSON](response-page-result.json)。请求中的作业 `id` 为 `542323719725056`，`orgId` 为 `490029647110144`；`remark` 为 `x-20002`，`updateTime` 为 `2026-12-11 13:46:40`。
- HTTP 200，`success=true`，`errorDetail=null`；`data` 为 6 条任务，均属于该作业。任务 ID 和名称与下方此前成功样本相同；6 条记录的 `taskDetail` 均为 `null`。
- 与此前保存的成功响应相比，6 条任务中只有任务 `542323724328960` 的 `updateTime` 不同；未核实变化原因。
- 此结果仅证明该作业、该组织和这次完整作业对象可以成功查询，不证明所有字段必填，也不证明其他作业或版本适用。上游响应与任务查询相隔一段时间，不能据此保证作业对象始终是最新状态。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`orgId` | string | `542323719725056`、`490029647110144`；作业 ID、组织 ID |
| `jobName` | string | `WiNEX-住院费用_副本_202612111040`，作业名称 |
| `topicId`、`productId`、`firmId` | string | 主题、产品、厂商 ID，分别为 `331556734833213441`、`2`、`102914335293440` |
| `sourceDatasourceId`、`sourceSchemaName` | string | 源数据源 ID `331582246938951681`、Schema `WINDBA` |
| `targetDatasourceId`、`targetSchemaName` | string | 目标数据源 ID `331555549422239744`、Schema `public` |
| `sourceSysId`、`sourceSysVersion` | string | 源系统 ID `335479274865948672`、版本 `V1.0` |
| `releaseState` | string | `OFFLINE`，发布状态 |
| `etlType`、`isPublished`、`isDel` | number | 均为 `0`；类型、发布标记和删除标记，枚举语义未验证 |
| `createTime`、`updateTime` | string | 均为 `2026-12-11 10:40:51`，采集时的创建和更新时间 |
| `remark`、`expectedConfigDigest` | null | 本次均为 `null` |
| `tasks`、`executionModes`、`scheduleJobs` | array | 本次均为空数组 |
| `workCluster` | string | `1`，工作集群相关值 |
| `isAll`、`refreshMeta`、`debugTaskIds` | null | 本次均为 `null`，含义未验证 |
| `existFlag`、`upgradeOperate` | boolean、null | 分别为 `false`、`null`，含义未验证 |
| `isReplaceTgt`、`isReplaceSrc` | number | 均为 `0`，替换目标 / 源相关标志，取值语义未验证 |
| `shareOrgIds`、`shareOrgNames` | array | 均为空数组，共享组织 ID 和名称 |
| `orgName` | string | `2604-winex`，组织名称 |
| `shared`、`editable` | boolean | 分别为 `false`、`true`，共享和可编辑状态 |
| `scheduleState` | number | `0`，调度状态；枚举未验证 |
| `keyId` | string | `542323719725056_490029647110144`，页面树节点标识 |
| `hasChild`、`parentIndex` | boolean、number | `true`、`1`，页面树节点相关字段 |
| `children`、`_X_ROW_CHILD` | array | 均为空数组，页面树节点相关字段 |

### 精简请求验证

| 请求体 | HTTP / 业务结果 | 观察 |
|---|---|---|
| [仅包含 `id`](request-id-only.json) | 200 / `success=false` | [响应](response-id-only.json)的 `errorDetail.code` 为 `jobId and orgId is null!` |
| [包含 `id` 和 `orgId`](request-minimal.json) | 200 / `success=false` | [响应](response-minimal.json)为 `errorDetail.code=10001`，内部原因为 `10000`；不能据此确定还缺少哪个字段 |
| [页面采集的完整请求](request.json) | 200 / `success=true` | 返回 6 个任务 |
| [作业查询返回的单条完整对象](request-page-result.json) | 200 / `success=true` | 未附页面树节点字段，返回 6 个任务 |

以上仅验证了表中组合；尚未确定最小请求体、每个字段是否必填，或失败的确切根因。示例调用应使用完整请求并根据实际作业更新内容。

### 以单条任务对象作为请求体

2026-12-11 13:50（UTC+8），以本接口此前响应 `data[0]` 的完整任务对象作为请求体，再次调用同一 `task/getTaskDetails`：

- 任务 `id`：`542323724328960`；对象中的 `jobId`：`542323719725056`；`orgId`：`490029647110144`。
- HTTP 200，但 `success=false`，`data=null`；`errorDetail.code` 和 `message` 均为 `非隶属机构，无操作权限`。
- [实际请求](request-task-object.json) | [完整响应](response-task-object.json)。

这次测试未能用任务对象成功查询。错误文字并不能单独证明用户确实缺少组织权限，也不能据此确定接口如何解释任务对象中的 `id`；尚未核实具体判定逻辑。此前以作业 DTO 调用同一接口成功，不应把两种入参视为等价。

## 返回结果

完整响应见 [response.json](response.json)。本次 6 条记录的 `jobId` 均为 `542323719725056`：

| 任务 ID | `taskName` | 目标表 `tableName` |
|---|---|---|
| `542323724328960` | `inp_settlement-住院结算` | `inp_settlement` |
| `542323760398336` | `inp_settlement_detail-住院结算明细` | `inp_settlement_detail` |
| `542323791785984` | `inp_bill-住院账单` | `inp_bill` |
| `542323819995136` | `inp_bill_detail-住院账单明细` | `inp_bill_detail` |
| `542323850563584` | `inp_settlement_payment-住院结算单支付明细` | `inp_settlement_payment` |
| `542323878768640` | `INP_SETTLEMENT_X_INVOICE-住院结算单与发票关系` | `inp_settlement_x_invoice` |

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | 成功请求为 `true`；精简请求为 `false` |
| `errorDetail` | null / object | 成功时为 `null`，失败时含 `code`、`message`、`detailMsg` 等，见失败响应 |
| `data` | array | 成功时为任务数组，本次 6 条；失败响应中为 `null` |
| `appid`、`traceid`、`hostip`、`hostport` | null | 本次成功响应均为 `null` |
| `warnCode`、`warnMsg` | null | 本次成功响应均为 `null` |
| `blockInWarn` | boolean | `false`；具体语义未验证 |

### 任务字段（`data[]`）

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`orgId`、`jobId` | string | 任务、组织、所属作业 ID |
| `taskName` | string | 任务名称，见上表 |
| `tableId`、`tableName`、`schemaName` | string | 目标表 ID、表名和 Schema；本次 Schema 均为 `public` |
| `tableComment` | string / null | 表备注；前 4 条有文本，后 2 条为 `null` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源和目标数据源 ID |
| `sourceSchemaName` | string | 源 Schema，本次为 `WINDBA` |
| `taskDetail` | null | 本次均为 `null`；任务具体配置不能从本次列表响应获取 |
| `releaseState` | string | 均为 `OFFLINE`，其他枚举未验证 |
| `isPublished`、`useJson`、`isDel` | number | 均为 `0`；发布、JSON 使用及删除相关标记，取值语义未验证 |
| `createTime`、`updateTime` | string | 创建及更新时间，具体值见完整响应 |
| `remark` | null | 本次均为 `null`，任务备注 |
| `qualityRule` | number | 均为 `1`，质量规则相关值，具体语义未验证 |
| `tableNameLike`、`modelName` | null | 本次均为 `null`，具体用途未验证 |
| `operateType` | string | 均为 `NONE`，其他取值及含义未验证 |
| `topicId`、`productId` | string | 主题 ID `331556734833213441`、产品 ID `2` |
| `scheduleTasks` | array | 均为空数组；不能据此断定没有调度 |
| `executionMode`、`whereString`、`workerGroup` | null | 均为 `null`，执行模式、条件及工作组相关字段 |
| `existFlag`、`upgradeOperate` | boolean、null | 分别均为 `false`、`null`，具体用途未验证 |
| `isReplaceTgt`、`isReplaceSrc` | number | 均为 `0`，替换目标 / 源相关标志，取值语义未验证 |
| `scheduleState` | number | 均为 `0`，调度状态，枚举含义未验证 |
| `taskType`、`type` | string | 均为 `DF`；两个字段的区别及其他取值未验证 |

## 样本边界

本次仅对一个组织、一个作业及其一条任务测试上述请求。未测试空作业、其他作业类型、错误认证、跨组织访问及各枚举值。字段类型是本次 JSON 实际类型，并非完整接口契约；HTTP 200 不代表业务成功，应检查 `success` 和 `errorDetail`。
