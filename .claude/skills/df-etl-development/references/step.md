# Step · DF 任务步骤研发

## 对象与类型

DF Task 的完整配置以 stepList（步骤）与 hopList（连接）承载。Step 通过 id、orgId、jobId、taskId 标识归属；Hop 的 fromStepId、toStepId 引用步骤。columns、joins、mappings、table、attributes 及类型特有对象共同表达数据转换关系，不是仅凭节点名称或画布位置即可恢复。

2026-12-11 createStepTemplate 对已有 Task 返回 15 个模板，以下为样本中的原生 stepType 和页面名称，不是跨版本完整类型枚举或 Job 兼容矩阵。

| stepType | 样本名称 |
| --- | --- |
| TableInput | 库表输入 |
| TableOutput | 库表输出 |
| TableJoin | 库表合并 |
| Messages | 消息源 |
| SqlInput | 脚本输入 |
| KafaInputs | kafka输入 |
| EsOutput | Es输出 |
| ExecuteScript | 执行脚本 |
| TableMigrate | 库表迁移 |
| EnteringLake | 一键入湖 |
| NlpInput | NLP输入 |
| MovingInventory | 整库同步 |
| FlinkRegister | Flink表注册 |
| FlinkScript | Flink脚本 |
| FlinkSql | FlinkSQL |

保留实际拼写（如 KafaInputs），不自行修正原生类型值。Step 的 EnteringLake/MovingInventory 与 Task 的同名枚举不能混用。

## 配置方法

1. 核实目标 Task 与加工需求，选择适用 Step；通过 df-api-service 获取原生模板，或复用适用且已验证的完整节点配置。模板样本 stepCode 为 null；不能据此推定持久化 ID、code 或默认值的初始化机制。新 Task 的模板调用时机须按 [Task](task.md) 确认。
2. 按 [属性绑定](attribute-binding.md) 核实源/目标数据源、Schema、Table、Column。TableInput/SqlInput 关注实际输入表、SQL、过滤、增量及字段；TableOutput 关注实际目标、写入方式及字段映射；TableJoin 依据关联键、粒度与基数配置 joins；ExecuteScript 按实际脚本字段与执行上下文配置。不要套用不相关节点的属性。
3. 按真实原生配置建立 Step 与 Hop 引用、字段和 Mapping；核实方向、输入输出、类型及业务含义。按需通过 reloadTaskTable、reloadTaskStep 或 generateMapping 取得原生结果，重新核实映射及影响；这些操作的持久化副作用以实际证据及 df-api-service 为准，不默认只读、不假定自动映射正确。
4. 在修改既有 DF Task 时保留完整 stepList、hopList 和未变更配置；仅改受影响的节点、字段、连线。原生保存后回读，按节点身份及引用关系比较，不依赖列表顺序；列 ID 可能被服务端重建，结合所属节点、字段、引用及真实变化核实，不盲目忽略 ID。
5. TableInput → TableOutput 的新建路径：确认 Job/Task 创建及模板初始化机制 → 解析源目标物理元数据 → 配置两个节点、Hop 与 Mapping → 原生保存及回读 → 按 SKILL.md 调试与数据验收。当前完整已有 DF Task 的保存及测试有证据，独立从零创建这条链路仍需验证。

## 依据与适用范围

集成 OpenAPI 3.2.1；2026-12-11 实测 create-step-template/response.json、get-task-detail、save-task-df、reload-task-step、reload-task-table、generate-mapping、test-df-task（Haven 08-knowledge/df/api 同名证据目录，维护追溯）。原生模板发现、请求、响应及副作用由 df-api-service 维护。
