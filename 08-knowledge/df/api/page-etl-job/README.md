# 分页查询作业：pageEtlJob

## 接口与实测结果

- 2026-12-11 约 13:58（UTC+8）使用用户提供的组织标识和认证信息再次查询：HTTP 200，`success=true`、`count=1`，`data` 包含 1 条作业；[本次完整响应](response-20261211-1358.json)。认证信息未保存。
- 与下方早前响应相比，本次同一作业的 `remark` 从 `x-20001` 变为 `x-20002`，`updateTime` 从 `2026-12-11 10:46:56` 变为 `2026-12-11 13:46:40`；该差异仅反映两次样本，不说明变化原因。

- 用途：按条件查询作业列表。本次按作业名称查询。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/pageEtlJob`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:21:42（UTC+8）。HTTP 200，`success=true`，`count=1`，`data` 返回一条作业。
- 参考：[页面操作采集记录](../job-dev-1211/README.md)中的记录 34。
- 报文：[请求 JSON](request.json) | [本次完整响应 JSON](response.json)

## 请求头

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求的组织标识 |
| `authorization` | `<authorization>` | 用户提供的认证值；不记录真实凭据 |

以下示例将有效认证值放入当前终端环境变量 `DF_AUTHORIZATION`。执行前请按实际环境设置该变量；组织及地址按现场替换。凭据和完整命令应避免写入版本库或共享日志。

```powershell
# 读取同目录的 UTF-8 JSON 文件作为请求体。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/pageEtlJob' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

```json
{
  "index": 1,
  "size": 15,
  "searchKey": "WiNEX-住院费用_副本_202612111040",
  "key": { "shareFlag": -1 }
}
```

| 字段 | 类型 | 本次值 | 说明 |
|---|---|---|---|
| `index` | number | `1` | 请求页码；本次使用第 1 页 |
| `size` | number | `15` | 每页请求数量 |
| `searchKey` | string | `WiNEX-住院费用_副本_202612111040` | 作业名称搜索条件 |
| `key` | object | `{"shareFlag": -1}` | 附加筛选条件 |
| `key.shareFlag` | number | `-1` | 共享相关筛选值；`-1` 的准确语义尚未验证 |

字段是否必填、默认值、页码边界及名称匹配规则，本次未做参数对照测试，不能仅凭本次成功请求确定。

## 返回结果

完整响应见 [response.json](response.json)。本次 `data[0].id` 为 `542323719725056`，作业名称与请求一致；`releaseState=OFFLINE`，`remark=x-20001`。该响应的 `updateTime` 与原始采集记录不同，说明应以实际调用结果为准。

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，接口业务结果标志 |
| `errorDetail` | null | `null`，错误详情；失败结构未实测 |
| `data` | array | 作业列表，本次 1 条 |
| `count` | number | `1`；本次查询数量，是否始终表示全部匹配总数尚未跨页验证 |
| `appid`、`traceid` | null | 本次均为 `null` |
| `hostip`、`hostport` | null | 本次均为 `null` |
| `warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`；具体业务语义未验证 |

### 作业字段（`data[]`）

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id` | string | `542323719725056`，作业 ID |
| `orgId`、`orgName` | string | `490029647110144`、`2604-winex`，所属组织 ID 和名称 |
| `jobName` | string | `WiNEX-住院费用_副本_202612111040`，作业名称 |
| `topicId` | string | `331556734833213441`，主题 ID |
| `productId` | string | `2`，产品 ID |
| `sourceDatasourceId`、`sourceSchemaName` | string | `331582246938951681`、`WINDBA`，源数据源 ID 和 Schema |
| `targetDatasourceId`、`targetSchemaName` | string | `331555549422239744`、`public`，目标数据源 ID 和 Schema |
| `sourceSysId`、`sourceSysVersion` | string | `335479274865948672`、`V1.0`，源系统 ID 和版本 |
| `firmId` | string | `102914335293440`，厂商 ID |
| `releaseState` | string | `OFFLINE`，发布状态；其他枚举未验证 |
| `etlType`、`isPublished`、`isDel` | number | 均为 `0`；分别为 ETL 类型、发布及删除标记，取值定义未验证 |
| `createTime`、`updateTime` | string | `2026-12-11 10:40:51`、`2026-12-11 10:46:56`，创建和更新时间 |
| `remark` | string | `x-20001`，备注；也可能为 `null` |
| `tableNameLike`、`expectedConfigDigest` | null | 本次均为 `null`，具体用途未验证 |
| `tasks`、`executionModes`、`scheduleJobs` | array | 本次均为空数组；不能据此断定作业没有任务或调度 |
| `workCluster` | string | `1`，工作集群相关值，具体含义未验证 |
| `isAll`、`refreshMeta`、`debugTaskIds` | null | 本次均为 `null`，具体用途未验证 |
| `existFlag` | boolean | `false`，具体判断条件未验证 |
| `upgradeOperate` | null | 本次为 `null`，具体用途未验证 |
| `isReplaceTgt`、`isReplaceSrc` | number | 均为 `0`，替换目标 / 源相关标志，取值语义未验证 |
| `shareOrgIds`、`shareOrgNames` | array | 均为空数组，共享组织 ID 和名称 |
| `shared`、`editable` | boolean | `false`、`true`，共享和可编辑状态；判断规则未验证 |
| `scheduleState` | number | `0`，调度状态；枚举含义未验证 |

## 样本边界

这里只实测了一次带指定组织及完整作业名的成功请求。未测试空结果、错误认证、不同组织、分页边界、参数缺失及其他枚举；表中类型为本次 JSON 实际类型，并非完整接口契约。HTTP 200 仍需结合 `success` 判断业务结果。

## 2026-12-11 补充查询

按名称 `5X-手术麻醉执行记录_副本_202612111400`、组织 `490029692674048` 查询，HTTP 200、`success=true`、`count=1`。返回作业 ID `542372807651328`，状态 `OFFLINE`，包含一条离线 BATCH 调度；列表的空 `tasks` 不代表作业没有任务。[请求](request-20261211-current.json) | [响应](response-20261211-current.json)。
