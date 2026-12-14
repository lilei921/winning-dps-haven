# Step · DF 任务步骤研发

## 对象与类型

TaskDfDto 的 stepList 保存步骤，hopList 通过 fromStepId、toStepId 连接步骤。columns、joins、mappings、table、attributes 及实际类型属性共同表达转换关系。原生模板通过 createStepTemplate 获取；下表为已观察类型，不是完整兼容矩阵。

| stepType | 名称 |
| --- | --- |
| TableInput | 库表输入 |
| TableOutput | 库表输出 |
| TableJoin | 库表合并 |
| Messages | 消息源 |
| SqlInput | 脚本输入 |
| KafaInputs | Kafka输入 |
| EsOutput | Es输出 |
| ExecuteScript | 执行脚本 |
| TableMigrate | 库表迁移 |
| EnteringLake | 一键入湖 |
| NlpInput | NLP输入 |
| MovingInventory | 整库同步 |
| FlinkRegister | Flink表注册 |
| FlinkScript | Flink脚本 |
| FlinkSql | FlinkSQL |

保留原生类型拼写；不混用 Task 同名枚举。

## 通用节点方法

1. 获取当前完整 DF Task 和适用原生模板（createStepTemplate 已确认接受已有 Task 摘要）；新 Task 的初始化见 [Task](task.md)。模板不等于持久化节点，不从模板猜 ID 或 stepCode。
2. 按 [属性绑定](attribute-binding.md) 确认资源及物理表字段。按需调用 reloadTaskTable（输入节点）、reloadTaskStep（目标步骤）或 generateMapping（完整 Task），使用实际返回对象；调用条件与副作用由 df-api-service 维护，每次配置操作使用 SKILL.md Validate。
3. 按实际节点身份配置 hopList 的 fromStepId/toStepId；检查 Mapping 的 sourceStepId、sourceTableId、sourceColumnName、targetTableId、targetColumnName 等实际引用是否对应有效节点和字段；核实类型、转换及业务含义，不以自动映射代替专业判断。
4. 在完整 DF Task 中使用 saveTaskDf；配置回读按节点身份及连线、映射关系比较。列 ID 可能被服务端重建，核实其引用语义，不按列表顺序或简单条数判定。

## 常用研发场景

| 场景 | 具体方法与检查 |
| --- | --- |
| TableInput → TableOutput | 从模板或适用现有节点取得输入输出对象；绑定 datasourceId、schemaName、tableName 与实际表字段，按实际元数据更新 table/columns；根据原生身份配置 Hop，建立输出 mappings，核实目标写入方式、字段覆盖、主键、增量与空值处理。完整已有 Task 保存和调试有证据；两节点从零初始化尚需确认。 |
| SqlInput → TableOutput | 确认实际 SqlInput 对象的脚本字段、执行数据源与参数（原生 Step 声明 sqlScript）；按需用 previewTaskSql 取得实际 SQL 输出元数据，注意 SQL 执行副作用。根据结果列设计输出映射和 Hop，核实别名、类型及过滤逻辑；独立新建及完整链路按目标版本验证。 |
| ExecuteScript | 定位实际 ExecuteScript 节点，核实 sqlScript、执行数据源、Schema、参数及上下游顺序；保持现有连接，按 SQL 实际副作用选择测试与结果验证，不强制增加 TableOutput 或映射。新建节点初始化按目标版本确认。 |
| TableJoin（按需） | 根据已确认的关联键、粒度、基数设计 joins，检查连接方向、重复与缺失记录风险。 |

独立 SQL 资产维护、保存前后校验和测试依 SKILL.md；原生接口参数及响应不在此重复。

依据：集成 OpenAPI 3.2.1、Haven 08-knowledge/df/api 的 create-step-template、get-task-detail、save-task-df、reload-task-step、reload-task-table、generate-mapping、preview-task-sql 等证据；仅用于维护追溯。
