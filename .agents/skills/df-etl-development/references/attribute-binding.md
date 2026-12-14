# Attribute Binding · 关联属性解析与绑定

属性绑定将研发语义和环境选择条件映射为当前 DF 环境的真实对象引用。Agent 决定适用性，Skill 指导解析与绑定，df-api-service 负责查询及保存调用，DF 提供真实事实。不要维护静态全量资源字典。

## 属性及发现入口

下表仅说明字段归属、候选查询能力和选择依据；具体路径、参数、证据及调用副作用由 df-api-service 的 datasource、environment、metadata、job、task 参考及原生契约维护。

| 属性 | 需要绑定的原生字段或对象 | 查询能力及选择依据 |
| --- | --- | --- |
| 机构 | orgId | 当前任务认证机构，必要时查询机构列表；不从样本取值 |
| 数据源 | Job/Task 的 sourceDatasourceId、targetDatasourceId；Step 的 datasourceId | 数据源列表与详情；核实名称、数据库、实际角色、机构、必要集群与可访问 Schema |
| Schema / Table / Column | sourceSchemaName、targetSchemaName、schemaName、tableName、tableId、columns | 原生表和列元数据；核实物理名称、类型与当前数据源，表 ID 按实际接口语义处理 |
| Worker Group | workerGroup | 工作组列表；按任务执行环境及资源选择条件核实实际可用性 |
| Cluster | workCluster、适用对象 clusterId | 集群列表；与工作组、租户、环境区分，不按名称互相替代 |
| Product | productId | 产品列表及详情；按产品归属与当前机构核实 |
| Topic | topicId | 主题树；按产品及研发任务分类核实实际节点 |
| 来源系统 | sourceSysId、sourceSysVersion | 按业务来源及当前产品/字典系统确认 ID、版本；来源系统候选查询与字段绑定尚待核实 |
| 来源厂商 | firmId | 按来源厂商及系统关系核实；候选查询与字段绑定尚待核实 |
| ETL 参数 | 实际作用域的参数对象 | 原生参数查询；按 Job/Task/Step 及实际引用核实，不默认复制全局参数 |
| 对象身份 | jobId、taskId、Step ID、Hop 引用等 | 当前原生查询、创建或保存后的实际对象；不复用其他环境或调度对象身份 |

etlType、taskType、stepType 为产品类型定义，分别见 [Job](job.md)、[Task](task.md)、[Step](step.md)，不是环境资源字典。产品、主题、来源系统和厂商等值是当前环境事实，不因业务名称一致就推断 ID 一致。

## 解析与绑定方法

1. 从任务确认目标机构、研发语义和必要资源选择条件；环境配置可以提前指定数据源逻辑标识、测试工作组等必要约定，不必持有全量 DF 字典。
2. 仅查询本次操作需要且尚未核实的关联属性；已有可信当前事实可复用。保留实际字段类型与无损 ID；查询失败或空结果不代表资源不存在。
3. 按真实候选的归属、用途、数据源物理信息和必要上下文匹配；无法唯一确定时反馈该属性的歧义，不盲选第一条、不默认使用 default、不凭名称猜 ID。
4. 按相应对象与类型契约绑定到 DTO；Job、Task、Step 的同类字段是否继承、覆盖或必需须按产品行为核实，不强制全层赋值。修改既有对象时保留无关绑定；保存后核实实际引用及类型。
5. 不因缺失关联资源默认创建共享数据源、工作组、产品、主题或字典。若任务确实要求资源维护且已获授权，按对应原生产品能力操作。

## 依据与适用范围

集成 OpenAPI 3.2.1、Frame Swagger 1.0 文档版本及 2026-12-11 API 实测。数据源、集群、工作组、表、列已实测；产品/主题/系统字典查询存在契约，尚未确认实际调用及全部字段映射；来源系统与厂商候选查询实测失败（下游地址缺 URL scheme），不能据此判断字典不存在，也不能直接等同 sourceSysId/firmId 的来源。ETL 参数查询为空数组样本。调用证据及详细状态在 df-api-service；原始证据在 Haven 08-knowledge/df/api，仅用于维护追溯。
