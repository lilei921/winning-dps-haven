# value_mapping · 值域映射辅助表

> HDW 侧表结构快照，从 DF 作业 JSON 提取；**DF 作业快照，待核实**。
> 仅代表该作业已导出的字段，不等同数据库完整结构或已评审的正式标准模型。

## 基本信息

| 项目 | 内容 |
| --- | --- |
| 所属仓库 | HDW |
| 数据库类型 | Greenplum（PostgreSQL） |
| 登记数据库 | `HOSPITAL_HDW_GA2604`（作业数据源登记，非核实结果） |
| Schema | `public` |
| 表名 | `value_mapping` |
| 表说明 | —（来源未提供） |
| 适用版本 | 未标明（作业原登记 V1.0，源模型已统一归入 WiNEX v6.0，不代表 HDW 模型版本） |
| 作业角色 | HDW 辅助输入表 |
| 快照状态 | DF 作业快照，待核实 |

## 模型解读

源系统/源值与目标系统/目标值之间的映射关系，含领域、机构及编码体系维度。快照无主键标志。

五个 Task 均读取该 HDW 表；valueMapping 函数在实际表达式中使用 source_sys_id、code_system_id 条件，并按需求返回 target_id、target_name 等字段。

相关模型：[person_address](person_address.md)、[person_contact](person_contact.md)、[person_identification](person_identification.md)、[person_identity](person_identity.md)、[person](person.md)。

## 字段清单

共 12 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值；说明列为基于字段命名的初步中文释义，非正式字段注释，默认值未导出；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 初步释义 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `source_sys_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 源系统标识 |
| 1 | `source_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 源值标识 |
| 2 | `source_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 源代码 |
| 3 | `source_name` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 源名称 |
| 4 | `target_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 目标值标识 |
| 5 | `target_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 目标代码 |
| 6 | `target_name` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 目标名称 |
| 7 | `target_sys_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 目标系统标识 |
| 8 | `domain_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 领域·标识 |
| 9 | `org_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 机构标识 |
| 10 | `code_system_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 编码体系·标识 |
| 11 | `src_code_system_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 源端·编码体系·标识 |

## 待核实事项

映射唯一键、优先级、未匹配处理及实际函数行为待核实；不能假定 source_id 全局唯一。

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794608214017`：Task `person_address`（`task_id=268879443917160449`），table_group=SOURCE，字段 `etl_task_column.table_id=462794608214017`
- `etl_task_table.id=462794613272577`：Task `person_contact`（`task_id=268893739715805185`），table_group=SOURCE，字段 `etl_task_column.table_id=462794613272577`
- `etl_task_table.id=462794615586817`：Task `person_identification`（`task_id=311919017009297408`），table_group=SOURCE，字段 `etl_task_column.table_id=462794615586817`
- `etl_task_table.id=462794617663489`：Task `person_identity`（`task_id=311922614044407808`），table_group=SOURCE，字段 `etl_task_column.table_id=462794617663489`
- `etl_task_table.id=462794622251009`：Task `person`（`task_id=268865523863279616`），table_group=SOURCE，字段 `etl_task_column.table_id=462794622251009`
- 字段行数与去重：12 / 12 / 12 / 12 / 12 行，去重后 12 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
