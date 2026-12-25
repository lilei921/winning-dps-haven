# 保存作业：saveJob

## 接口与实测结果

- 用途：保存作业及请求中携带的任务数据。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/saveJob`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:46（UTC+8）。HTTP 200，`success=true`，响应 `data` 为作业对象，包含 6 条任务。
- **这是实际写入接口。** 本次先读取当前作业和任务，以读取到的值拼装请求，没有主动更改业务字段。保存后 `updateTime` 从 `2026-12-11 13:27:55` 变为 `2026-12-11 13:46:40`。
- 完整报文：[实际请求](request.json) | [实际响应](response.json)。参考页面采集记录：原始调用记录 41（未随仓库保存）。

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

2026-12-11 样本验证了指定组织、一个已有作业和完整 6 项任务的原值保存。2026-12-15 补充验证了从零新建普通作业（`etlType=0`）、初始化 DF 任务及缺失必填项边界；2026-12-17 补充验证了一键入湖（`etlType=1`）、整库同步（`etlType=2`）与 ODR（`etlType=3`）从零新建与回读（均见下文）。未测试部分已有任务更新、并发修改或错误认证场景。HTTP 200 仍需结合 `success`、`errorDetail` 和回查判断。

## 2026-12-15 补充实测：从零新建普通作业与初始化 DF 任务

使用官方 Restish v2.3.0（`df-api-service`）在 `172.17.1.96:8888` 机构 `490029647110144` 上，以隔离测试作业名（`test_restish_probe_20261215_*`，不执行 SQL、不建调度）完成 4 组实测，测试后均经 `deleteJob` 删除并经 `pageEtlJob` 回查确认剩余 `0` 条：

| 场景 | 请求特征 | 实测结果 | 样本文件 |
|---|---|---|---|
| **A. 空任务从零新建** | 省略 `id`；填 `jobName`、`orgId`、`topicId="0"`、`productId="2"`、`etlType=0`、源/目标数据源及 Schema、`firmId`、`sourceSysId`、`sourceSysVersion`、`tasks: []` | `success=true`，服务端自动生成新作业 `id`（`"543824434847744"`），字段落库与回读一致 | [请求](request-create-empty-tasks.json) \| [响应](response-create-empty-tasks.json) |
| **B. 一步新建作业 + DF 任务** | 同上，且 `tasks` 含 1 项 `{id: null, operateType: "ADD", taskType: "DF", taskName, tableName, schemaName, sourceDatasourceId, targetDatasourceId}` | `success=true`，一次性生成作业 `id`（`"543824439640064"`）和持久化 DF 任务 `id`（`"543824440623104"`，`taskType="DF"`、`type="DF"`）；随后对该任务调 `getTaskDetails` → `getTaskDetail` 返回空图（`stepList=[]`、`hopList=[]`），调 `createStepTemplate` 直接返回 15 种原生步骤模板 | [请求](request-create-with-df-task.json) \| [响应](response-create-with-df-task.json) |
| **C. 空作业追加 DF 任务** | 读取场景 A 新建的空作业对象，在 `tasks` 填入 1 项 `operateType="ADD"` 的 `DF` 任务再调 `saveJob` | `success=true`，成功持久化追加 1 条 DF 任务 | — |
| **D. 缺失必填字段对照** | 同场景 A 但省略 `topicId` | `success=false`，返回 `10001`，底层报 `ERROR: null value in column "topic_id" violates not-null constraint`，印证 `etl_job` 非空列为后端硬必填 | [请求](request-create-no-topic.json) \| [响应](response-create-no-topic.json) |

注：前端集成页面表单（`etlType=0`）强校验至少选择 1 个任务，但后端 `saveJob` 接口允许 `tasks: []` 先建空作业壳。

## 2026-12-17 补充实测：从零新建一键入湖（`etlType=1`）、整库同步（`etlType=2`）与 ODR（`etlType=3`）

使用官方 Restish v2.3.0 在机构 `490029647110144` 上隔离实测（测后均已 `deleteJob` 删除且回查 0 残留）：

| 类型 | 请求特征 | 实测结果 | 样本文件 |
|---|---|---|---|
| **一键入湖（`etlType=1`）** | 目标源为 `paimon`（`523079731211452417`），先调 `checkBigDataJob` 返回 `[]`，`tasks` 含 `taskType="EnteringLake"`、`whereString="1 = 0"`、`operateType="ADD"` | `success=true`，生成作业与 `EnteringLake` 任务，回读 `getTaskDetail` 初始 `stepList=[]`；配套 `lakeMetadata/summary`、`tables`、`refresh` 均实测通过 | [请求](request-create-etl1-lake.json) \| [响应](response-create-etl1-lake.json) |
| **整库同步（`etlType=2`）** | 先调 `checkBigDataJob` 返回 `[]`，`tasks` 含 `taskType="MovingInventory"`、`whereString="1 = 0"`、`operateType="ADD"` | `success=true`，生成作业与 `MovingInventory` 任务，回读 `getTaskDetail` 初始 `stepList=[]` | [请求](request-create-etl2-fullsync.json) \| [响应](response-create-etl2-fullsync.json) |
| **ODR（`etlType=3`）** | `productId="3"`（ODR），`tasks` 含 `taskType="DF"`、`operateType="ADD"` | `success=true`，生成作业与 `DF` 任务，回读 `getTaskDetail` 初始 `stepList=[]` | [请求](request-create-etl3-odr.json) \| [响应](response-create-etl3-odr.json) |

