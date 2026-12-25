# 刷新任务步骤：reloadTaskStep

## 接口与实测结果

- 用途：刷新任务步骤的表字段及相关映射。本次测试 `TableOutput` 输出步骤。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/reloadTaskStep`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:26:41（UTC+8）。HTTP 200、`success=true`；响应的步骤包含 68 个目标字段和 68 条映射。
- 本次参考已有采集记录中的“库表输出”步骤，从最新 `getTaskDetail` 响应中取出对应步骤对象作为请求体。
- [完整请求](request.json) | [完整响应](response.json) | [刷新前任务详情](before-detail-response.json) | [刷新后任务详情](after-detail-response.json)。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址和组织。请求文件是本次步骤快照；实际刷新前应重新读取并确认目标步骤。

```powershell
# 刷新请求文件中的任务步骤。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/reloadTaskStep' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

本次从 [getTaskDetail](../get-task-detail/README.md) 响应 `data.stepList` 中，以步骤 ID `542323723403266` 和 `stepType=TableOutput` 选取完整步骤对象，直接作为请求体；不包含任务详情响应的外层信封或其他步骤。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`taskId`、`jobId`、`orgId` | string | 步骤、任务、作业和组织 ID |
| `stepName`、`stepType` | string | `库表输出`、`TableOutput` |
| `operateType` | string | `merge`，输出操作类型 |
| `datasourceId`、`tableId` | string | 目标数据源 `331555549422239744`、目标表 ID `542323723378688` |
| `schemaName`、`tableName` | string | `public`、`inp_settlement` |
| `table` | object | 目标表元数据 |
| `columns` | array | 当前步骤目标字段，本次 68 项 |
| `mappings` | array | 当前步骤字段映射，本次 68 项 |
| `attributes`、`joins`、`relatedTables` | array | 本次均为空数组 |
| `locations` | string | 画布位置的 JSON 字符串 |
| 其他字段 | 多种 | 包括状态、步骤类型标志和时间等；完整字段见[请求文件](request.json)及[任务详情字段说明](../get-task-detail/README.md#步骤-datasteplist) |

上述完整步骤对象已实测可用；必填字段、最小请求体及其他步骤类型未测试。

## 响应参数

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，刷新接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | object | 刷新后的单个步骤对象，不是数组 |
| `data.id`、`data.stepType` | string | `542323723403266`、`TableOutput` |
| `data.columns` | array | 68 个目标字段对象 |
| `data.mappings` | array | 68 条字段映射 |
| `data.refreshTable` | number | `1`；请求中为 `null`，准确业务语义未验证 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

字段和映射结构与 [getTaskDetail](../get-task-detail/README.md) 的步骤嵌套对象相同。首条映射示例：源列 `INPATIENT_SETTLEMENT.SETTLEMENT_ID` 对应目标列 `inp_settlement.settlement_id`；具体对象和所有字段见 [response.json](response.json)。

## 响应与回查对比

| 检查项 | 本次观察 |
|---|---|
| 返回步骤 | 步骤 ID 不变，字段和映射分别为 68 项 |
| 返回字段对象 | 按 `columnName` 对齐，68 个字段名称一致；各字段 `id`、`createTime` 与请求不同，其余字段值一致；数组顺序也不同 |
| 返回映射 | 与请求中的 `mappings` 数组完全一致 |
| 返回步骤其他字段 | 除 `refreshTable` 从 `null` 变为 `1` 外一致 |
| 任务详情回查 | 前后 JSON 数组顺序存在差异；按对象 ID 对齐比较，任务详情内容未发现差异 |

本次返回的新字段 ID 不等于回查任务详情中已有的字段 ID。回查只覆盖 `getTaskDetail` 返回内容，不能证明接口没有其他内部副作用；也未将刷新响应再调用保存接口。

## 样本边界

2026-12-11 测试了已有任务的 `TableOutput` 步骤。2026-12-17 在新建隔离空 DF 任务上补充实测：Restish 调用须带 `<org-id>`（`df-integration reload-task-step <org-id>`）；传入新建 `TableOutput` 模板返回完整步骤对象（含 `table`、12 列和 12 个目标映射槽位），调用后立即经 `getTaskDetail` 回读确认 `stepList` 仍为 `0` 项，**证实本接口不直接持久化步骤**。
