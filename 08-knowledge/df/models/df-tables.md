# winning_datafactory_dev · DF 表结构清单

## 采集说明

- **数据源**：`dbx-134dev` → `172.17.1.134-df`（PostgreSQL），database `winning_datafactory_dev`，schema `public`
- **采集日期**：2026-12-01
- **范围**：36 张 `etl_*` 正式表 + 6 张作业 Excel 导出涉及的非 `etl_*` 表；字段、注释、非空约束、默认值、主键均取自系统 catalog
- **排除**：备份/历史/临时表 12 张 —— `etl_job_del`、`etl_parameter_1106`、`etl_schedule_job0923`、`etl_schedule_relation0923`、`etl_schedule_relation1226`、`etl_schedule_task0923`、`etl_schedule_task_1119`、`etl_task_del`、`etl_task_del1`、`etl_task_mapping1226`、`etl_topic0228`、`etl_topic1222`
- **说明**：`timestamp` 为 `timestamp without time zone` 的简写；未列默认值表示该列无默认值；注释“—”表示库中没有列注释

## 表关系概览（ER）

仅列出 `etl_*` 表之间可从字段确认的关联；`datasource_id`、`cluster_id` 等指向其他模块，不在本图展开。括号内为关联字段。

```text
etl_job (id, product_id → etl_product.id)
  ├─ etl_job_share                 (job_id → etl_job.id)
  ├─ etl_schedule_job              (job_id → etl_job.id，编排作业时可为空)
  │    ├─ etl_schedule_task        (schedule_job_id → etl_schedule_job.id；job_id/task_id → etl_job.id / etl_task.id)
  │    ├─ etl_schedule_relation    (schedule_job_id；pre/post_node_id → etl_schedule_task.id 或 etl_schedule_job.id)
  │    ├─ etl_inspection_detail    (schedule_job_id / schedule_task_id)
  │    └─ etl_inspection_log       (schedule_job_id / schedule_task_id；batch_no)
  │         └─ etl_inspection_report (batch_no → etl_inspection_log.batch_no)
  └─ etl_task (job_id → etl_job.id)
       ├─ etl_task_attribute       (task_id → etl_task.id)
       ├─ etl_task_column          (task_id / table_id → etl_task.id / etl_task_table.id)
       ├─ etl_task_table           (task_id；step_id → etl_task_step.id)
       ├─ etl_task_datax           (task_id → etl_task.id)
       ├─ etl_task_shell           (task_id → etl_task.id)
       ├─ etl_task_sql             (task_id → etl_task.id)
       ├─ etl_parameter            (job_id / task_id → 对应主表 id)
       └─ etl_task_step            (task_id / table_id → etl_task.id / etl_task_table.id)
            ├─ etl_task_step_attribute (step_id → etl_task_step.id)
            ├─ etl_task_step_hop       (from_step_id / to_step_id → etl_task_step.id)
            ├─ etl_task_step_join      (step_id / left_step_id / right_step_id / join_step_id → etl_task_step.id)
            ├─ etl_tag_version         (job_id / task_id / step_id)
            │    └─ etl_tag_analysis   (version_id → etl_tag_version.id；step_id)
            └─ etl_caliber_node_task   (job_id / task_id / caliber_node_id)

etl_indicator_caliber (id)
  ├─ etl_caliber_node (indicator_caliber_id → etl_indicator_caliber.id)
  │    └─ etl_caliber_edge (source/target_caliber_node_id → etl_caliber_node.id)
  └─ etl_caliber_node_task (indicator_caliber_id / caliber_node_id)

etl_topic (id, parent_id → etl_topic.id)
etl_config (config_type=job/task，config_key)
etl_msg_source (cluster_id → 外部集群)
etl_msg_template (code / type)
etl_statistic_sql_config (config_key)
etl_tag_function_config (function_name)
etl_tag_relation (flag_column / tag_name)
```

## 作业导出 JSON ↔ 表模型

> 下文记录原生 Excel / 旧版 sheet JSON 的导出关系，WiNEX 样例当前已采用表名与字段名的 Model-oriented JSON；转换规范见 [DF 作业配置存储规范](../configuration-schema.md)。

样例：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（由同目录 Excel 导出转换，25 个 sheet）。sheet 列名为中文展示名，表中字段为英文；映射依据源码 `winning-dps-df-dataintegration` 中 `ExportJobEnum`（sheet → 实体类）与实体 `@TableName`（实体类 → 表）确定，不是按名称猜测，也不是数据库外键约束。

| sheet | 行数 | 对应表 | 说明 |
|---|---:|---|---|
| 作业 | 1 | `etl_job` | 导出省略 `org_id`；`目标数据源schema`/`源端数据源schema` → `target_schema_name`/`source_schema_name`，`是否上线` → `release_state`，`作业类型` → `etl_type` |
| 任务 | 5 | `etl_task` | `任务详细` → `task_detail`，`是否生成数据质控规则` → `quality_rule` |
| 时间管理表 | 5 | `datatransfer_job_run` | 22 列对应：`模块`→`module`，`下限/上限`→`lower_bound/upper_bound`，`主表/主表字段/主表字段类型`→`main_table/main_column/main_column_type`，`开始/结束时间戳`→`start_ts/end_ts`，`SCN偏移`→`scn_offset` |
| 任务属性 | 0 | `etl_task_attribute` | — |
| SQL任务配置 | 0 | `etl_task_sql` | — |
| Shell任务配置 | 0 | `etl_task_shell` | 列名为 camelCase，与表字段一一对应 |
| DataX任务配置 | 0 | `etl_task_datax` | 列名为 camelCase，与表字段一一对应 |
| 任务表信息 | 28 | `etl_task_table` | `节点ID` → `step_id`，`是否用子节点` → `has_child`，`查询条件` → `where_string`；元数据刷新列不导出 |
| 任务列信息 | 841 | `etl_task_column` | `JDBC字段类型` → `column_jdbc_type`，kafka 解析节点两列 → `analysis_node`/`analysis_node_map` |
| 任务节点 | 33 | `etl_task_step` | `步骤代码_2` 是 `columnAliases` 对 `步骤代码` 的重名列；`脚本内容` → `sql_script`，`KafaInput…` 两列 → `template_key`/`topic_name`，`是否全库` → `is_all`，`目标库名` → `target_db_name` |
| 任务步骤属性 | 0 | `etl_task_step_attribute` | — |
| 任务步骤库表合并 | 8 | `etl_task_step_join` | `节点ID` → `step_id`；`左/右/join节点ID` → `left_step_id`/`right_step_id`/`join_step_id` |
| 任务映射信息 | 234 | `etl_task_mapping` | `节点ID` → `step_id`，`来源节点id` → `source_step_id`，`是否选中` → `is_check` |
| 步骤连线信息 | 28 | `etl_task_step_hop` | `前/后节点ID` → `from_step_id`/`to_step_id` |
| 主题 | 4 | `etl_topic` | 字段一一对应 |
| 产品 | 1 | `etl_product` | 字段一一对应 |
| 数据源 | 2 | `datatransfer_datasource` | 30 列中导出 24 列；`org_id`、`password`、`schema_json`、`id`、`firm_id_tt`、`sys_id_tt` 不导出 |
| 集群 | 1 | `datatransfer_cluster_manager` | 33 列中导出 30 列；源码导出时清空 `host_password`/`rest_password`，`org_id`、`is_monitor`、`flink_deploy_type` 不导出 |
| 变量 | 120 | `etl_parameter` | `变量类别` → `param_category` |
| 调度编排信息 | 2 | `etl_schedule_job` | `集成作业ID` → `job_id`，`流程优先级` → `process_instance_priority`，`上线标记`/`最近一次的执行状态`/`启动模式` → `release_flag`/`execute_state`/`start_mode` |
| 调度任务信息 | 10 | `etl_schedule_task` | `调度作业id`/`集成作业id`/`集成任务id` → `schedule_job_id`/`job_id`/`task_id`；`上线标记` → `release_flag` |
| 调度编排关系 | 14 | `etl_schedule_relation` | `前置/后置节点` → `pre_node_id`/`post_node_id`；`is_del` 不导出 |
| 告警组 | 1 | `base_alertgroup` | 实体 `AlertGroup` 的 7 个 `@ExcelProperty` 与 sheet 一致 |
| 工作组 | 0 | `base_worker_group` | 实体 `WorkerGroup.systemDefault` 标注 `@TableField(exist=false)`，只出现在 sheet、不落库 |
| 任务组 | 1 | `base_task_group` | 实体 `TaskGroup` 的 10 个 `@ExcelProperty` 与 sheet 一致 |

该样例的 ID 链条（`WiNEX-患者信息` 作业）：

```text
268835506336847873  作业 WiNEX-患者信息（作业.主键id）
├─ 268879443917160449  任务 person_address（任务.作业id → 作业.id）
│   ├─ 462794606288896  步骤 PERSONAL_ADDRESS / TableInput（任务节点.任务id → 任务.id）
│   │   ├─ 任务映射信息.节点ID → 步骤.id（234 行映射中的一行）
│   │   └─ 步骤连线信息.前/后节点ID → 步骤.id
│   └─ 任务表信息.任务ID → 任务.id（28 行表信息中的一行）
└─ 调度编排信息 332849258068690944 / 333079878472390656（集成作业ID → 作业.id）
     └─ 调度任务信息 462794603945985（调度作业id → 调度编排信息.id；集成任务id → 任务.id）
```

## 目录

- [作业与任务核心](#作业与任务核心)：[etl_job](#etl_job)、[etl_job_share](#etl_job_share)、[etl_task](#etl_task)、[etl_task_attribute](#etl_task_attribute)、[etl_task_column](#etl_task_column)、[etl_task_table](#etl_task_table)、[etl_task_datax](#etl_task_datax)、[etl_task_shell](#etl_task_shell)、[etl_task_sql](#etl_task_sql)、[etl_topic](#etl_topic)、[etl_product](#etl_product)
- [DF 转换步骤与字段映射](#df-转换步骤与字段映射)：[etl_task_step](#etl_task_step)、[etl_task_step_attribute](#etl_task_step_attribute)、[etl_task_step_hop](#etl_task_step_hop)、[etl_task_step_join](#etl_task_step_join)、[etl_task_mapping](#etl_task_mapping)
- [调度与巡检](#调度与巡检)：[etl_schedule_job](#etl_schedule_job)、[etl_schedule_task](#etl_schedule_task)、[etl_schedule_relation](#etl_schedule_relation)、[etl_inspection](#etl_inspection)、[etl_inspection_detail](#etl_inspection_detail)、[etl_inspection_log](#etl_inspection_log)、[etl_inspection_report](#etl_inspection_report)
- [参数、消息与 SQL 配置](#参数消息与-sql-配置)：[etl_parameter](#etl_parameter)、[etl_config](#etl_config)、[etl_msg_source](#etl_msg_source)、[etl_msg_template](#etl_msg_template)、[etl_statistic_sql_config](#etl_statistic_sql_config)
- [血缘、指标口径与标签](#血缘指标口径与标签)：[etl_caliber_edge](#etl_caliber_edge)、[etl_caliber_node](#etl_caliber_node)、[etl_caliber_node_task](#etl_caliber_node_task)、[etl_indicator_caliber](#etl_indicator_caliber)、[etl_tag_analysis](#etl_tag_analysis)、[etl_tag_function_config](#etl_tag_function_config)、[etl_tag_relation](#etl_tag_relation)、[etl_tag_version](#etl_tag_version)
- Excel 导出涉及的非 etl 表：[datatransfer_job_run](#datatransfer_job_run)、[datatransfer_datasource](#datatransfer_datasource)、[datatransfer_cluster_manager](#datatransfer_cluster_manager)、[base_alertgroup](#base_alertgroup)、[base_worker_group](#base_worker_group)、[base_task_group](#base_task_group)

## 作业与任务核心

### etl_job

作业信息；主键 `(id, org_id)`，19 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_name | varchar(255) | 否 | — | 作业名称 |
| topic_id | bigint | 否 | — | 主题id |
| product_id | bigint | 否 | — | 产品id |
| target_datasource_id | bigint | 否 | — | 目标数据源id |
| target_schema_name | varchar(64) | 否 | — | schema名字 |
| source_datasource_id | bigint | 否 | — | 源端数据源id |
| source_schema_name | varchar(64) | 是 | — | — |
| source_sys_id | bigint | 是 | — | 源端系统id |
| source_sys_version | varchar(255) | 是 | — | 源端系统版本 |
| firm_id | bigint | 是 | — | 厂商id |
| release_state | integer | 否 | 0 | 上线、下线 |
| etl_type | integer | 否 | 0 | — |
| is_published | integer | 否 | 0 | 是否公版 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_job_share

作业共享（无表注释）；主键 `id`，6 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| job_id | bigint | 否 | — | — |
| org_id | bigint | 否 | — | — |
| share_org_id | bigint | 否 | — | — |
| create_time | timestamp | 是 | CURRENT_TIMESTAMP | — |
| create_by | varchar(64) | 是 | — | — |

### etl_task

任务信息；主键 `(id, org_id)`，20 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_name | varchar(255) | 否 | — | 任务名称 |
| task_type | varchar(64) | 否 | — | 任务类型代码；DF/DATAX/SHELL/FLINKSQL/SQL |
| table_id | bigint | 否 | — | etl_task_table.id |
| table_name | varchar(64) | 否 | — | 目标表名 |
| schema_name | varchar(64) | 是 | — | schema名字 |
| table_comment | varchar(255) | 是 | — | 目标表中文名 |
| source_datasource_id | bigint | 否 | — | 源端数据源id |
| target_datasource_id | bigint | 否 | — | 目标端数据源id |
| task_detail | text | 是 | — | 任务详细（SHELL 的脚本、SQL 的脚本、DF 转换 jsondetail 等） |
| release_state | integer | 否 | 0 | 上线、下线 |
| is_published | integer | 否 | 0 | 是否公版 |
| use_json | integer | 否 | 0 | 是否使用 json 文本存储 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |
| quality_rule | integer | 是 | 1 | — |

### etl_task_attribute

任务属性信息；主键 `(id, org_id)`，8 列。前后置 SQL 存于 `attribute_code` / `attribute_value`。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| order_no | integer | 否 | — | 执行顺序 |
| attribute_code | varchar(255) | 否 | — | 属性code；前后置sql 放这里 |
| attribute_value | text | 否 | — | 属性value |
| create_time | timestamp(6) | 是 | — | 创建时间 |

### etl_task_column

任务的列信息（源、目标表均包含）；主键 `(id, org_id)`，28 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | — | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| table_id | bigint | 否 | — | etl_task_table.id |
| table_name | varchar(64) | 否 | — | 表名 |
| column_name | varchar(255) | 否 | — | 字段名称 |
| column_comment | varchar(1024) | 是 | — | 字段注释 |
| column_alias | varchar(255) | 否 | — | 字段别名 |
| column_type | varchar(64) | 否 | — | 字段类型 |
| column_jdbc_type | integer | 否 | — | 字段类型（JDBC） |
| column_precision | integer | 否 | — | 字段长度 |
| column_scale | integer | 是 | — | 字段精度 |
| is_primarykey | integer | 否 | — | 主键标志 |
| auto_increment_1 | integer | 否 | — | 自增标志 |
| not_null | integer | 否 | — | 是否可空 |
| position | integer | 是 | — | 位置 |
| column_type_flink | varchar(64) | 是 | — | flink 对应的类型 |
| column_min | varchar(64) | 是 | — | 字段最小值 |
| column_max | varchar(64) | 是 | — | 字段最大值 |
| former_name | varchar(255) | 是 | — | 以前的名称 |
| analysis_node | text | 是 | — | 消息报文解析节点路径；kafka |
| analysis_node_map | text | 是 | — | 消息报文解析节点map；kafka |
| sort_number | integer | 是 | — | 消息报文排序 |
| checked | integer | 否 | — | 是否选中 |
| default_value | varchar(255) | 是 | — | 默认值 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_task_table

任务的表信息（源、目标均包含）；主键 `(id, org_id)`，27 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| table_group | varchar(64) | 否 | — | 表分组（source、target） |
| table_type | varchar(64) | 否 | — | 表类型（table、view） |
| table_name | varchar(255) | 否 | — | 表名 |
| table_alias | varchar(64) | 是 | — | 表别名 |
| schema_name | varchar(64) | 是 | — | schema名字 |
| table_comment | varchar(255) | 是 | — | 表中文名 |
| load_flag | integer | 否 | — | 抽取标志（1成功、0无、-1失败） |
| datasource_id | bigint | 否 | — | 数据源id(dbid) |
| model_sno | varchar(64) | 是 | — | 数据模型的sno |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |
| extend_param | varchar(900) | 是 | — | — |
| step_id | bigint | 是 | — | etl_task_step.id |
| has_child | integer | 是 | 1 | — |
| where_string | varchar(1200) | 是 | — | — |
| column_meta_status | varchar(16) | 是 | — | — |
| column_refresh_token | varchar(64) | 是 | — | — |
| column_refresh_lease_until | timestamp | 是 | — | — |
| column_refresh_error | varchar(1024) | 是 | — | — |
| column_refreshed_at | timestamp | 是 | — | — |
| column_refresh_error_detail | text | 是 | — | — |

### etl_task_datax

任务配置-datax；主键 `(id, org_id)`，15 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | etl_task.org_id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| source_ds_schema | varchar(255) | 是 | — | 源端数据源schema |
| limit_speed_byte | integer | 是 | — | 限流字节数 |
| limit_speed_record | integer | 是 | — | 限流记录数 |
| jvm_xms | integer | 是 | — | xms 虚拟机内存最小值 |
| jvm_xmx | integer | 是 | — | xmx 虚拟机内存最大值 |
| is_customize | integer | 否 | 0 | 是否自定义模板 |
| customize_json | text | 是 | — | 自定义json |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | — |

### etl_task_shell

任务配置-shell（cmd、bash），已合并至 `etl_task`；主键 `(id, org_id)`，9 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| shell_script | text | 是 | — | shell脚本 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_task_sql

任务配置-SQL；主键 `(id, org_id)`，12 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| datasource_id | bigint | 否 | — | 执行数据源id |
| sql_script | text | 是 | — | sql脚本 |
| sql_type | integer | 否 | — | sql类型（0：query / 1：non_query） |
| display_rows | integer | 是 | 10 | 显示行数 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_topic

主题表；主键 `id`，10 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| parent_id | bigint | 否 | — | 上级结点id |
| topic_code | varchar(64) | 是 | — | 主题代码 |
| topic_name | varchar(255) | 否 | — | 主题名称 |
| topic_type | varchar(64) | 否 | — | 主题类型：transfer、schedule、all |
| is_published | integer | 否 | 0 | 是否公版 |
| is_enable | integer | 否 | — | 是否启用 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_product

产品信息表；主键 `id`，8 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| product_code | varchar(255) | 否 | — | 产品代码 |
| product_name | varchar(255) | 否 | — | 产品名称 |
| is_published | integer | 否 | 0 | 是否公版 |
| is_enable | integer | 否 | — | 是否启用 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

## DF 转换步骤与字段映射

### etl_task_step

DF 转换 step-通用信息；主键 `(id, org_id)`，39 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| step_name | varchar(255) | 是 | — | 步骤名称 |
| step_code | varchar(64) | 是 | — | 步骤代码 |
| step_type | varchar(64) | 否 | — | 步骤类型 |
| source_type | varchar(64) | 是 | — | 数据库、kafka |
| datasource_id | bigint | 否 | — | 数据源id(dbid\msgid) |
| table_id | bigint | 否 | — | etl_task_table.id |
| schema_name | varchar(64) | 是 | — | schema名称 |
| table_name | varchar(255) | 是 | — | 表名 |
| logic_table_name | varchar(255) | 是 | — | 逻辑表名称；消息输入存在一张表对应多个物理表的情况 |
| table_alias | varchar(255) | 是 | — | 表别名 |
| dict_column | varchar(255) | 是 | — | 字典标识字段 |
| where_string | varchar(900) | 是 | — | 查询条件 |
| nested_sql | varchar(900) | 是 | — | 去重sql |
| event_time | varchar(255) | 是 | — | 事件时间列 |
| sql_script | text | 是 | — | SqlInput/ExecuteScript 的脚本 |
| template_key | varchar(64) | 是 | — | KafkaInput 消息模版key |
| topic_name | varchar(64) | 是 | — | KafkaInput 消息输入topic |
| parse_node | varchar(900) | 是 | — | 消息根节点 |
| source_node_type | varchar(255) | 是 | — | 来源结点类型 |
| lookup | varchar(64) | 是 | — | — |
| title | varchar(255) | 是 | — | — |
| is_main | integer | 否 | 0 | 是否主表 |
| cluster_id | bigint | 是 | — | 集群id |
| locations | varchar(900) | 是 | — | 坐标信息，json 格式 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |
| operate_type | varchar(60) | 是 | — | — |
| catalog_type | varchar(60) | 是 | — | — |
| bound_type | varchar(60) | 是 | — | — |
| kafka_table_id | bigint | 是 | — | — |
| is_all | integer | 是 | — | — |
| nlp_json | text | 是 | — | 用于存储 NLPInput 组件的 nlpJson 串内容 |
| target_db_name | varchar(255) | 是 | — | — |

### etl_task_step_attribute

DF 转换 step-属性信息；主键 `(id, org_id)`，8 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| task_id | bigint | 否 | — | etl_task.id |
| step_id | bigint | 否 | — | etl_task_step.id |
| order_no | integer | 否 | — | 执行顺序 |
| attribute_code | varchar(255) | 否 | — | 属性code；前后置sql 放这里 |
| attribute_value | text | 否 | — | 属性value |
| create_time | timestamp(6) | 是 | — | 创建时间 |

### etl_task_step_hop

DF 转换 step-连线信息；主键 `(id, org_id)`，7 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| from_step_id | bigint | 否 | 0 | etl_task_step.id；没有前置节点默认为 0 |
| to_step_id | bigint | 否 | — | etl_task_step.id |
| create_time | timestamp(6) | 否 | — | 创建时间 |

### etl_task_step_join

DF 转换 step-库表合并；主键 `(id, org_id)`，17 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| task_id | bigint | 否 | — | etl_task.id |
| step_id | bigint | 否 | — | etl_task_step.id |
| join_type | varchar(64) | 否 | — | 连接类型；left/right/inner join |
| condition_type | varchar(64) | 否 | — | 条件类型；def 正常字段关联；sql 脚本输入 |
| condition_relation | varchar(64) | 是 | — | 条件关系；<>=等 |
| left_step_id | bigint | 是 | — | etl_task_step.id |
| left_column_name | varchar(64) | 是 | — | 左字段代码 |
| left_map | varchar(255) | 是 | — | 左关联map |
| right_step_id | bigint | 是 | — | etl_task_step.id |
| right_column_name | varchar(64) | 是 | — | 右字段代码 |
| right_map | varchar(255) | 是 | — | 右关联map |
| condition_script | varchar(900) | 是 | — | 条件脚本 |
| order_no | integer | 否 | — | 渲染顺序 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| join_step_id | bigint | 是 | — | etl_task_step.id |

### etl_task_mapping

任务的映射信息；主键 `(id, org_id)`，20 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | — | 机构id |
| step_id | bigint | 否 | — | 任务id（step） |
| task_id | bigint | 否 | — | 任务id |
| target_table_id | varchar(255) | 否 | — | 目标表 |
| target_column_name | varchar(255) | 否 | — | 字段名称 |
| is_primarykey | integer | 否 | — | 主键标志 |
| lock_type | integer | 否 | — | 是否锁定 |
| source_type | varchar(64) | 否 | — | 源字段类型；field/fun |
| source_table_id | varchar(255) | 是 | — | 源表 |
| source_column_name | text | 是 | — | 源端字段名称 |
| source_column_alias | text | 是 | — | 源端字段别名 |
| source_column_type | varchar(255) | 是 | — | 源端字段长度；fun |
| source_column_precision | integer | 是 | — | 源表字段长度 |
| source_column_scale | integer | 是 | — | 源表字段精度 |
| is_del | integer | 否 | — | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| source_step_id | bigint | 是 | — | — |
| is_check | integer | 是 | 1 | — |

## 调度与巡检

### etl_schedule_job

调度作业信息；主键 `(id, org_id)`，41 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| job_id | bigint | 是 | — | etl_job.id；作业编排情况下可能为空 |
| execution_mode | varchar(64) | 否 | — | 执行模式（批流 STREAMING/BATCH） |
| schedule_type | integer | 否 | — | 调度类型；实时作业/普通作业/编排作业 |
| use_cron | integer | 否 | — | 是否可以添加 cron 命令 |
| name | varchar(255) | 是 | — | 名称 |
| topic_id | bigint | 是 | — | 主题id |
| product_id | bigint | 否 | — | 产品id |
| offset_time | varchar(255) | 是 | — | 时间位移；时间偏移 |
| timeout | integer | 是 | — | 超时告警时间（分钟） |
| execution_type | integer | 是 | — | 执行策略（串并行） |
| start_time | timestamp(6) | 是 | — | 开始时间 |
| end_time | timestamp(6) | 是 | — | 结束时间 |
| timezone_id | varchar(64) | 是 | — | 时区 |
| crontab | varchar(255) | 是 | — | cron表达式 |
| failure_strategy | integer | 否 | — | 失败策略（结束、继续） |
| release_state | integer | 否 | — | 上线、下线 |
| warning_type | integer | 否 | — | 通知策略 |
| warning_group_id | bigint | 是 | — | 告警组id |
| process_instance_priority | integer | 否 | — | 调度优先级 |
| worker_group | varchar(255) | 是 | — | 工作组 |
| tenant_code | varchar(255) | 是 | — | 租户 |
| environment_code | bigint | 是 | — | 环境编码 |
| work_cluster | bigint | 是 | 0 | df 工作集群/运行集群信息；可与 work_group 合并 |
| work_handler | varchar(255) | 是 | — | df 工作实例 |
| description | varchar(255) | 是 | — | 描述信息 |
| locations | varchar(900) | 是 | — | 坐标信息，json 格式 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |
| extend_params | varchar(900) | 是 | — | 扩展参数信息，json 格式 |
| task_priority | integer | 是 | — | 任务优先级（schedule_type=normal，use_cron=0） |
| task_group_id | bigint | 是 | — | 任务组id（base_task_group.id），同上条件 |
| task_group_priority | integer | 是 | — | 任务组内优先级，同上条件 |
| timeout_flag | integer | 是 | — | 是否超时告警，同上条件 |
| timeout_notify_strategy | integer | 是 | — | 超时策略（超时失败、超时告警），同上条件 |
| release_flag | integer | 是 | 0 | — |
| start_mode | varchar(64) | 是 | NULL::character varying | — |
| execute_state | integer | 否 | 0 | — |

### etl_schedule_task

调度任务信息；主键 `(id, org_id)`，38 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构代码 |
| schedule_job_id | bigint | 否 | — | etl_schedule_job.id |
| job_id | bigint | 否 | — | etl_job.id |
| task_id | bigint | 否 | — | etl_task.id |
| task_detail | text | 是 | — | 针对在调度做任务的维护 |
| name | varchar(255) | 是 | — | 名称 |
| description | text | 是 | — | 描述 |
| task_type | varchar(64) | 否 | — | 任务类型（shell/datax/java）；dataX、flinkSql、df-datatransfer 等 |
| task_execute_type | integer | 是 | — | 任务执行类型（batch/stream） |
| task_params | text | 是 | — | 任务参数信息 |
| flag | integer | 是 | — | 是否禁用 |
| is_cache | integer | 是 | — | 缓存执行 |
| task_priority | integer | 是 | — | 任务优先级 |
| worker_group | varchar(255) | 是 | — | 工作组 |
| environment_code | varchar(64) | 是 | — | 环境编码 |
| fail_retry_times | integer | 是 | — | 失败尝试次数 |
| fail_retry_interval | integer | 是 | — | 失败重试间隔时间 |
| timeout_flag | integer | 是 | — | 是否超时告警 |
| timeout_notify_strategy | integer | 是 | — | 超时策略（超时失败、超时告警） |
| timeout | integer | 是 | — | 超时时间 |
| delay_time | integer | 是 | — | 延时执行时间 |
| task_group_id | bigint | 是 | — | 任务组id（base_task_group.id） |
| task_group_priority | integer | 是 | — | 任务组内优先级 |
| cpu_quota | integer | 是 | — | cpu 限额 |
| memory_max | integer | 是 | — | 内存限额 |
| extend_params | varchar(255) | 是 | — | 扩展参数信息，json 格式 |
| locations | varchar(900) | 是 | — | 坐标信息，json 格式 |
| release_state | integer | 否 | — | 上线、下线 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |
| work_cluster | bigint | 是 | — | — |
| release_flag | integer | 是 | 0 | — |
| offset_time | varchar(255) | 是 | — | — |
| execute_state | integer | 否 | 0 | — |
| log_mode | integer | 是 | 0 | — |

### etl_schedule_relation

调度编排信息；主键 `(id, org_id)`，14 列。开始节点用 `pre_node_id=0` 表示；普通作业关联 `etl_schedule_task.id`，编排作业关联 `etl_schedule_job.id`。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| schedule_job_id | bigint | 否 | — | etl_schedule_job.id |
| node_type | varchar(64) | 否 | — | 节点类型（job/task） |
| pre_node_id | bigint | 否 | — | 前置节点（开始节点为 "0"） |
| pre_org_id | bigint | 否 | 0 | — |
| post_node_id | bigint | 否 | — | 后置节点 |
| post_org_id | bigint | 否 | 0 | — |
| condition_type | bigint | 是 | — | 条件类型 |
| condition_params | text | 是 | — | 条件参数 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_inspection

巡检配置（无表注释）；主键 `id`，9 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| org_id | bigint | 否 | — | — |
| title | varchar(512) | 是 | — | — |
| cron_tab | varchar(255) | 是 | — | — |
| is_enable | integer | 是 | — | — |
| is_del | integer | 是 | — | — |
| create_time | timestamp(6) | 是 | — | — |
| update_time | timestamp(6) | 是 | — | — |
| remark | varchar(512) | 是 | — | — |

### etl_inspection_detail

巡检明细（无表注释）；主键 `id`，8 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| org_id | bigint | 否 | — | — |
| schedule_job_id | bigint | 否 | — | — |
| schedule_task_id | bigint | 否 | — | — |
| is_del | integer | 是 | 0 | — |
| create_time | timestamp(6) | 是 | — | — |
| update_time | timestamp(6) | 是 | — | — |
| remark | varchar(512) | 是 | — | — |

### etl_inspection_log

巡检执行日志（无表注释）；主键 `id`，17 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| batch_no | varchar(255) | 否 | — | — |
| inspection_time | timestamp(6) | 否 | — | — |
| org_id | bigint | 否 | — | — |
| schedule_task_id | bigint | 否 | — | — |
| schedule_job_id | bigint | 否 | — | — |
| release_state | integer | 是 | — | — |
| execute_state | integer | 是 | — | — |
| execute_total | integer | 是 | — | — |
| success_cnt | integer | 是 | — | — |
| error_cnt | integer | 是 | — | — |
| stop_cnt | integer | 是 | — | — |
| inspection_state | integer | 是 | — | — |
| batch_total | integer | 否 | — | — |
| create_time | timestamp(6) | 是 | — | — |
| remark | varchar(255) | 是 | — | — |
| is_del | integer | 否 | 0 | — |

### etl_inspection_report

巡检报告（无表注释）；主键 `id`，11 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| batch_no | varchar(255) | 否 | — | — |
| org_id | bigint | 否 | — | — |
| report_level | integer | 是 | — | — |
| bussiness_id | bigint | 是 | — | — |
| report_content | text | 是 | — | — |
| is_send | integer | 否 | 0 | — |
| send_time | timestamp(6) | 是 | — | — |
| create_time | timestamp(6) | 是 | — | — |
| remark | varchar(255) | 是 | — | — |
| is_del | integer | 否 | 0 | — |

## 参数、消息与 SQL 配置

### etl_parameter

配置信息（系统级别、全局、院区、job、task）；主键 `(id, org_id)`，15 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| param_scope | varchar(64) | 否 | — | 参数范围（system、global、org、job、task） |
| job_id | bigint | 是 | — | etl_job.id |
| task_id | bigint | 是 | — | etl_task.id |
| param_key | varchar(255) | 否 | — | 参数键 |
| param_direct | varchar(64) | 是 | — | 参数方向（in、out） |
| param_type | varchar(64) | 是 | — | 参数类型（varchar、integer、long 等） |
| param_value | varchar(5000) | 否 | — | 参数值 |
| is_enable | integer | 否 | — | 是否启用 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | text | 是 | — | 备注 |
| param_category | varchar(64) | 是 | — | 变量类别 ODR/HDW/LAKE/ORG/DEFAULT |

### etl_config

偏好设置；主键 `(id, org_id)`，9 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| config_type | varchar(512) | 否 | — | job/task |
| config_key | varchar(64) | 否 | — | 变量名 |
| config_name | varchar(255) | 否 | — | 变量中文名 |
| config_value | varchar(255) | 否 | — | 变量默认值 |
| is_enable | integer | 否 | — | 是否启用 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |

### etl_msg_source

消息源管理；主键 `(id, org_id)`，20 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键 |
| org_id | bigint | 否 | — | 机构id |
| type | varchar(64) | 否 | — | 消息源类型 |
| ip | varchar(64) | 否 | — | ip地址 |
| port | integer | 是 | — | 端口 |
| topic_name | varchar(64) | 否 | — | 消息主题名称 |
| name | varchar(64) | 否 | — | 消息源名称 |
| alias | varchar(64) | 是 | — | 消息源别名 |
| user_name | varchar(64) | 是 | — | 消息中间件用户名 |
| password | varchar(64) | 是 | — | 消息中间件密码 |
| service_type | varchar(64) | 是 | — | SERVICE_TYPE |
| cluster_id | bigint | 否 | — | 数据集群id |
| consumer_json_config | varchar(900) | 是 | — | 消费者json配置 |
| producer_json_config | varchar(900) | 是 | — | 生产者json配置 |
| seq_no | integer | 是 | — | 排序号 |
| is_del | integer | 否 | 0 | 是否删除 |
| is_enable | integer | 否 | 0 | 是否启用 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 否 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_msg_template

消息模板；主键 `(id, org_id)`，14 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| org_id | bigint | 否 | 0 | 机构id |
| code | varchar(255) | 否 | — | 模板代码 |
| name | varchar(255) | 否 | — | 模板名称 |
| type | varchar(64) | 否 | — | 模板类型；json/xml |
| template_content | text | 否 | — | 模板内容 |
| success_replay | varchar(900) | 是 | — | 成功响应 |
| abnormal_replay | varchar(900) | 是 | — | 非正常响应 |
| is_enable | integer | 否 | — | 是否启用 |
| code_template | varchar(64) | 是 | — | 编码格式 |
| is_del | integer | 否 | 0 | 是否删除 |
| create_time | timestamp(6) | 否 | — | 创建时间 |
| update_time | timestamp(6) | 是 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |

### etl_statistic_sql_config

SQL配置表；主键 `id`，11 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | nextval('etl_statistic_sql_config_id_seq'::regclass) | 主键ID |
| org_id | bigint | 是 | — | 机构ID |
| config_key | varchar(64) | 是 | — | 配置键 |
| config_name | varchar(128) | 是 | — | 配置名称 |
| sql_template | text | 是 | — | SQL模板 |
| cache_ttl | integer | 是 | — | 缓存TTL(秒) |
| is_enabled | integer | 是 | — | 是否启用(1-启用，0-禁用) |
| remark | varchar(256) | 是 | — | 备注 |
| create_time | timestamp | 是 | — | 创建时间 |
| update_time | timestamp | 是 | — | 更新时间 |
| domain_code | varchar(64) | 是 | — | — |

## 血缘、指标口径与标签

### etl_caliber_edge

血缘边表；主键 `(id, org_id)`，9 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键 |
| org_id | bigint | 否 | — | 租户ID |
| indicator_caliber_id | bigint | 否 | — | 关联指标口径主表ID |
| source_caliber_node_id | bigint | 否 | — | 上游节点ID |
| target_caliber_node_id | bigint | 否 | — | 下游节点ID |
| is_del | smallint | 否 | 0 | 软删除标志：0=正常，1=已删除 |
| create_time | timestamp | 否 | CURRENT_TIMESTAMP | 创建时间 |
| update_time | timestamp | 否 | CURRENT_TIMESTAMP | 更新时间 |
| remark | varchar(512) | 是 | — | 备注 |

### etl_caliber_node

血缘节点表；主键 `(id, org_id)`，17 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键 |
| org_id | bigint | 否 | — | 租户ID |
| indicator_caliber_id | bigint | 否 | — | 关联指标口径主表ID |
| caliber_id | varchar(64) | 是 | — | 指标口径定义id |
| caliber_code | varchar(128) | 是 | — | 指标口径编码（冗余） |
| node_type | varchar(32) | 否 | — | 节点类型：ODS/HDW/DWD/DWS/ADS/CALIBER |
| model_id | varchar(64) | 是 | — | 数据模型ID |
| model_name | varchar(256) | 否 | — | 数据模型名称（表名） |
| locations | varchar(128) | 是 | — | 节点画布坐标，json格式 |
| is_del | smallint | 否 | 0 | 软删除标志：0=正常，1=已删除 |
| create_time | timestamp | 否 | CURRENT_TIMESTAMP | 创建时间 |
| update_time | timestamp | 否 | CURRENT_TIMESTAMP | 更新时间 |
| remark | varchar(512) | 是 | — | 备注 |
| model_comment | varchar(512) | 是 | — | 数据模型描述（中文名） |
| caliber_type | integer | 是 | 0 | 口径类型 |
| is_atom_caliber | integer | 是 | 0 | 是否原子口径：0=否，1=是 |
| node_source | integer | 是 | — | 节点来源：1=系统同步（原生配置），2=手动添加（用户拖拽） |

### etl_caliber_node_task

节点-任务关联表；主键 `(id, org_id)`，11 列。`task_id` 为空表示仅关联到 job 级别。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键 |
| org_id | bigint | 否 | — | 租户ID |
| indicator_caliber_id | bigint | 否 | — | 关联指标口径主表ID |
| caliber_code | varchar(128) | 否 | — | 指标口径编码（业务主键，冗余） |
| caliber_node_id | bigint | 否 | — | 关联节点ID |
| job_id | bigint | 否 | — | 关联作业ID |
| task_id | bigint | 是 | — | 关联任务ID（为空表示仅关联到job级别） |
| is_del | smallint | 否 | 0 | 软删除标志：0=正常，1=已删除 |
| create_time | timestamp | 否 | CURRENT_TIMESTAMP | 创建时间 |
| update_time | timestamp | 否 | CURRENT_TIMESTAMP | 更新时间 |
| remark | varchar(512) | 是 | — | 备注 |

### etl_indicator_caliber

指标口径主表；主键 `(id, org_id)`，13 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键 |
| org_id | bigint | 否 | — | 租户ID |
| caliber_id | varchar(64) | 否 | — | 指标口径数据库ID（来自指标管理系统） |
| caliber_code | varchar(512) | 否 | — | 指标口径编码（业务主键） |
| caliber_name | varchar(256) | 是 | — | 指标口径名称 |
| indicator_data_id | varchar(64) | 是 | — | 指标数据id |
| indicator_id | varchar(64) | 是 | — | 指标id |
| indicator_name | varchar(256) | 是 | — | 指标名称 |
| indicator_category_id | varchar(64) | 是 | — | 指标种类id |
| is_del | smallint | 否 | 0 | 软删除标志：0=正常，1=已删除 |
| create_time | timestamp | 否 | CURRENT_TIMESTAMP | 创建时间 |
| update_time | timestamp | 否 | CURRENT_TIMESTAMP | 更新时间 |
| remark | varchar(512) | 是 | — | 备注 |

### etl_tag_analysis

标签 SQL 各版本最新分析结果；主键 `(org_id, step_id, version_id)`，14 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| org_id | bigint | 否 | — | — |
| step_id | bigint | 否 | — | — |
| version_id | bigint | 否 | — | — |
| sql_hash | varchar(64) | 否 | — | — |
| analysis_request_id | varchar(128) | 否 | — | — |
| status | varchar(32) | 否 | — | — |
| selected_target | text | 是 | — | — |
| candidate_targets | text | 是 | — | — |
| structural_result | text | 是 | — | — |
| diagnostics | text | 是 | — | — |
| parser_version | varchar(64) | 是 | — | — |
| operator | varchar(128) | 是 | — | — |
| analyzed_at | timestamp | 是 | — | — |
| update_time | timestamp | 否 | — | — |

### etl_tag_function_config

标签值依赖重点函数全局配置；主键 `id`，6 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| function_name | varchar(255) | 否 | — | — |
| is_enabled | integer | 否 | 1 | — |
| remark | varchar(512) | 是 | — | — |
| create_time | timestamp | 否 | — | — |
| update_time | timestamp | 否 | — | — |

### etl_tag_relation

标签名称与目标 FLAG 字段关系，`org_id/schema_name/table_name` 一期仅预留；主键 `(id, org_id)`，10 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| org_id | bigint | 否 | — | — |
| schema_name | varchar(255) | 是 | — | — |
| table_name | varchar(255) | 是 | — | — |
| flag_column | varchar(255) | 否 | — | — |
| tag_name | varchar(255) | 否 | — | — |
| is_enabled | integer | 否 | 1 | — |
| create_time | timestamp | 否 | — | — |
| update_time | timestamp | 否 | — | — |
| remark | varchar(512) | 是 | — | — |

### etl_tag_version

标签 SQL 不可变历史版本；主键 `(id, org_id)`，16 列。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | — |
| org_id | bigint | 否 | — | — |
| job_id | bigint | 否 | — | — |
| task_id | bigint | 否 | — | — |
| step_id | bigint | 否 | — | — |
| version_no | integer | 否 | — | — |
| save_request_id | varchar(128) | 否 | — | — |
| sql_text | text | 否 | — | — |
| sql_hash | varchar(64) | 否 | — | — |
| dialect | varchar(32) | 是 | — | — |
| selected_target | text | 是 | — | — |
| selected_target_operator | varchar(128) | 是 | — | — |
| selected_target_time | timestamp | 是 | — | — |
| change_description | varchar(512) | 是 | — | — |
| operator | varchar(128) | 否 | — | — |
| create_time | timestamp | 否 | — | — |

## Excel 导出涉及的非 etl 表

以下 6 张表与作业 Excel 导出直接相关，但不在 `etl_*` 命名空间；sheet → 实体 → 表的依据见上文“作业导出 JSON ↔ 表模型”。这些表在库中大多没有列注释，“说明”列填写 Excel 表头或实体 `@ExcelProperty` 值。

### datatransfer_job_run

作业执行时间戳（增量时间窗口）；主键 `(id, org_id)`，22 列。对应 sheet `时间管理表`，22 列一一对应。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 主键id |
| module | varchar(32) | 是 | — | 模块 |
| job_id | bigint | 是 | — | 作业id |
| job_name | varchar(255) | 是 | — | 作业名称 |
| task_id | bigint | 是 | — | 任务id |
| task_name | varchar(255) | 是 | — | 任务名称 |
| lower_bound | bigint | 是 | — | 下限 |
| upper_bound | bigint | 是 | — | 上限 |
| main_table | varchar(64) | 是 | — | 主表 |
| main_column | varchar(32) | 是 | — | 主表字段 |
| main_column_type | varchar(32) | 是 | — | 主表字段类型 |
| create_by | varchar(255) | 是 | — | 创建人 |
| create_time | timestamp(6) | 是 | — | 创建时间 |
| update_by | varchar(255) | 是 | — | 更新人 |
| update_time | timestamp(6) | 是 | — | 更新时间 |
| remark | varchar(255) | 是 | — | 备注 |
| is_del | integer | 是 | — | 是否删除 |
| is_enable | integer | 是 | — | 是否启用 |
| org_id | bigint | 否 | 1 | 机构id（导出不出现） |
| start_ts | bigint | 是 | — | 开始时间戳 |
| end_ts | bigint | 是 | — | 结束时间戳 |
| scn_offset | varchar(128) | 是 | — | SCN偏移 |

### datatransfer_datasource

数据源管理；主键 `(datasource_id, org_id)`，30 列。对应 sheet `数据源`（导出 24 列；敏感与内部字段不导出）。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| datasource_id | bigint | 否 | — | 主键id |
| create_by | varchar(255) | 是 | — | 创建者 |
| create_time | timestamp(6) | 是 | — | 创建时间 |
| is_del | integer | 是 | — | 是否删除 |
| is_enable | integer | 是 | — | 是否启用 |
| remark | varchar(255) | 是 | — | 备注 |
| update_by | varchar(255) | 是 | — | 更新者 |
| update_time | timestamp(6) | 是 | — | 更新时间 |
| alias | varchar(54) | 是 | — | 数据源别名 |
| cluster_id | bigint | 是 | — | 集群id |
| db_class | varchar(10) | 是 | — | 数据源分类 |
| db_name | varchar(32) | 是 | — | 数据库名称 |
| ip | varchar | 是 | — | 数据库主机名、ip地址 |
| name | varchar(32) | 是 | — | 数据源名称 |
| org_id | bigint | 否 | 1 | 机构id（导出不出现） |
| password | varchar(255) | 是 | — | 数据库密码（导出不出现） |
| port | integer | 是 | — | 数据库端口 |
| readonly | integer | 是 | — | 只读 |
| seq_no | integer | 是 | — | 排序号 |
| service_type | varchar(255) | 是 | — | oracle服务类型 |
| type | varchar(16) | 是 | — | 数据源类型 |
| username | varchar(255) | 是 | — | 数据库用户名 |
| pdb_name | varchar(255) | 是 | — | oracle增加pdb_name的配置 |
| firm_id | bigint | 是 | — | 厂商ID |
| sys_id | bigint | 是 | — | 业务系统ID |
| id | bigint | 是 | — | — |
| property_key | varchar(512) | 是 | — | 扩展属性信息 |
| schema_json | text | 是 | — | Schema JSON串（导出不出现） |
| firm_id_tt | bigint | 是 | — | — |
| sys_id_tt | bigint | 是 | — | — |

### datatransfer_cluster_manager

服务器集群管理；主键 `(cluster_id, org_id)`，33 列。对应 sheet `集群`（导出 30 列，源码导出时清空密码字段）。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| cluster_id | bigint | 否 | — | 主键id |
| create_by | varchar(255) | 是 | — | 创建者 |
| create_time | timestamp(6) | 是 | — | 创建时间 |
| is_del | integer | 是 | — | 是否删除 |
| is_enable | integer | 是 | — | 是否启用 |
| remark | varchar(255) | 是 | — | 备注 |
| update_by | varchar(255) | 是 | — | 更新者 |
| update_time | timestamp(6) | 是 | — | 更新时间 |
| cluster_type | integer | 是 | — | 集群类型 |
| description | varchar(512) | 是 | — | 集群描述 |
| is_default | integer | 是 | — | 是否默认 |
| label | varchar(64) | 是 | — | 集群标签 |
| name | varchar(255) | 是 | — | 集群名称 |
| org_id | bigint | 否 | 1 | 机构id（导出不出现） |
| rest_address | varchar(64) | 是 | — | 集群地址 |
| rest_port | integer | 否 | — | 集群端口 |
| rest_accounts | varchar(255) | 是 | — | REST账户 |
| rest_password | varchar(255) | 是 | — | REST密码（导出清空） |
| host_resource_type | varchar(255) | 是 | — | 主机资源类型 |
| host_accounts | varchar(255) | 是 | — | 账户 |
| host_password | varchar(255) | 是 | — | 主机密码（导出清空） |
| remote_protocol | varchar(64) | 是 | — | 远程协议 |
| ssh_port | integer | 是 | — | SSH端口 |
| install_directory | varchar(512) | 是 | — | 安装位置 |
| os_name | varchar(64) | 是 | — | 操作系统名称 |
| os_version | varchar(64) | 是 | — | 操作系统版本 |
| extra_info | varchar(1024) | 是 | — | extra_info |
| srv_type | varchar(10) | 是 | — | srv_type |
| flink_install_directory | varchar(512) | 是 | — | flink安装文件夹 |
| rest_route | varchar(8) | 是 | — | rest_route |
| gateway_port | integer | 是 | — | gateway_port |
| is_monitor | varchar(2) | 是 | — | 导出不出现 |
| flink_deploy_type | varchar(2) | 是 | — | 导出不出现 |

### base_alertgroup

告警组；主键 `id`，7 列。对应 sheet `告警组`，说明取自实体 `AlertGroup` 的 `@ExcelProperty`。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 告警组id |
| alert_instance_ids | varchar(255) | 是 | NULL::character varying | 告警实例ID数组 |
| create_user_id | bigint | 是 | — | 创建用户ID |
| group_name | varchar(255) | 是 | NULL::character varying | 告警组名称 |
| description | varchar(255) | 是 | NULL::character varying | 告警组描述 |
| create_time | timestamp(6) | 是 | — | 创建时间 |
| update_time | timestamp(6) | 是 | — | 修改时间 |

### base_worker_group

工作组；主键 `id`，7 列。对应 sheet `工作组`；实体 `WorkerGroup.systemDefault` 标注 `@TableField(exist=false)`，只出现在导出 sheet，不落库。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 工作组id |
| name | varchar(255) | 否 | — | 工作组名称 |
| addr_list | text | 是 | — | 工作组地址 |
| create_time | timestamp(6) | 是 | — | 创建时间 |
| update_time | timestamp(6) | 是 | — | 修改时间 |
| description | text | 是 | — | 描述 |
| other_params_json | text | 是 | — | 其他参数 |

### base_task_group

任务组；主键 `id`，10 列。对应 sheet `任务组`，说明取自实体 `TaskGroup` 的 `@ExcelProperty`。

| 字段 | 类型 | 可空 | 默认值 | 说明 |
|---|---|---|---|---|
| id | bigint | 否 | — | 任务组ID |
| name | varchar(255) | 是 | NULL::character varying | 任务组名称 |
| description | varchar(255) | 是 | NULL::character varying | 任务组 |
| group_size | integer | 否 | — | 任务组大小 |
| project_code | bigint | 是 | '0'::bigint | 项目编码 |
| use_size | integer | 是 | 0 | 使用大小 |
| user_id | bigint | 是 | — | 用户ID |
| status | integer | 是 | 1 | 状态 |
| create_time | timestamp(6) | 是 | — | 创建时间 |
| update_time | timestamp(6) | 是 | — | 修改时间 |

