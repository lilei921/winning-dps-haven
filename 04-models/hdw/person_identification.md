# person_identification · 个人证件信息

> HDW 侧表结构快照，从 DF 作业 JSON 提取；**DF 作业快照，待核实**。
> 仅代表该作业已导出的字段，不等同数据库完整结构或已评审的正式标准模型。

## 基本信息

| 项目 | 内容 |
| --- | --- |
| 所属仓库 | HDW |
| 数据库类型 | Greenplum（PostgreSQL） |
| 登记数据库 | `HOSPITAL_HDW_GA2604`（作业数据源登记，非核实结果） |
| Schema | `public` |
| 表名 | `person_identification` |
| 表说明 | —（来源未提供） |
| 适用版本 | 未标明（作业原登记 V1.0，源模型已统一归入 WiNEX v6.0，不代表 HDW 模型版本） |
| 作业角色 | 目标表 |
| 快照状态 | DF 作业快照，待核实 |

## 模型解读

标准个人证件记录；快照主键标志为 personal_identification_id、hospital_soid、sys_soid。

来自 PERSONAL_IDENTIFICATION；证件号直接映射，包含证件类型、来源与到期时间。

相关模型：[person](person.md)、[PERSONAL_IDENTIFICATION](../../03-sources/his/winning/winex/v6.0/models/PERSONAL_IDENTIFICATION.md)、[VALUE_SET](../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md)、[basedata_organization](basedata_organization.md)、[value_mapping](value_mapping.md)。

## 字段清单

共 23 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值；说明列为基于字段命名的初步中文释义，非正式字段注释，默认值未导出；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 初步释义 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `personal_identification_id` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 个人证件标识 |
| 1 | `person_id` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 个人标识 |
| 2 | `pat_scope_id` | SMALLINT | 5 | 0 | 否 | 否 | 否 | 患者范围标识（语义待核实） |
| 3 | `idcard_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件·类型·编码 |
| 4 | `idcard_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件·类型·号码/代码 |
| 5 | `idcard_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 证件·类型·名称 |
| 6 | `idcard_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件号码 |
| 7 | `identification_source_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件来源·编码 |
| 8 | `identification_source_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件来源·号码/代码 |
| 9 | `identification_source_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 证件来源·名称 |
| 10 | `identification_expired_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 证件到期时间 |
| 11 | `hospital_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 医院SOID（标识体系待核实） |
| 12 | `sys_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 来源系统SOID（标识体系待核实） |
| 13 | `is_del` | SMALLINT | 5 | 0 | 否 | 否 | 否 | 删除标志 |
| 14 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 创建时间 |
| 15 | `modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 修改时间 |
| 16 | `is_sync` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 同步标志 |
| 17 | `local_created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 本地创建时间 |
| 18 | `local_modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 本地修改时间 |
| 19 | `source_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 源表创建时间相关字段（语义待核实） |
| 20 | `local_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 本地表创建时间相关字段（语义待核实） |
| 21 | `sys_data_source` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 系统数据来源 |
| 22 | `hosp_scope_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 医院范围SOID（语义待核实） |

## 待核实事项

证件类型与有效性业务规则、主证件选择及复合键需确认。
本案例的 23 条映射记录覆盖目标字段，2 条未提供 source_column_name（`local_created_at`、`local_modified_at`）；不能据此断言实际写入为空。字段转换和执行配置以原 Job 为准。

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794613469184`：Task `person_identification`（`task_id=311919017009297408`），table_group=TARGET，字段 `etl_task_column.table_id=462794613469184`
- 字段行数与去重：23 行，去重后 23 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
