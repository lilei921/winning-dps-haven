# Attribute Binding · 关联属性解析与绑定

属性绑定将研发语义和环境选择条件映射为当前 DF 环境的真实对象引用。Agent 决定适用性，Skill 指导解析与绑定，df-api-service 负责查询及保存调用，DF 提供真实事实。不要维护静态全量资源字典。

## 属性及发现入口

下表仅说明字段归属、候选查询能力和选择依据；具体路径、参数、证据及调用副作用由 df-api-service 的 datasource、environment、metadata、job、task、schedule 参考及原生契约维护。

| 属性 | 需要绑定的原生字段或对象 | 查询能力及选择依据 |
| --- | --- | --- |
| 机构 | orgId | 当前任务认证机构，必要时按 df-api-service 认证参考查询；`basic/getSysOrgs` 为平台全量机构字典，不代替当前账号登录权限核实 |
| 主题 | topicId | `basic/getTopicTree`（已实测）；集成作业传 `topicType="transfer"`，调度传 `topicType="schedule"`；拉取整树后递归遍历 `childes` 按 `topicName` 匹配，勿依赖 `keyWords` 过滤，绑定节点字符串 `id` |
| 产品 | productId | `basic/getEtlProducts`、`basic/getEtlProductById`（已实测）；按 `productCode` / `productName` 及 `isEnable` 核实，绑定字符串 `id` |
| 数据源 | Job/Task 的 sourceDatasourceId、targetDatasourceId；Step 的 datasourceId | Frame `dfDiDatasource/list`、`dfDiDatasource/get/{id}`（已实测）；核实名称、数据库、实际角色、机构、必要集群与可访问 Schema；一键入湖（`etlType=1`）目标数据源限 `paimon`；远程 Shell 的 `sourceDatasourceId` 绑定 SSH 类型数据源 |
| Schema / Table / Column | sourceSchemaName、targetSchemaName、schemaName、tableName、tableId、columns | `basic/getSchemas`（已实测 GP/MSSQL/Paimon，按 `datasourceId` 返回可用 Schema 数组；**Paimon 返回项外层带双引号，绑定 `targetSchemaName` 须去引号或对照 Frame `dfDiDatasource/get/{id}` 的 `schemas[].schemaName`**）、`basic/getTables`、`basic/getColumns`；核实物理名称、类型与当前数据源，表 ID 按实际接口语义处理 |
| Worker Group | workerGroup | `env/getWorkerGroups`（已实测）；按任务执行环境及资源选择条件核实实际可用性 |
| Cluster | workCluster、适用对象 clusterId | Frame `dfDiDatasource/getClusterList`、`env/getDfClusterManagers`（均已实测）；与工作组、租户、环境区分，不按名称互相替代；使用 `getDfClusterManagers` 时**必须取字符串 `clusterId`，勿取超安全整数的裸数字 `id`** |
| 租户 / 偏移 / 告警组 / 任务组 | 调度 `tenantCode`、`offsetTime`、`warningGroupId`、`taskGroupId` | `basic/getTenantList`（取 `tenantCode`）、`basic/getOffsetTypes`（键值字典）、`env/getNormalAlertGroups`（取字符串 `id`）、`env/getTaskGroups`（取字符串 `id`），均已实测；调度静态枚举见 df-api-service `schedule.md` |
| 来源系统 | sourceSysId、sourceSysVersion | `knowledge/getSysConfigs`（已实测，新版作业表单实际接口）；按 `name`/`code` 匹配并绑定字符串 `id`，`sourceSysVersion` 为手填版本号文本；部分早期存量作业的 `sourceSysId` 可能源自旧字典，修改旧作业时保留原值除非明确变更（旧 `task/queryBaseDataSystemNames` 已失效） |
| 来源厂商 | firmId | `knowledge/getFirmConfigs`（已实测，新版作业表单实际接口）；按 `name`/`code` 匹配并绑定字符串 `id`，部分早期存量作业可能保留旧字典 ID（旧 `task/queryBaseDataFirmNames` 已失效） |
| 系统字典 | 实际字典项引用 | `basic/selectSysDictDatas`（已实测）；支持按 `dictType` 过滤，覆盖 `db_type`/`db_class`/`job_type`/`schedule_app_type`/`schedule_handler` 等，**不含 `Job.etlType`** |
| 特殊步骤源与映射函数 | 消息源 `datasourceId`、`templateKey`、NLP 源、`mappings[].sourceColumnName` 函数表达式 | `basic/pageMsgSource`、`basic/pageMsgTemplate`、`basic/pageNlpSource`、`basic/functionListGroup`（已实测，Restish 命令为 `list-group`） |
| ETL 参数 | 原生支持的作用域参数对象（`${paramKey}`） | `basic/pageEtlParameter` 与 `basic/getEtlParameters`（5 级作用域 `SYSTEM`/`GLOBAL`/`ORG`/`JOB`/`TASK` 及 `paramDirect=IN/OUT` 均已实测；Restish 须用 `get-etl-parameters-1`）；`basic/getParameterScope` 实测返回参数数据类型枚举（`VARCHAR`/`INTEGER` 等），非作用域枚举；不默认复制全局参数 |
| 对象身份 | jobId、taskId、Step ID、Hop 引用等 | 当前原生查询、创建或保存后的实际对象；预分配 ID 可用 `basic/getId`（已实测，返回字符串雪花 ID），新建 Job/Task 亦可省略 `id` 由 `saveJob` 自动生成；不复用其他环境或调度对象身份 |

`etlType`、`taskType`、`stepType` 为产品类型定义，分别见 [Job](job.md)、[Task](task.md)、[Step](step.md)，不是环境资源字典。主题、产品、来源系统和厂商等值是当前环境事实，不因业务名称一致就推断 ID 一致。

## 解析与绑定方法

1. 从任务确认目标机构、研发语义和必要资源选择条件；环境配置可以提前指定数据源逻辑标识、测试工作组等必要约定，不必持有全量 DF 字典。
2. 仅查询本次操作需要且尚未核实的关联属性；已有可信当前事实可复用。查询失败或空结果不代表资源不存在；原生类型及精度按 df-api-service。
3. 按真实候选的归属、用途、数据源物理信息和必要上下文匹配；无法唯一确定时反馈该属性的歧义，不盲选第一条或猜 ID；明确适用且真实存在的 default 可使用。
4. 按相应对象与类型契约绑定到 DTO；Job、Task、Step 的同类字段是否继承、覆盖或必需须按产品行为核实，不强制全层赋值。按 SKILL.md Validate 核实真实绑定。
5. 不因缺失关联资源默认创建共享数据源、工作组、产品、主题或字典。若任务确实要求新建数据源且已获授权，按 [workflows/datasource.md](workflows/datasource.md) 操作；只读物理元数据、值域映射、ETL 参数与入湖元数据核查见 [workflows/inspect-metadata.md](workflows/inspect-metadata.md)。

## 依据与适用范围

数据源、集群（Frame 与 `env/getDfClusterManagers`）、工作组、租户、时间偏移、告警组、任务组、Schema/表/列（含 GP/MSSQL/Paimon）、主题树、产品、系统字典、雪花 ID、消息/NLP 源、映射函数分组、ETL 参数 5 级作用域、来源厂商（`knowledge/getFirmConfigs`）及来源系统（`knowledge/getSysConfigs`）均已在 DEV 环境实测验证。详细调用状态与原生参数见 df-api-service；原始证据在 Haven `08-knowledge/df/api`，仅用于维护追溯。
