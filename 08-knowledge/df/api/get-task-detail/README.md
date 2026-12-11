# 查询任务详情：getTaskDetail

## 接口与实测结果

- 用途：查询单个任务及其步骤、连接和相关配置。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/getTaskDetail`
- 请求类型：`application/json`
- 实测时间：2026-12-11 13:51:50（UTC+8）。HTTP 200，`success=true`，`data` 为任务对象，包含 9 个步骤和 8 条步骤连接。
- [完整请求](request.json) | [完整响应](response.json)：原始响应约 307,804 字节。本次保存的是完整解析后的 JSON；参考页面采集记录 53 的响应因采集上限被截断。
- 注意接口名末尾：`getTaskDetail` 查询单个任务详情；[getTaskDetails](../get-task-details/README.md) 查询作业下的任务列表。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按现场替换地址和组织：

```powershell
# 以任务列表中的单条任务对象查询详情。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/getTaskDetail' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

请求体直接使用 [getTaskDetails](../get-task-details/README.md) 响应 `data` 数组中的单条任务对象，本次使用 `data[0]`，未添加页面树节点字段。完整字段和值见 [request.json](request.json)，字段释义见任务列表文档。

| 字段 | 类型 | 本次值 / 说明 |
|---|---|---|
| `id` | string | `542323724328960`，任务 ID |
| `jobId` | string | `542323719725056`，所属作业 ID |
| `orgId` | string | `490029647110144`，组织 ID |
| `taskName` | string | `inp_settlement-住院结算` |
| `tableId`、`tableName`、`schemaName` | string | 目标表 ID `542323723378688`、表名 `inp_settlement`、Schema `public` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源和目标数据源 ID |
| `taskType`、`type` | string | 均为 `DF` |
| 其他字段 | 多种 | 请求中还包括状态、时间、调度及其他任务字段，详见完整请求 |

成功仅证明此完整对象可用；最小请求体、必填字段和缺失字段行为未测试。

## 从调度任务查询（样本）

同一接口也可用调度任务内嵌的任务对象作为请求体：先调用 [schedule/getScheduleJob](../get-schedule-job/README.md)，取其响应 `data.scheduleTasks[0].task` 对象，原样作为本接口请求体。2026-12-11 在组织 `490029692674048` 实测 HTTP 200、`success=true`，返回集成任务对象，含 2 条步骤。

| 数据 | 本次值 |
|---|---|
| `scheduleTasks[0].id` | `542387323211776`，调度任务 ID |
| `scheduleTasks[0].scheduleJobId` | `542387322699776`，调度作业 ID |
| `scheduleTasks[0].taskId`、`task.id` | `542372910428160`，关联集成任务 ID，两者一致 |
| 响应 `data.id` | `542372910428160`，说明返回的是集成任务详情，而非调度任务对象 |

[本次请求](request-from-schedule-task.json) | [完整响应](response-from-schedule-task.json)，请求头与其他实测相同。本次仅以一个调度任务内嵌的完整 `task` 对象查询；未验证直接传调度任务对象、仅传 `taskId`、其他任务类型或失败场景。调度任务 `id` 与集成任务 `taskId` 不同。

## 响应结构

### 顶层和任务对象

| 字段 | 类型（本次） | 说明 |
|---|---|---|
| `success` | boolean | `true`，业务成功标志 |
| `errorDetail` | null | 本次为 `null`，失败结构未测试 |
| `data` | object | 单条任务详情，不是数组 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体语义未验证 |

`data` 除包含任务 ID、名称、目标表、状态等任务基本字段外，还包括 `stepList` 和 `hopList`。基本字段说明见 [getTaskDetails 响应字段](../get-task-details/README.md#任务字段data)。本次详情中的 `sourceSchemaName` 为 `null`，而作为请求来源的任务列表中为 `WINDBA`；调用方应以各接口的实际响应为准。

| 字段 | 类型 | 本次值 / 说明 |
|---|---|---|
| `data.id`、`data.jobId`、`data.orgId` | string | 任务 ID、作业 ID、组织 ID |
| `data.taskDetail` | null | 本次为 `null`，实际步骤配置位于下述列表 |
| `data.stepList` | array | 9 个步骤对象 |
| `data.hopList` | array | 8 条步骤连接对象 |

### 步骤 `data.stepList[]`

| 字段 | 类型（本次） | 说明 |
|---|---|---|
| `id`、`orgId`、`jobId`、`taskId` | string | 步骤及所属组织、作业、任务 ID |
| `stepName`、`stepType` | string | 步骤名称和类型，本例含 `TableInput`、`TableJoin`、`TableOutput` |
| `datasourceId`、`tableId`、`schemaName`、`tableName` | string / null | 关联数据源和表的信息，具体值随步骤类型变化 |
| `logicTableName`、`tableAlias`、`dictColumn` | string / null | 逻辑表名、表别名、字典列 |
| `operateType`、`whereString` | string / null | 操作类型、过滤条件；输出步骤 `operateType=merge` |
| `isAll`、`isMain`、`isDel` | number | 本次为 0 或 1；具体枚举规则未验证 |
| `lookup` | string | 本次为字符串 `"false"`，并非 JSON boolean |
| `clusterId`、`locations` | string / null | 集群相关值和画布位置；`locations` 本次是 JSON 文本字符串 |
| `attributes`、`joins`、`mappings`、`relatedTables`、`columns` | array | 属性、关联条件、字段映射、关联表及列；内容依步骤类型而异 |
| `table` | object / null | 步骤关联表元数据；合并步骤本次为 `null` |
| `stepAttributeMap` | object | 步骤属性映射，本次为空对象 |
| `tableInput`、`sqlInput`、`tableJoin`、`tableOutput`、`kafkaInput`、`flinkRegister`、`nlpInput`、`flinkScript` | boolean | 步骤类型相关标志 |
| `createTime`、`updateTime`、`remark` | string / null | 创建时间、更新时间及备注 |
| 其他字段 | string / null | 包括 `stepCode`、`sourceType`、`catalogType`、`boundType`、`nestedSql`、`eventTime`、`sqlScript` 等；完整字段见响应，具体用途未逐一验证 |

本次 9 个步骤：7 个 `TableInput`、1 个 `TableJoin`、1 个 `TableOutput`。主输入 `INPATIENT_SETTLEMENT` 包含 79 个 `columns`；输出步骤 `库表输出` 包含 68 个 `columns` 和 68 条 `mappings`；合并步骤包含 2 条 `joins`。

#### 嵌套对象示例字段

| 路径 | 主要字段及本次示例 |
|---|---|
| `stepList[].table` | `id`、`stepId`、`tableGroup`、`tableType`、`tableName`、`schemaName`、`datasourceId`；首个输入表为 `WINDBA.INPATIENT_ENCOUNTER` |
| `stepList[].columns[]` | `columnName`、`columnAlias`、`columnType`、`columnPrecision`、`columnScale`、`isPrimarykey`、`notNull`、`position`；首个输入列为 `ENCOUNTER_ID`、`NUMERIC(19,0)` |
| `stepList[].joins[]` | `joinType`、`conditionRelation`、`leftStepId`、`leftColumnName`、`rightStepId`、`rightColumnName`、`orderNo`；本例包含 `innerjoin` 和 `=` 条件 |
| `stepList[].mappings[]` | `sourceStepId`、`sourceColumnName`、`targetTableId`、`targetColumnName`、源与目标类型及精度；首条从 `SETTLEMENT_ID` 映射至 `settlement_id` |

### 步骤连接 `data.hopList[]`

每项含 `id`、`orgId`、`jobId`、`taskId`、`fromStepId`、`toStepId` 和 `createTime`。其中 `fromStepId`、`toStepId` 对应 `stepList[].id`，分别表示连接的起点和终点步骤。

## 样本边界

本次仅测试指定组织下的一个 DF 任务及完整任务对象请求，未测试其他任务类型、任务不存在、权限失败或必填字段。字段类型和数量为本次实际响应，不代表所有任务均相同。HTTP 200 仍需结合 `success` 判断业务结果。
