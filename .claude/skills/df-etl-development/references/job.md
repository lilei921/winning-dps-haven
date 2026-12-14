# Job · 集成作业研发

## 对象与类型

Job 是集成任务组织对象。数据库 etl_job.etl_type 对应 JobDetail.etlType（int32），与 taskType、executionModes 不同。当前确认存在类型值 0；完整类型名称、编码、兼容 Task、默认值及新建规则尚未确认。依据目标版本可信产品定义选择类型，不从作业名称猜测编码。

| 属性组 | 原生字段 |
| --- | --- |
| 身份 | id、orgId、jobName |
| 分类 | etlType、topicId、productId |
| 来源 | sourceDatasourceId、sourceSchemaName、sourceSysId、sourceSysVersion、firmId |
| 目标 | targetDatasourceId、targetSchemaName |
| 组织与执行 | tasks、executionModes、workCluster、releaseState |

按 [属性绑定](attribute-binding.md) 解析必要属性；字段必填、继承及可变性以具体类型和原生操作为准。

## 研发方法

- 查询：pageEtlJob 返回单条 Job 对象作为 getJobDetail 或 getTaskDetails 的输入；取得真实 Job 身份与任务组织。列表的空 tasks 不代表没有任务。
- 修改：选择专用操作（例如 updateRemark）或 saveJob。完整作业保存使用当前 Job 和实际 getTaskDetails.data 任务列表，不能用列表中的空 tasks 覆盖已有任务。请求细节由 df-api-service 的 Job 参考维护。
- 复用：按需求选择 copyJob 或适用原生导入路径；复制时明确是否包含 Task，回读实际新 Job 与任务组织。导入使用 df-api-service 的 Upgrade 参考及实际产品契约。
- 新建：明确来源、目标及加工范围，依据目标版本确认 etlType、初始化及必需属性，准备对应原生 Job DTO；按 SKILL.md 的 Validate 完成每次初始化/保存，取得真实 Job ID 后进入 [Task 研发](task.md)。现有 saveJob 证据覆盖已有 Job 保存，不证明省略 id、空 tasks 或任意部分 tasks 可用于新建；有可信新建契约且满足研发安全条件时可验证，语义未知则仅阻塞该新建操作。

依据：集成 OpenAPI 3.2.1 JobDetail、Haven 08-knowledge/df/api 的 get-job-details、get-job-detail、save-job、copy-job、update-remark 等证据；仅用于维护追溯。
