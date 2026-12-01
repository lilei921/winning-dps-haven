# person_contact

> HDW 侧表结构快照，从 DF 作业 JSON 提取；**DF 作业快照，待核实**。
> 仅代表该作业已导出的字段，不等同数据库完整结构或已评审的正式标准模型。

## 基本信息

| 项目 | 内容 |
| --- | --- |
| 所属仓库 | HDW |
| 数据库类型 | Greenplum（PostgreSQL） |
| 登记数据库 | `HOSPITAL_HDW_GA2604`（作业数据源登记，非核实结果） |
| Schema | `public` |
| 表名 | `person_contact` |
| 表说明 | C.11.9.01.01.1.005 个人联系方式 #PERSONAL_TELECOM# |
| 适用版本 | 未标明（作业的 V1.0 为 WiNEX 源系统版本，不代表 HDW 模型版本） |
| 作业角色 | 目标表 |
| 快照状态 | DF 作业快照，待核实 |

## 字段清单

共 45 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值，故不记录；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 说明 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `personal_telecom_id` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 1 | `person_id` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 2 | `pat_scope_id` | SMALLINT | 5 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 3 | `contact_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 4 | `contact_relationship_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 5 | `contact_relationship_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 6 | `contact_relationship_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 7 | `addr_country_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 8 | `addr_country_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 9 | `addr_country_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 10 | `addr_province_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 11 | `addr_province_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 12 | `addr_province_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 13 | `addr_city_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 14 | `addr_city_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 15 | `addr_city_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 16 | `addr_county_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 17 | `addr_county_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 18 | `addr_county_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 19 | `addr_town_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 20 | `addr_town_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 21 | `addr_town_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 22 | `addr_village` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 23 | `addr_house_no` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 24 | `postal_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 25 | `postal_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 26 | `postal_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 27 | `addr_detail` | VARCHAR | 1024 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 28 | `contact_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 29 | `contact_desc` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 30 | `contact_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 31 | `default_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 32 | `enabled_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 33 | `hospital_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 34 | `sys_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 35 | `is_del` | SMALLINT | 5 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 36 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 37 | `modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 38 | `is_sync` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 39 | `local_created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 40 | `local_modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 41 | `source_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 42 | `local_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 43 | `sys_data_source` | VARCHAR | 32 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 44 | `hosp_scope_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794609418240`：Task `person_contact`（`task_id=268893739715805185`），table_group=TARGET，字段 `etl_task_column.table_id=462794609418240`
- 字段行数与去重：45 行，去重后 45 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
