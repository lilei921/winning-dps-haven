# 作业加入调度：createSchedule

## 更正：页面入口与回查（2026-12-11）

随后在同一环境直接实测 [batchCreateSchedule](../batch-create-schedule/README.md)，以 `BATCH` 模式成功创建该作业调度并回查到一条记录。以下是批量实测之前的历史观察，不能代表当前状态。

用户确认页面对整个作业执行“加入调度”时调用的是 `job/batchCreateSchedule`，并反馈页面操作成功。此前将 `job/createSchedule` 直接作为页面入口测试不准确；下文仅记录该直接调用的失败，不能代表用户所走的批量入口也会失败。

用户反馈成功后，使用本目录记录的环境 `172.17.1.96:8888`、组织和作业 ID 再次只读查询：作业和 9 个任务的 `scheduleState` 均为 `0`；不按名称过滤读取调度列表共 131 条，按该作业 ID 未找到匹配。见[作业](page-user-after-response.json)、[任务](tasks-user-after-response.json)、[调度列表第 1 页](schedule-unfiltered-response.json)和[第 2 页](schedule-unfiltered-page2-response.json)。当前与用户反馈不一致，原因待核对，包括页面使用的请求地址；不能据此否定用户页面结果。

本地页面源码显示批量入口接收 `executionModes`、`workCluster` 和 `jobList`；本地服务端代码显示其加载作业任务并最终调用 `createSchedule`。现场版本、用户实际请求和上述差异尚未核实，本次没有重复提交批量创建请求。

## 接口和本次结果

- `POST /dataintegration/api/v1/job/createSchedule`，JSON 请求体，实际写入调度配置。
- 实测时间：2026-12-11 约 14:50（UTC+8）；组织 `490029692674048`；作业 `5X-手术麻醉执行记录_副本_202612111400`，ID `542372807651328`。
- 本次提交 HTTP 200，但 `success=false`，错误 `10001`，详细信息包含 `Duplicate key EtlTaskTable`，涉及任务 `542372878225408`、步骤 `542372877373443`、表记录 `542372877373444` 和源表 `dbo.TH_BASIC_IO_DEF`。根因未确认。[请求](request.json) | [完整响应](response.json)
- 提交前后按作业名称查询调度列表均返回 0 条，作业列表 `scheduleState` 均为 `0`；本次未查到新调度记录。这些查询不能证明没有其他内部副作用。
- 曾因本次调用时录入认证值错误收到认证失败，修正后提交一次，得到上述业务错误；错误响应见 [response-auth-error.json](response-auth-error.json)，凭据未保存。

## 调用关系和入参

1. 以组织请求头调用 [pageEtlJob](../page-etl-job/README.md)，按作业名查到一条作业对象。[请求](page-before-request.json) | [响应](page-before-response.json)
2. 将该作业对象传给 [getTaskDetails](../get-task-details/README.md)，返回 9 条任务；将响应 `data` 数组放入作业对象的 `tasks`。[请求](tasks-before-request.json) | [响应](tasks-before-response.json)
3. 将拼装后的作业对象传给 `job/checkBatchAndStream`，返回 `data=true`；页面源码将该结果对应的默认模式设为 `['STREAMING','BATCH']`。[请求](check-mode-with-tasks-request.json) | [响应](check-mode-with-tasks-response.json)。单独使用列表对象（其 `tasks=[]`）调用该检查，返回没有有效集成任务的业务错误，见[请求](check-mode-request.json)和[响应](check-mode-response.json)。
4. `env/getDfClusterManagers` 返回当前组织的集群，其中默认集群 ID 为 `1`（采集集群），本次请求使用该集群。[响应](clusters-response.json)
5. 以拼装后的作业对象为主体，设置 `executionModes=['STREAMING','BATCH']`、`workCluster='1'` 后调用 `job/createSchedule`；本次失败，不能将此请求视为已验证成功的创建方案。

请求头为 `Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`，认证值未写入报文。主要字段如下：

| 字段 | 本次值 / 来源 |
|---|---|
| `id`、`orgId`、`jobName` | 作业 ID、组织 ID、名称；来自作业列表对象 |
| `tasks` | 9 项；来自该作业的任务查询 `data` 数组 |
| `executionModes` | `['STREAMING','BATCH']`；参照模式检查结果和页面默认设置 |
| `workCluster` | `'1'`；本次默认采集集群 ID |

## 响应和回查

响应信封包含 `success`、`errorDetail`、`data` 和其他元数据；本次 `success=false`、`data=null`，`errorDetail.code=10001`。具体错误见原始响应，HTTP 200 不代表业务成功。

| 查询 | 提交前 | 提交后 |
|---|---|---|
| 作业列表 | `scheduleState=0` | `scheduleState=0` |
| 按名称查询调度作业列表 | `count=0` | `count=0` |

证据：[提交前作业](page-before-response.json)、[提交后作业](page-after-response.json)、[提交前调度列表](schedule-before-response.json)、[提交后调度列表](schedule-after-response.json)，请求与响应保存在同目录。

本地代码的 `EtlJobServiceImpl.createSchedule` 会逐任务获取详情并校验配置，然后创建调度；现场部署版本是否一致未核实。错误中出现重复键不等于已经确认数据库存在重复记录，也不能仅凭本次结果推断失败发生在具体哪一行。未测试其他作业、单一执行模式或成功响应；未上线或运行调度。
