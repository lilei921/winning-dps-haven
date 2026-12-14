# Job · 集成作业研发

## 对象与类型

Job 是集成任务的组织对象。以 DF 原生 JobDetail 为配置对象；数据库字段 etl_job.etl_type 对应 DTO 的 etlType（int32），不是 Task 的 taskType，也不是 executionModes（执行模式）。

当前集成 OpenAPI 3.2.1 未声明 etlType 枚举。2026-12-11 getJobDetails 空对象查询的 57 条样本均为 etlType=0；这只证明该值在采集环境存在，不证明其完整业务定义、默认值或其他类型的编码。类型名称、可选 Task、类型特有属性及创建默认值按目标版本可信产品定义、同类型现有对象或已验证创建证据确认；不能从样本名称猜测编码。

| 属性组 | 原生字段与作用 |
| --- | --- |
| 身份与归属 | id、orgId、jobName；使用真实机构及作业身份 |
| 分类 | etlType、topicId、productId；按需求与当前产品资源确定 |
| 来源 | sourceDatasourceId、sourceSchemaName、sourceSysId、sourceSysVersion、firmId |
| 目标 | targetDatasourceId、targetSchemaName |
| 任务与执行 | tasks、executionModes、workCluster、releaseState 等；集成与调度对象身份分开 |

字段是否必需、可变、继承或自动生成取决于实际产品类型及操作。按 [属性绑定](attribute-binding.md) 查询真实引用；API 结构、请求及结果使用 df-api-service 的 Job 参考与原生契约。

## 创建、复用与修改

- 查询：定位目标 Job，读取当前完整配置及实际 Task 列表；列表中的空 tasks 不能证明没有任务。
- 新建：明确来源、目标及加工范围，选择已确认的 etlType 与必要属性，解析关联资源。按该类型已确认的原生新建契约准备 DTO，保存并回读真实 Job ID、类型及属性，再开展 [Task 研发](task.md)。不假定省略 id、传 null、空 tasks 或特定默认值必然代表新建；不能确认新建契约时，仅阻塞该新建操作。
- 复用：适用已有资产时使用已验证的导入或 copyJob 能力，按任务核实是否需要复制 Task；回读新 Job 及 Task 身份、关联数据源与实际目标。复制配置不隔离目标表。
- 修改：以最新完整 Job 及当前 Task 列表为依据，仅编辑本次目标字段；保持未修改的分类、资源及任务关系。使用实际保存或专用修改接口，不以列表的空 tasks 覆盖已有任务。
- 回读：确认唯一对象、类型、关联属性和 Task 组织符合预期；业务响应成功不代替回读。执行及数据验收按 SKILL.md。

## 依据与适用范围

集成 OpenAPI 3.2.1 JobDetail；2026-12-11 实测 get-job-details、page-etl-job、get-job-detail、save-job、copy-job、update-jobs（Haven 的 08-knowledge/df/api 同名证据目录，仅用于维护追溯）。saveJob 已验证已有 Job 完整任务列表原值保存；独立新建、部分 tasks、各类型默认值和兼容规则未验证。具体请求及原生副作用由 df-api-service 维护；不在此复制契约或环境 ID。
