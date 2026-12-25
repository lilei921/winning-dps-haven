# Task · 集成任务研发

## 对象与类型

Task 关联 Job，承载具体加工或执行实现。`TaskDetail` 是公共对象；`taskType`、`type`、`Job.etlType`、执行模式和 `Step.stepType` 按各自原生语义处理，不机械互换。

| taskType | 配置方向 | 当前能力 |
| --- | --- | --- |
| DF | `TaskDfDto`，`stepList`、`hopList`；见 [Step](step.md) | 已有任务保存与调试；已实测经 `saveJob(operateType=ADD)` 初始化 → `createStepTemplate` → 从零拼 `TableInput → TableOutput`（异名表、`whereString="1 = 0"`）保存回读、`generateSql`、`previewExecute/preview` 及 `testDfTask` 跑通 `SUCCESS` 终态与 `readLog`（真实业务写数验数仍按独立数据预期验收） |
| SQL | `TaskSqlDto`，`taskSql` | 已验证创建及常量 SQL 调试；表单枚举已核实 |
| SHELL | `TaskShellDto` + `taskDetail` | 已验证创建、二次保存写入 `taskDetail`、提交及停止；首次 `ADD` 会重置 `taskDetail` 为默认注释须二次保存；成功运行未确认 |
| REMOTESHELL | 远程 Shell（SSH 数据源） | 前端表单核实勾选远程 Shell 并经 `sourceDatasourceId` 绑定 SSH 连接；独立创建与运行待实测 |
| DATAX | `TaskDataxDto`，`taskDatax` | 已验证创建及表单字段；成功运行未确认 |
| PROCEDURE | `TaskProcedureDto` + `taskDetail` | 已验证创建且顶层 `taskDetail` 脚本可在前端回显；成功运行未确认 |
| EnteringLake | 一键入湖（`etlType=1`） | 已实测经 `saveJob(operateType="ADD")` 随一键入湖作业新建并经 `getTaskDetail` 回读（初始 `stepList=[]`）；入湖写数运行待实测 |
| MovingInventory | 整库同步（`etlType=2`） | 已实测经 `saveJob(operateType="ADD")` 随整库同步作业新建并经 `getTaskDetail` 回读（初始 `stepList=[]`）；整库写数运行待实测 |
| HTTP | HTTP 调用 | 创建规则未确认 |

普通作业（`etlType=0`）表单兼容的 `taskType` 为 `DF`、`SHELL`、`REMOTESHELL`、`SQL`、`DATAX`、`PROCEDURE`。公共属性按实际契约使用 `jobId`、`orgId`、`taskName`、`type`、`taskType`、目标表、数据源、产品、主题、工作组等，见 [属性绑定](attribute-binding.md)。`operateType` 的 `NONE`/`ADD`/`EDIT`/`DELETE` 不是独立通用 CRUD 协议。

## 研发方法

多步端到端流程（含完整命令、最小请求 JSON 与写前检查点）直接按对应 SOP 执行：
- **查看画布与下钻溯源**：[workflows/inspect-canvas.md](workflows/inspect-canvas.md)
- **新建与修改 DF Task（含 `TableInput → TableOutput` / `SqlInput` / `TableJoin` / `ExecuteScript` / `NlpInput`）**：[workflows/df-task.md](workflows/df-task.md)
- **新建与修改 SQL / Shell / RemoteShell / DataX / Procedure Task**：[workflows/sql-and-script-task.md](workflows/sql-and-script-task.md)
- **标签作业 SQL 查看、分析、保存与版本回溯（`tag-sql`，契约核对，待真机实测）**：[workflows/tag-sql.md](workflows/tag-sql.md)
- **单任务调试运行、数据预览、基线关联实例与日志验收**：[workflows/debug-and-verify.md](workflows/debug-and-verify.md)
- **历史运行监控与报错日志排查**：[workflows/monitor-and-logs.md](workflows/monitor-and-logs.md)

### 特殊类型与低频边界说明

- **已有任务详情基线**：均经 `get-task-details` 取单条摘要再调 `get-task-detail` 取完整 `data`（切勿传调度外层对象或调度任务 ID）；复制与删除任务分别用 `copy-task`、`delete-task`（见 `df-api-service/references/task.md`）。
- **EnteringLake / MovingInventory**：随 `etlType=1/2` 作业在 `save-job` 的 `tasks` 中以 `operateType="ADD"` 初始化（见 [workflows/create-job.md](workflows/create-job.md)）；新建后 `get-task-detail` 初始返回 `stepList=[]`，一键入湖可配合 `lakeMetadata` 对应命令（`summary`、`tables`、`refresh`）核查元数据准备状态。
- **标签 SQL（`tag-sql`）边界**：`tag-sql` 控制器 6 个操作仅适用于特定标签作业（`tagJob` 体系）的 `ExecuteScript` 步骤；普通 `etlType=0`（即使含持久化 `ExecuteScript` 步骤）与 `etlType=3` ODR 作业实测均返回业务不存在错误，勿混用于常规 DF 任务编辑。
- **HTTP 任务**：仍按当前实际需要和可信产品契约开展，不预设统一创建或测试接口。

依据：集成 OpenAPI 3.2.1 `TaskDetail` 及各类型 DTO、集成前端表单源码、Haven `08-knowledge/df/api` 的任务查询、保存、模板、刷新、映射、测试、`lake-metadata-*`、`tag-sql` 与 `e2e-verify-session` 证据（含 2026-12-17～18 实测）；仅用于维护追溯。
