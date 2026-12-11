# DF 作业配置存储规范

## 原则

Native DTO First：研发与部署共享 DF 原生模型，按活动使用不同粒度。Agent 优先通过 DF Native API 采集、应用、调试并回读配置；Haven 不定义新的 ETL DSL、不直接写 DF 内部表。已有 Excel、Model-oriented JSON 保留用于原生交付、历史追溯与对照，不批量反向转换。

## Native DTO 工程配置（目标契约，待完整往返验证）

| 粒度 | 原生模型 | 维护入口 |
| --- | --- | --- |
| Job | [JobDetail](integration-openapi/models/J.md#schema-JobDetail) | Job 组织、必要 Task 摘要及原生引用 |
| Task | [TaskDfDto 等](integration-openapi/models/T.md#schema-TaskDfDto) | 完整任务配置、Step/Hop/Join/Mapping 等 |
| Schedule | [ScheduleJobDto](integration-openapi/models/S.md#schema-ScheduleJobDto) | 按实际需要维护完整调度节点及 relations |
| Parameter | 原生参数对象 | 按实际作用域与依赖补齐，不复制环境共用参数 |
| Deployment | [UpgradeJobDto](integration-openapi/models/U.md#schema-UpgradeJobDto) | 原生部署聚合对象，非日常研发源码 |

以 [WiNEX-患者信息](../../05-etl/hdw/gp/winex/WiNEX-患者信息/README.md) 为首个对照案例，目标文件为 Job 下的 `job.json`、`tasks/person.json` 及其他实际 Task 文件；只有必要且未被 Job/Task 完整承载的配置才补充 `schedules/`、`parameters.json`。专科质控等业务已有按 Task 组织的独立 SQL 保持唯一文本入口。Job 内保留必要的原生 Task 组织信息，完整 Task 逻辑由对应文件维护；完整保存请求按实际 API 契约以当前目标对象组装，不直接假定拆分后的源码等同可跨环境导入 payload。

- 采集使用 [API 实测知识](api/README.md) 与 [OpenAPI](integration-openapi/README.md)，保存查询对象的原生结构及引用，而非页面树控件或外层响应信封；仅在证据支持时排除 UI 冗余、敏感或环境派生信息。
- 保留真实类型、字段值、引用及有语义的顺序；长整型 ID 采用无损处理，实际请求类型以接口契约为准。不盲目删除所有 ID、时间或空值，不补造缺失字段。
- 原始响应按授权临时落盘，Agent 按需读取和编辑。持久化源码、语义比较与实际 Apply Payload 是同一对象的不同用途，不维护三份权威资产。涉及凭据、患者数据或敏感连接信息不得提交共享 Git。
- 2026-12-11 的 [saveTaskDf 实测](api/save-task-df/README.md) 显示原值保存也会改时间及列 ID；语义 Diff 应按经核实的节点、字段及引用关系比较，不能机械忽略全部 ID 或只比较条数。未确认规则前保留差异并核实；不预建通用规范化引擎。
- Build 回读经过必要测试的实际配置，核实 SQL 与 DTO 一致性、必要参数、调度及依赖，形成固定 Git 版本。Package/Deploy 按 [06](../../00-docs/design/06-implementation-delivery.md#3-标准版本发布) 独立开展。

## 部署对象

用户已确认 Excel 原生导入路径为 `preLoadExcels → UpgradeJobDto → saveUpgradeJob`。UpgradeJobDto 聚合 JobDetail、ScheduleJobDto、参数及环境资源等，不单独维护为日常工程源码。直接从细粒度源码组装可部署 UpgradeJobDto 的能力须核实预加载语义、资源匹配、ID 处理和实际回读测试；现阶段保留 Excel 路径，不提前设计转换器或部署引擎。

## Model-oriented JSON（已有对照资产 v1）

```json
{
  "schemaVersion": 1,
  "sourceWorkbook": "WiNEX-患者信息_20261201094934.xlsx",
  "tables": {
    "etl_job": [{"id":"268835506336847873","job_name":"WiNEX-患者信息","etl_type":0}]
  }
}
```

- 表名、字段名使用 DF 数据库名称；数组保持原始行序，省略 `columns` 与空表。只适用于完整、已识别的导出结构；不得将局部快照视为全量。
- 依据 [DF 表模型](models/df-tables.md) 和 [导出映射](models/export-schema.json) 转换；映射文件按原始列序登记表、字段、类型及重复表头别名。未确认映射以 null 标记，出现值即拒绝转换。
- integer/smallint 使用整数 JSON number，bigint 使用十进制字符串（避免 JavaScript 精度丢失）；varchar/text 保持字符串，timestamp 保持原 ISO 字符串。未知类型、非整数、超范围值拒绝转换。未来遇到 decimal 等新类型按证据扩展。
- 不因某字段恒定而省略；保留已有值（包括空字符串）、已有 ID、关系、坐标、函数、SQL、调度、变量及时间管理记录。不从数据库默认值补造未导出字段。原 JSON 缺失字段保持缺失。
- 运行状态、环境绑定、全局变量及默认值省略待原生导入语义验证，不在 v1 删除。JSON 不是直接 SQL 写库或 DF API payload。

## 转换与使用

转换时须按已确认的映射处理完整导出结构，并使用新路径保存结果，避免覆盖输入。

首个试点：[WINEX 患者信息](../../05-etl/hdw/gp/winex/WiNEX-患者信息/WiNEX-患者信息.json)。旧版 sheet JSON 样例（如 upload、5x、5x-winex）暂保留原格式；未核实其完整列序和结构前不批量迁移。神经系统专业样例中第二个重复“步骤代码”（`步骤代码_2`）有值，格式为 `ExecuteScript_dxx_...`；结合 `etl_task_step.step_code` 模型，将第二列映射为 `step_code`。第一个重复表头、集群展示字段、systemDefault 仍未确认，出现非空应核实产品源码。第二列映射基于模型及导出值交叉印证，尚未直接核实后端 Excel 导出实现。标签前置 ExecuteScript 的独立 SQL 按任务名去除版本后缀、转小写命名，逐字保留 `etl_task_step.sql_script`，作为便于审阅的副本；模型 JSON 保留原 SQL，避免破坏 v1 的完整配置语义。此段仅描述已有 Excel 转换资产的核实范围，不代表 Native DTO 直接部署已验证。
