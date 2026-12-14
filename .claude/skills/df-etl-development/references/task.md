# Task · 集成任务研发

## 对象与类型

Task 关联实际 Job，承载一个具体加工或执行实现。TaskDetail 是公共对象；类型特有 DTO 及配置按 df-api-service 内置契约。taskType 与 Job.etlType、执行模式以及 DF Step.stepType 是不同层级；不要把 ExecuteScript、SqlInput、TableInput 当作 taskType。

| taskType | 配置或执行方向 | 当前证据 |
| --- | --- | --- |
| DF | TaskDfDto，stepList、hopList；按 [Step](step.md) 研发 | 已有完整任务保存、调试成功；从零新建顺序未验证 |
| SQL | TaskSqlDto；taskSql（含 sqlScript） | 已验证创建及常量 SQL 调试成功 |
| SHELL | TaskShellDto；脚本及执行配置 | 已验证创建；测试提交后停止，最终 KILL |
| DATAX | TaskDataxDto；DataX 配置 | 已验证创建；成功执行未证实 |
| PROCEDURE | TaskProcedureDto；过程配置 | 已验证创建；成功执行未证实 |
| REMOTESHELL | 远程 Shell | TaskDetail 枚举声明；集成 Task 创建路径待核实 |
| EnteringLake | 入湖 | TaskDetail 枚举声明；创建路径待核实 |
| MovingInventory | 迁移/整库同步相关 | TaskDetail 枚举声明；Task 具体语义和创建路径待核实 |
| HTTP | HTTP 调用 | TaskDetail 枚举声明；创建路径待核实 |

上述九个值来自 OpenAPI 的 TaskDetail 枚举，不是所有版本、所有 Job 类型均支持的创建矩阵。type 与 taskType 同时存在，含义和取值按当前原生对象与契约，不机械互换。

公共属性关注 id、jobId、orgId、taskName、taskType、type、sourceDatasourceId、targetDatasourceId、sourceSchemaName、schemaName、tableName、tableId、topicId、productId、workerGroup、executionMode 等；按 [属性绑定](attribute-binding.md) 核实来源及适用条件，不从 Job 无条件继承。operateType 在 TaskDetail 中声明 NONE/ADD/EDIT/DELETE；仅按实际保存契约使用，不将该值视为通用 CRUD 协议。

## 研发方法

1. 取得真实 Job 及目标任务上下文，确认 taskType 与 Job 类型兼容；已有任务读取完整详情而非任务列表摘要。
2. 新建时准备公共属性及对应类型的原生配置，通过 df-api-service 的任务参考定位保存方法；四种非 DF 创建样本使用 ADD，补全真实 tableName 后成功，不能将该样本视为全部最小必填字段。DF Task 的新建、模板初始化及保存顺序必须以目标版本已确认行为为依据，不以原值保存样本推定新建成功。
3. 对已有 Task 修改时，仅编辑所需属性及类型配置；若为 DF 则按 [Step](step.md) 保持节点、连线、映射与引用。SQL 工程资产按 SKILL.md 的唯一文本入口应用到真实脚本字段；SQL Task 不等于 DF Task 的脚本 Step。
4. 通过原生保存接口提交后回读完整任务，核实实际 ID、Job/机构归属、类型、目标表、资源、脚本或配置及未变更关系；复制时同时确认新对象身份及数据写入范围。
5. 使用 df-api-service 已确认的类型适用测试接口，按 SKILL.md 关联本次实例、验证终态及数据；提交成功与运行成功、业务正确分开判断。未验证的类型或操作仅在取得可信产品行为及必要证据后使用，不按名称猜接口。

## 依据与适用范围

集成 OpenAPI 3.2.1 TaskDetail、TaskDfDto、TaskSqlDto、TaskShellDto、TaskProcedureDto、TaskDataxDto；2026-12-11 实测 get-task-details、get-task-detail、save-task-df、save-task-sql、save-task-shell、save-task-procedure、save-task-datax、test-df-task、test-sql-task、test-shell-task、test-datax-task（Haven 08-knowledge/df/api 同名目录，维护追溯）。请求参数、路径、响应及具体失败样本由 df-api-service 维护。
