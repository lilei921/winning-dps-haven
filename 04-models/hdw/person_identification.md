# person_identification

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
| 适用版本 | 未标明（作业的 V1.0 为 WiNEX 源系统版本，不代表 HDW 模型版本） |
| 作业角色 | 目标表 |
| 快照状态 | DF 作业快照，待核实 |

## 字段清单

共 23 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值，故不记录；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 说明 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `personal_identification_id` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 1 | `person_id` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 2 | `pat_scope_id` | SMALLINT | 5 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 3 | `idcard_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 4 | `idcard_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 5 | `idcard_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 6 | `idcard_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 7 | `identification_source_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 8 | `identification_source_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 9 | `identification_source_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 10 | `identification_expired_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 11 | `hospital_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 12 | `sys_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 13 | `is_del` | SMALLINT | 5 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 14 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 15 | `modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 16 | `is_sync` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 17 | `local_created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 18 | `local_modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 19 | `source_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 20 | `local_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 21 | `sys_data_source` | VARCHAR | 32 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 22 | `hosp_scope_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794613469184`：Task `person_identification`（`task_id=311919017009297408`），table_group=TARGET，字段 `etl_task_column.table_id=462794613469184`
- 字段行数与去重：23 行，去重后 23 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
