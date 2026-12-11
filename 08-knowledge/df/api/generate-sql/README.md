# 生成任务 SQL：generateSql

## 接口与实测结果

- 用途：根据任务配置生成 SQL 文本。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/generateSql`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:22:11（UTC+8）。HTTP 200，`success=true`，`data` 为 7,455 字符的 SQL 字符串。
- [完整请求](request.json) | [完整响应](response.json) | [提取的 SQL](generated.sql) | [请求来源：任务详情响应](detail-response.json)。
- 本次仅调用 SQL 生成接口，未执行生成的 SQL；生成成功不代表 SQL 可在任意数据库直接执行。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址和组织：

```powershell
# 根据请求中的完整任务详情生成 SQL。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/generateSql' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

本次先调用 [getTaskDetail](../get-task-detail/README.md)，将其响应的 `data` 对象原样作为请求体，不包含外层 `success`、`errorDetail` 等字段。已保存 [detail-response.json](detail-response.json) 和 [request.json](request.json) 供对照。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`jobId`、`orgId` | string | 任务 `542323724328960`、作业 `542323719725056`、组织 `490029647110144` |
| `taskName`、`taskType`、`type` | string | `inp_settlement-住院结算`、`DF`、`DF` |
| `tableId`、`tableName`、`schemaName` | string | 目标表 `542323723378688`、`inp_settlement`、`public` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源及目标数据源 ID |
| `stepList` | array | 9 个任务步骤，包含输入表、关联条件、输出字段和映射等配置 |
| `hopList` | array | 8 条步骤连接 |
| 其他字段 | 多种 | 完整任务及步骤字段见[任务详情接口](../get-task-detail/README.md)和本次请求 |

本次仅验证完整任务对象可生成 SQL；必填字段、最小请求体以及其他任务类型未测试。

## 响应参数

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，生成接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | string | 生成的 SQL 文本，7,455 字符；不是 SQL 对象或数组 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

完整 JSON 见 [response.json](response.json)，SQL 文本单独保存为 [generated.sql](generated.sql)，内容与响应 `data` 一致。

## 本次 SQL 内容

本次返回一条 `SELECT`，包括字段转换、函数调用、表连接和过滤条件：

```sql
-- 以下为本次 SQL 的结构摘录，完整语句见 generated.sql。
select
    cast(INPATIENT_SETTLEMENT.SETTLEMENT_ID as STRING) `settlement_id`,
    ...
from `INPATIENT_SETTLEMENT` `INPATIENT_SETTLEMENT`
inner join `INPATIENT_ENCOUNTER` `INPATIENT_ENCOUNTER`
    on INPATIENT_SETTLEMENT.ENCOUNTER_ID = INPATIENT_ENCOUNTER.ENCOUNTER_ID
    and INPATIENT_SETTLEMENT.HOSPITAL_SOID = INPATIENT_ENCOUNTER.HOSPITAL_SOID
where INPATIENT_SETTLEMENT.MODIFIED_AT between ${lowerbound} and ${upperbound}
```

其中 `...` 仅表示文档中省略的字段，并非可执行 SQL。完整 SQL 含 `valueMapping`、`basedataorganization` 等函数，以及 `${lowerbound}`、`${upperbound}` 占位符。它们的执行环境、函数注册和参数替换在本次调用中未验证；不要将生成结果成功等同于运行成功。

## 样本边界

本次只对一个 DF 任务和完整任务详情进行生成；未测试其他任务类型、无效配置、缺失字段及错误认证。SQL 未执行，也未验证目标引擎方言、参数值和数据结果。HTTP 200 仍需结合 `success` 和 `errorDetail` 判断。
