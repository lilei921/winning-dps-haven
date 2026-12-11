# 生成步骤模板：createStepTemplate

## 接口与实测结果

- 用途：根据任务对象获取可用的步骤模板及其初始配置。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/createStepTemplate`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:29:31（UTC+8）。HTTP 200、`success=true`，`data` 为 15 个步骤模板组成的数组。
- [完整请求](request.json) | [完整响应](response.json) | [调用前任务详情](before-detail-response.json) | [调用后任务详情](after-detail-response.json)。
- 回查的任务详情原始数组顺序有变化；对带唯一 ID 的对象数组按 ID 对齐后，调用前后内容一致。该回查不能证明接口没有其他内部副作用。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址和组织：

```powershell
# 根据单条任务对象获取步骤模板。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/createStepTemplate' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

本次请求体直接使用 [getTaskDetails](../get-task-details/README.md) 响应的 `data[0]` 完整任务对象，不包含列表和外层响应信封。完整字段及值见 [request.json](request.json)，字段释义见任务列表文档。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`jobId`、`orgId` | string | 任务 `542323724328960`、作业 `542323719725056`、组织 `490029647110144` |
| `taskName`、`taskType`、`type` | string | `inp_settlement-住院结算`、`DF`、`DF` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源数据源 `331582246938951681`、目标数据源 `331555549422239744` |
| `sourceSchemaName`、`schemaName` | string | 源 Schema `WINDBA`、目标 Schema `public` |
| `tableId`、`tableName` | string | 目标表 `542323723378688`、`inp_settlement` |
| 其他字段 | 多种 | 完整任务对象还含状态、时间、调度等字段，见实际请求 |

本次仅验证完整任务对象可用，字段是否必填、最小请求体及其他任务类型未测试。

## 返回结果

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | array | 15 个步骤模板对象 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

### 本次返回的模板

| `stepName` | `stepType` |
|---|---|
| 库表输入 | `TableInput` |
| 库表输出 | `TableOutput` |
| 库表合并 | `TableJoin` |
| 消息源 | `Messages` |
| 脚本输入 | `SqlInput` |
| kafka输入 | `KafaInputs` |
| Es输出 | `EsOutput` |
| 执行脚本 | `ExecuteScript` |
| 库表迁移 | `TableMigrate` |
| 一键入湖 | `EnteringLake` |
| NLP输入 | `NlpInput` |
| 整库同步 | `MovingInventory` |
| Flink表注册 | `FlinkRegister` |
| Flink脚本 | `FlinkScript` |
| FlinkSQL | `FlinkSql` |

`KafaInputs` 为本次接口实际返回的拼写。模板数量和种类是否随任务或环境变化未验证。

### 模板字段 `data[]`

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id` | null | 15 个模板均为 `null`；不能据此推断持久化行为 |
| `orgId`、`jobId`、`taskId` | string | 所属组织、作业和任务 ID |
| `stepName`、`stepType` | string | 模板名称和类型，见上表 |
| `sourceType` | string | 本次返回字符串 `"1"` 或 `"0"`；枚举含义未验证 |
| `operateType`、`catalogType`、`boundType` | string / null | 部分模板有初始值；输出模板 `operateType=merge` |
| `datasourceId`、`tableId`、`schemaName`、`tableName`、`tableAlias` | string / null | 数据源及表相关初始配置，因模板类型而异 |
| `sourceNodeType` | string / null | 本次 `KafaInputs` 为 `xml`，其他模板为 `null` |
| `isAll`、`isMain` | number / null | 部分模板为 `0`，其余为 `null`；语义未验证 |
| `isDel`、`refreshTable` | number | 删除及刷新相关标志；本次 `isDel` 均为 `0`，`refreshTable` 为 `0` 或 `1` |
| `attributes`、`joins`、`mappings`、`relatedTables`、`columns` | array | 各步骤配置数组；本次输出模板 `mappings` 和 `columns` 各有 68 项，其余模板这些数组为空 |
| `table` | object / null | 本次输出模板包含目标表元数据，其余模板为 `null` |
| `stepAttributeMap` | object | 本次均为空对象 |
| `tableInput`、`sqlInput`、`tableJoin`、`tableOutput`、`kafkaInput`、`flinkRegister`、`nlpInput`、`flinkScript` | boolean | 步骤类型相关标志 |
| 其他字段 | null | 本次如 `stepCode`、`logicTableName`、`whereString`、`sqlScript`、`locations`、`createTime`、`updateTime` 等均为 `null`；完整字段见响应 |

本次 `TableOutput` 模板包含目标表 `public.inp_settlement`、68 个字段和 68 条映射；不能将它理解为所有模板都为空白配置。字段与映射对象可参考 [reloadTaskStep](../reload-task-step/README.md) 和完整响应。

## 样本边界

仅测试一个 DF 任务的单条完整任务对象，未测试其他任务类型、缺失字段、无效任务或错误认证；没有将模板提交保存，也没有测试模板新增步骤的后续操作。HTTP 200 仍需结合 `success` 和 `errorDetail` 判断。
