# 保存 DF 任务：saveTaskDf

## 接口与实测结果

- 用途：保存 DF 任务及其步骤、步骤连接和相关配置。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/saveTaskDf`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:54（UTC+8）。HTTP 200、`success=true`，响应 `data` 为任务对象，包含 9 个步骤和 8 条步骤连接。
- **这是实际写入接口。** 本次先重新读取任务详情，将返回的 `data` 原样作为请求体，没有主动修改业务字段。保存后仍发生更新时间及列元数据 ID 等变化，详见下方回查结果。
- [完整请求](request.json) | [完整响应](response.json)。页面采集记录 60 的请求和响应均被截断；本次文件保留完整 JSON。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

以下命令会实际保存任务。在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按现场替换地址和组织。示例文件是本次快照，实际操作前应重新读取并确认当前任务详情。

```powershell
# 保存当前目录中已确认的完整任务详情。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/saveTaskDf' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

本次请求体是 [getTaskDetail](../get-task-detail/README.md) 返回的 `data` 对象本身，不包含外层 `success`、`errorDetail` 等信封字段。已对照验证，[保存前详情响应](before-detail-response.json)的 `data` 与 [实际请求](request.json)完全一致。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`jobId`、`orgId` | string | 任务 `542323724328960`、作业 `542323719725056`、组织 `490029647110144` |
| `taskName`、`taskType`、`type` | string | `inp_settlement-住院结算`、`DF`、`DF` |
| `tableId`、`tableName`、`schemaName` | string | 目标表 `542323723378688`、`inp_settlement`、`public` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源及目标数据源 ID |
| `stepList` | array | 完整步骤配置，本次 9 个步骤，包括表输入、表合并和表输出 |
| `stepList[].columns` | array | 各步骤字段列表，本次合计 352 个字段对象 |
| `stepList[].joins` | array | 步骤关联条件；本次合并步骤有 2 条 |
| `stepList[].mappings` | array | 字段映射；本次输出步骤有 68 条 |
| `hopList` | array | 步骤之间的连接，本次 8 条 |
| 其他任务及步骤字段 | 多种 | 详见 [getTaskDetail 字段说明](../get-task-detail/README.md)和完整请求 |

上述字段来自一个完整 DF 任务样本，并不表示可以省略未列出的字段。最小必填字段、部分步骤或空列表的保存行为均未测试。

## 响应参数

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，业务成功标志 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | object | 保存后的任务对象，包含 `stepList`、`hopList` 等，结构见[任务详情文档](../get-task-detail/README.md) |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

本次保存响应的 `data` 与随后重新调用 `getTaskDetail` 返回的 `data` 完全一致。完整响应约 307,804 字节，见 [response.json](response.json)。

## 保存后回查

证据：[保存前详情](before-detail-response.json) | [保存后详情](after-detail-response.json)。比较步骤时按步骤 ID 对齐，字段时按所属步骤和 `columnName` 对齐；响应数组顺序不作为唯一判断依据。

| 检查项 | 本次观察 |
|---|---|
| 任务 `updateTime` | 从 `2026-12-11 11:18:26` 变为 `2026-12-11 13:54:00`；任务对象其他顶层字段一致 |
| 步骤和连接 | 均为 9 个步骤、8 条连接；步骤 ID 集合一致，按连接 ID 对齐后连接对象一致 |
| 步骤及表更新时间 | 各步骤 `updateTime` 发生变化；8 个带 `table` 对象的步骤中，表 `updateTime` 发生变化 |
| 步骤字段 | 352 个字段的名称及数量按步骤对应一致；每个字段的 `id` 和 `createTime` 发生变化，其余字段值一致 |
| 输出字段映射 | 68 条映射 ID 一致；每条的 `updateTime` 变化，其余字段值一致 |

本次观察表明，即使原样提交，也会产生持久化变化，尤其不能假定步骤字段的 ID 保持不变。上述回查不覆盖所有内部副作用，也不能推断每次保存都必然如此。

## 样本边界

2026-12-11 测试了已有 DF 任务的原值保存。2026-12-17 在隔离测试作业（`test_restish_b2_e2_20261217`，测后已彻底删除）上补充实测从零拼装 `TableInput → TableOutput`（`whereString="1 = 0"`、`operateType="merge"`、12/12 映射）：调用 `df-integration save-task-df <org-id>` 保存成功，经 `getTaskDetail` 回读确认 2 个步骤、1 条连线、12 列与 12 映射及 `whereString="1 = 0"` 均完整持久化，且 `generateSql` 生成带 `where 1 = 0` 的有效 Flink SQL；提交 `testDfTask` 成功创建运行实例（因该时刻 `default` 工作组未消费保持 `SUBMITTED_SUCCESS`，经 `stopTask` 安全停止）。
