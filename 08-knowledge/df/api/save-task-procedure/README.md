# 保存 Procedure 任务：saveTaskProcedure

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/saveTaskProcedure?orgId=490029692674048`。
- 2026-12-11（UTC+8），在测试副本作业 `542391252549632` 内尝试新增任务，HTTP 200，`success=false`，错误码 `10001`、提示内部错误。
- 保存后调用 `getTaskDetails`，回查副本的任务列表为空；不能据此证明没有其他内部副作用。此样本不能证明接口无法保存有效的 Procedure 任务。[请求](request.json) | [响应](response.json) | [保存后任务查询](after-response.json)。

## 请求与调用

请求体中的 `jobId` 为测试副本 ID，`orgId` 为组织 ID，`operateType=ADD`，`taskType`、任务名称及类型特有配置见 [request.json](request.json)。该请求以已有数据源 ID 为基础拼装，未证明字段完整或取值有效。

先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 在测试作业中提交 Procedure 任务；此操作会写入数据。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/saveTaskProcedure?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 返回与边界

本次 `errorDetail.code=10001`，`data=null`；详细错误及原始字段以 [response.json](response.json) 为准。错误原因尚未核实，无法区分请求字段缺失、环境配置或其他服务错误；原始样本未验证成功保存，补充测试见下节；未验证编辑及其他参数组合。HTTP 200 不能单独作为业务成功的依据。

## 补全目标表后重新测试

新建隔离作业 `542394297061376` 后，基于原失败请求将 `jobId` 替换为该作业，并补充 `tableName=surg_exec_record`；沿用目标数据源 `331555549422239744` 和 Schema `public`。HTTP 200、`success=true`，返回任务 ID `542394485657600`。 [补全请求](request-with-table.json) | [成功响应](response-with-table.json)。

本地源码的 `saveTaskChildren → saveTask → upsertTaskTable` 在新建时使用 `targetDatasourceId`、`schemaName`、`tableName` 读取目标表元数据；原失败请求缺少 `tableName`。补表名后成功支持它是关键缺口，但本次同时更换了作业 ID，服务端原始堆栈不可见，不能仅凭本次对照断言四次原错误的唯一根因。成功返回对象不等于任务运行成功。

四条新建任务可在[隔离作业任务列表回查](../copy-job/task-test-tasklist-response.json)中核对，查询请求见[此处](../copy-job/task-test-tasklist-request.json)。

在同一隔离作业中又用该成功请求做无表名对照：移除 `tableName`，并为避免重名给 `taskName` 加 `_无表名对照`，HTTP 200 但 `success=false`、错误码 `10001`。[对照请求](request-without-table-control.json) | [对照响应](response-without-table-control.json)。结合源码中对表元数据的读取，该结果进一步支持表名缺失与失败有关；因为任务名也不同且服务端堆栈不可见，尚不能断定原始异常的具体抛出点。

无表名对照后[再次查询任务列表](../copy-job/task-test-tasklist-after-control.json)，仍为四条任务。

## 2026-12-18 实测补充：顶层 `taskDetail` 脚本落库与页面回显

2026-12-18 在机构 `800000000000003` 下两次新建 `ai_demo_procedure_task_1`（首建 `800000000000025`、重建 `800000000000032`，目标表 `public.ae_nursing_ae_pu_inevita`），将存储过程调用语句 `CALL demo_proc();` 写入顶层 `taskDetail` 后一次保存落库成功，`getTaskDetail` 回读一致，并在 DEV 前端「设置脚本」编辑框确认正常回显。脱敏样本见 [新建请求](../e2e-verify-session/08-save-procedure-req.json) | [回读详情](../e2e-verify-session/08-save-procedure-detail-resp.json)。
