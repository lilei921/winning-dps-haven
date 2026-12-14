# Task · 集成任务研发

## 对象与类型

Task 关联 Job，承载具体加工或执行实现。TaskDetail 是公共对象；taskType、type、Job.etlType、执行模式和 Step.stepType 按各自原生语义处理，不机械互换。

| taskType | 配置方向 | 当前能力 |
| --- | --- | --- |
| DF | TaskDfDto，stepList、hopList；见 [Step](step.md) | 已有任务保存、调试；新建初始化未确认 |
| SQL | TaskSqlDto，taskSql | 已验证创建及常量 SQL 调试 |
| SHELL | TaskShellDto | 已验证创建、提交及停止；成功运行未确认 |
| DATAX | TaskDataxDto | 已验证创建；成功运行未确认 |
| PROCEDURE | TaskProcedureDto | 已验证创建；成功运行未确认 |
| REMOTESHELL | 远程 Shell | 集成 Task 创建规则未确认 |
| EnteringLake | 入湖 | 创建规则未确认 |
| MovingInventory | 迁移相关 | 具体 Task 语义及创建规则未确认 |
| HTTP | HTTP 调用 | 创建规则未确认 |

上述枚举来自 TaskDetail，不代表每种 Job 均支持。公共属性按实际契约使用 jobId、orgId、taskName、type、taskType、目标表、数据源、产品、主题、工作组等，见 [属性绑定](attribute-binding.md)。operateType 的 NONE/ADD/EDIT/DELETE 不是独立通用 CRUD 协议。

## 研发方法

已有任务：将 getTaskDetails.data 中对应 Task 传给 getTaskDetail，使用返回的完整 data 作为类型配置依据；原生保存及测试方法查 df-api-service 的 Task 参考。

### DF Task

- 已有任务：以完整 TaskDfDto 的 stepList/hopList 为基础，按 [Step](step.md) 设计变更；saveTaskDf 保存完整任务；回读关注节点、连线、映射及引用；需要运行验证时使用适用的 testDfTask。
- 新建：取得真实 Job，根据目标版本的新建规则确认 Task 身份及 Step 模板初始化的顺序，逐次按 SKILL.md Validate 处理。不能从已有 Task 的原值保存推导新建 ID 或模板初始化机制；契约明确时可在获准研发环境验证。

### SQL Task

- 新建：以当前 Job 为归属，使用已确认的 SQL 类型创建方式（taskType/type=SQL、operateType=ADD），绑定实际执行数据源及目标表相关属性；当前成功创建组合包含 targetDatasourceId、schemaName、tableName，不能将其视为全部必填字段。
- 编辑：在对应 TaskSqlDto 的 taskSql 中配置 datasourceId、sqlType 和 sqlScript；sqlType 按实际执行语义与目标版本取值，不照搬样本。涉及独立 SQL 资产时按 SKILL.md 编辑并应用；顶层 taskDetail 不可默认替代 taskSql.sqlScript。
- 保存：使用 saveTaskSql，经 Validate 回读确认脚本及真实归属；需要执行验证时使用 testSqlTask，核实实际执行数据源、脚本副作用及运行结果。

### 其他类型

SHELL、DATAX、PROCEDURE 按各自原生 DTO 使用 saveTaskShell、saveTaskDatax、saveTaskProcedure；当前已知创建组合包含有效目标表名，具体类型配置与已知限制见 df-api-service 的 Task 参考。其他类型按当前实际需要和可信产品契约开展，不预设统一创建或测试接口。

依据：集成 OpenAPI 3.2.1 TaskDetail 及各类型 DTO、Haven 08-knowledge/df/api 的任务查询、保存和测试证据；仅用于维护追溯。
