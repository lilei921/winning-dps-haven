# DataFactory API 调用说明

本文记录已梳理接口的调用顺序和数据传递关系，具体参数、调用示例及实测报文见各接口文档。

## 作业及任务查询

```text
pageEtlJob：查询作业列表
    ↓ 选择响应 data 数组中的一条作业对象
getTaskDetails：查询该作业下的任务列表
    ↓ 将任务响应 data 数组放入作业对象的 tasks
saveJob：保存作业及任务
```

1. 调用 [job/pageEtlJob](page-etl-job/README.md)，从响应的 `data` 数组中选择目标作业对象。`data` 是数组，传递给下一个接口的是其中的单条对象，例如 `data[0]`，而非整个数组或完整响应信封。
2. 调用 [task/getTaskDetails](get-task-details/README.md)，请求体以这条作业对象的数据结构为基础。请求中的 `id` 是作业 ID，`orgId` 是作业所属组织 ID；响应的 `data` 是该作业下的任务数组。

本次样本中，作业 ID 为 `542323719725056`，组织 ID 为 `490029647110144`，任务查询成功返回 6 条记录。可对照 [作业列表响应](page-etl-job/response.json) 和 [任务列表实际请求](get-task-details/request.json)。

页面采集的任务查询请求在作业对象基础上还包含 `keyId`、`hasChild`、`parentIndex`、`children`、`_X_ROW_CHILD` 等树节点字段。2026-12-11 约 14:21 对该作业另一次实测，将 `pageEtlJob` 的单条响应对象原样作为请求体、未附加这些树节点字段，也成功返回 6 条任务，见[请求和响应](get-task-details/README.md#直接使用作业查询结果)。仅传 `id` 或仅传 `id`、`orgId` 的两次实测均返回业务失败；具体原因及最小必需字段仍待验证，上述结论仅适用于本次样本。

将 `getTaskDetails` 返回的单条任务对象直接作为同一接口的请求体，实测返回 `success=false`，详情见[任务对象入参测试](get-task-details/README.md#以单条任务对象作为请求体)。

查询单个任务详情时，将 `getTaskDetails` 响应 `data` 数组中的单条任务对象传给 [task/getTaskDetail](get-task-detail/README.md)（接口名末尾没有 `s`）。该组合已实测成功，返回任务步骤和连接信息。

保存 DF 任务时，将 `getTaskDetail` 返回的 `data` 对象作为 [task/saveTaskDf](save-task-df/README.md) 的请求体。该接口实际写入任务；本次原样保存成功，但回查发现更新时间及步骤字段 ID 等发生变化。

测试任务时，也可将 `getTaskDetail` 返回的 `data` 对象传给 [task/testTask](test-task/README.md)。该接口实际提交测试运行；本次提交成功，任务实例最终为 `FAILURE`，需另查运行状态和日志。

查询运行实例时，将 `getTaskDetail` 返回的 `data` 对象传给 [task/getTaskLogs](get-task-logs/README.md)，从响应的实例数组查看 `state` 和实例 ID；日志正文需另行读取。

读取日志正文时，将 `getTaskLogs` 返回的实例 `id` 作为 [log/readLog](read-log/README.md) 的 `taskInstanceId`，并使用 `skipLineNum` 和 `limit` 分页；本次实测下一偏移为当前偏移加返回的 `lineNum`。

查询任务作用域的 ETL 参数时，可调用 [basic/getEtlParameters](get-etl-parameters/README.md)，传入组织、作业、任务 ID 及 `paramScope=TASK`。本次样本返回空数组，非空参数结构尚未验证。

生成任务 SQL 时，将 `getTaskDetail` 返回的 `data` 对象传给 [task/generateSql](generate-sql/README.md)；响应的 `data` 是 SQL 字符串，生成成功不代表已执行。

查询表字段时，可调用 [basic/getColumns](get-columns/README.md)，传入数据源 ID、Schema 和表名，返回字段元数据数组。

3. 调用 [job/saveJob](save-job/README.md) 时，将 `pageEtlJob` 的单条作业对象作为请求主体，并将 `getTaskDetails` 响应的 `data` 任务数组赋给 `tasks`。该接口会实际写入；应先读取并确认当前数据。本次以当前值拼装的完整请求已实测成功，保存后更新时间发生变化。

## 接口资料

| 接口 | 文档 | 用途 |
|---|---|---|
| `job/pageEtlJob` | [分页查询作业](page-etl-job/README.md) | 按条件查询作业列表 |
| `task/getTaskDetails` | [查询作业下的任务](get-task-details/README.md) | 根据作业对象查询任务列表 |
| `task/getTaskDetail` | [查询任务详情](get-task-detail/README.md) | 根据单条任务对象查询任务及步骤配置 |
| `task/saveTaskDf` | [保存 DF 任务](save-task-df/README.md) | 保存任务详情及步骤配置 |
| `task/testTask` | [提交任务测试](test-task/README.md) | 提交测试并结合任务实例状态确认结果 |
| `task/getTaskLogs` | [查询任务运行记录](get-task-logs/README.md) | 查询实例、运行状态及运行参数 |
| `log/readLog` | [读取任务运行日志](read-log/README.md) | 根据任务实例 ID 分段读取日志正文 |
| `basic/getEtlParameters` | [查询 ETL 参数](get-etl-parameters/README.md) | 按作用域和关联对象查询参数 |
| `task/generateSql` | [生成任务 SQL](generate-sql/README.md) | 根据任务详情生成 SQL 文本 |
| `basic/getColumns` | [查询表字段](get-columns/README.md) | 根据数据源、Schema 和表名查询字段元数据 |
| `job/saveJob` | [保存作业](save-job/README.md) | 保存作业对象及其 `tasks` 任务数组 |
| 页面调用采集 | [WiNEX 住院费用作业 API 调用记录](job-dev-1211/README.md) | 页面操作期间的原始调用与报文 |
