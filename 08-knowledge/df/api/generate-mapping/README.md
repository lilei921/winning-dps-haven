# 生成字段映射：generateMapping

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/generateMapping`。
- 2026-12-11（UTC+8），以组织 `490029692674048` 下的 DF 任务 `542372812279808` 测试，HTTP 200，`success=true`。
- 本次请求及响应中的 `data` 结构相等，均有 10 个步骤和 9 条连接；本次没有观察到映射变化，不代表所有任务都不会生成新映射。
- [请求](request.json) | [响应](response.json) | [任务详情请求](task-detail-request.json) | [任务详情响应](task-detail-response.json)。

## 请求头与调用

先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 根据任务详情生成映射；本次没有将结果保存。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/generateMapping' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

请求体为任务详情对象，来自已测接口 `getTaskDetail` 的本次 `data`。其中 `id` 为任务 ID，`orgId` 为组织 ID，`stepList` 为步骤数组，`hopList` 为步骤连接数组。任务对象来自 [作业任务列表](../batch-create-schedule/tasks-after-response.json) 的第一条；为了获取此任务的当前详情，再次调用了已测的 `getTaskDetail`，该调用是本次测试的准备步骤。最小必需字段未验证。

## 返回结果

`success` 为 `true`，`errorDetail` 为 `null`，`data` 为任务对象。输出步骤 `TableOutput` 有 143 个字段；其余包括 8 个表输入步骤和 1 个合并步骤。调用前后 JSON 对象相等，只说明本次生成结果与传入内容一致；完整内容见[响应](response.json)。

## 样本边界

2026-12-11 测试了已有映射的 DF 任务。2026-12-17 在新建隔离空 DF 任务上补充实测：对从零拼装的 `TableInput → TableOutput`（12 列同名表、未配源映射）调用 `df-integration generate-mapping`（无 `orgId` query）自动完成了 12/12 精确字段映射（`sourceType="field"`、填充 `sourceStepId`/`sourceColumnName`/`targetTableId`/`targetColumnName`），随后立即经 `getTaskDetail` 回读确认 `stepList` 仍为 `0` 项，**证实本接口无持久化副作用**。
