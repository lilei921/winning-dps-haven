# Step · DF 任务步骤研发

## 对象与类型

`TaskDfDto` 的 `stepList` 保存步骤，`hopList` 通过 `fromStepId`、`toStepId` 连接步骤。`columns`、`joins`、`mappings`、`table`、`attributes` 及实际类型属性共同表达转换关系。原生模板通过 `createStepTemplate` 获取；下表为已观察类型，不是完整兼容矩阵。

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

## 核心组件配置字段与枚举（前端与 OpenAPI 核实）

| stepType | 核心表单字段 | 枚举 / 选项与约束 |
| --- | --- | --- |
| `TableInput` | `stepName`、`datasourceId`、`schemaName`、`tableName`、`tableAlias`、`isMain`、`whereString`、`boundType`、`eventTime`、`dictColumn`、`nestedSql`、`table`、`columns` | `boundType`（增量条件类型）：`BIGINT`、`TIMESTAMP`（契约另含 `UNKNOWN`）；`isMain`：主表标记（`1`/`0`）；`whereString` 不含 `WHERE` 关键字（如 `1 = 0`） |
| `TableOutput` | `stepName`、`operateType`、`datasourceId`、`schemaName`、`tableName`、`preSqls`、`postSqls`、`table`、`columns`、`mappings` | **`operateType`（必填集成模式）**：`merge`（合并，默认）、`update`（更新）；`mappings[].sourceType`：`field`（源字段）或 `fun`（表达式函数，可用函数查 `basic/functionListGroup`）；核实 `isPrimarykey`、`lockType` 与非空列 |
| `TableJoin` | `joins[]`（含 `joinType`、`stepId`/`joinStepId`、条件列表） | `joinType`（关联方式）：`leftjoin`、`innerjoin`、`rightjoin`、`fulljoin`、`crossjoin`；条件比较符：`=`、`>`、`<`、`>=`、`<=`、`!=` |
| `SqlInput` | `stepName`、`datasourceId`、`schemaName`、`sqlScript`、`boundType`、`tableAlias`、`columns` | 参数引用格式 `${paramKey}`（作用域参数查 `basic/pageEtlParameter`）；可用 `previewTaskSql` 获取结果列（注意执行副作用） |
| `ExecuteScript` | `stepName`、`datasourceId`、`schemaName`、`sqlScript` | 顺序执行脚本节点；不强制接 `TableOutput` 或 `mappings` |
| `FlinkRegister` | `catalogType`、表/数据源注册字段 | `catalogType`（注册类型）：`SOURCE`、`SINK` |
| `KafaInputs` | `datasourceId`（消息源）、`sourceNodeType`、`templateKey`、`topicName`、`parseNode` | `sourceNodeType`（消息类型）：`xml`、`json`；消息源/模板查 `basic/pageMsgSource`、`basic/pageMsgTemplate` |

公共画布字段：`locations` 为坐标 JSON 字符串（如 `"{\"x\":160,\"y\":160}"`），`lookup` 为字符串，不可改写为 object/boolean。

## 通用节点方法

1. 获取当前完整 DF Task 和适用原生模板（`create-step-template` 已实测支持已有 Task 摘要及经 `save-job(operateType="ADD", taskType="DF")` 从零新建的空 DF Task，返回 15 种步骤模板）；新 Task 的初始化见 [Task](task.md)。模板不等于持久化节点，新建节点通过 `get-id` 分配唯一字符串 ID，不猜 `id` 或 `stepCode`。
2. 按 [属性绑定](attribute-binding.md) 确认资源及物理表字段。调用 `load-task-table`（后端 `reloadTaskTable`，输入节点返回 `{table, columns}`）、`reload-task-step`（目标输出步骤返回含 `table`/`columns`/`mappings` 的完整步骤对象）及 `generate-mapping`（完整 Task 自动按同名生成字段映射）——**三者均已实测回读确认无持久化副作用**；使用实际返回对象并在每次持久化前执行 SKILL.md Validate。
3. 按实际节点身份配置 `hopList` 的 `fromStepId` / `toStepId`（申请 `get-id`）；检查 `mappings` 的 `sourceType`、`sourceStepId`、`sourceTableId`、`sourceColumnName`、`targetTableId`、`targetColumnName` 是否对应有效节点和字段；核实类型、转换及业务含义，不以自动映射代替专业判断。
4. 在完整 DF Task 中使用 `save-task-df`（Query 传 `orgId`）；配置回读按节点身份及连线、映射关系比较（`stepList` 返回顺序可能变动，勿按顺序下标硬匹配）。列 ID 可能被服务端重建，核实其引用语义。可随后调用 `generate-sql` 预览生成的 Flink SQL 核查条件与写入安全性，再按需 `test-df-task`。

## 常用研发场景

| 场景 | 具体方法与检查 |
| --- | --- |
| TableInput → TableOutput | 完整分步命令、最小 JSON 与防坑检查点见 [workflows/df-task.md](workflows/df-task.md)（已实测从零拼装保存、`generate-sql`、预览与 `test-df-task` `SUCCESS` 终态）。**引擎硬约束**：源表与目标表 `tableName` 不可同名（Flink Catalog 临时表冲突报 `ValidationException: Unknown target column`），且自动映射后须核查补齐 `mappings[].sourceTableId`。 |
| SqlInput → TableOutput | 确认实际 `SqlInput` 对象的脚本字段、执行数据源与 `${paramKey}` 参数；按需用 `preview-task-sql` 取得实际 SQL 输出元数据（注意 SQL 执行副作用）。根据结果列设计输出映射和 Hop，核实别名、类型及过滤逻辑；独立新建及完整链路按目标版本验证。 |
| ExecuteScript | 定位实际 `ExecuteScript` 节点，核实 `sqlScript`、执行数据源、Schema、参数及上下游顺序；保持现有连接，按 SQL 实际副作用选择测试与结果验证，不强制增加 `TableOutput` 或映射。新建节点初始化按目标版本确认。 |
| TableJoin（按需） | 根据已确认的关联键、粒度、基数设计 `joins`（`joinType` 用 `leftjoin`/`innerjoin`/`rightjoin`/`fulljoin`/`crossjoin`），检查连接方向、重复与缺失记录风险。 |

独立 SQL 资产维护、保存前后校验和测试依 SKILL.md；原生接口参数及响应不在此重复。

依据：集成 OpenAPI 3.2.1、集成前端组件源码、Haven `08-knowledge/df/api` 的 `create-step-template`、`get-task-detail`、`save-task-df`、`reload-task-step`、`reload-task-table`、`generate-mapping`、`generate-sql`、`preview-task-sql` 及 2026-12-17 从零拼装隔离实测证据；仅用于维护追溯。
