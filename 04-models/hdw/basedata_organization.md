# basedata_organization

> HDW 侧表结构快照，从 DF 作业 JSON 提取；**DF 作业快照，待核实**。
> 仅代表该作业已导出的字段，不等同数据库完整结构或已评审的正式标准模型。

## 基本信息

| 项目 | 内容 |
| --- | --- |
| 所属仓库 | HDW |
| 数据库类型 | Greenplum（PostgreSQL） |
| 登记数据库 | `HOSPITAL_HDW_GA2604`（作业数据源登记，非核实结果） |
| Schema | `public` |
| 表名 | `basedata_organization` |
| 表说明 | —（来源未提供） |
| 适用版本 | 未标明（作业的 V1.0 为 WiNEX 源系统版本，不代表 HDW 模型版本） |
| 作业角色 | HDW 辅助输入表 |
| 快照状态 | DF 作业快照，待核实 |

## 字段清单

共 44 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值，故不记录；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 说明 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `id` | VARCHAR | 255 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 1 | `code_system_id` | VARCHAR | 255 | 0 | 否 | 是 | 否 | —（来源未提供） |
| 2 | `code_system_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 3 | `code_system_name` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 4 | `parent_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 5 | `unified_social_credit_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 6 | `code` | VARCHAR | 255 | 0 | 否 | 是 | 否 | —（来源未提供） |
| 7 | `name` | VARCHAR | 255 | 0 | 否 | 是 | 否 | —（来源未提供） |
| 8 | `short_name` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 9 | `pinyin` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 10 | `wubi` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 11 | `brief_introduction` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 12 | `address_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 13 | `address` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 14 | `establishment_date` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 15 | `telephone_no` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 16 | `official_website` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 17 | `legal_representative` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 18 | `legal_representative_idcard_type` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 19 | `legal_representative_idcard_no` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 20 | `economic_category` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 21 | `health_institution_category` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 22 | `classification_management_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 23 | `subordination_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 24 | `hospital_classification` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 25 | `hospital_classification_level` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 26 | `created_by` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 27 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 28 | `updated_by` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 29 | `updated_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 30 | `is_del` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 31 | `is_institution` | VARCHAR | 1 | 0 | 否 | 是 | 否 | —（来源未提供） |
| 32 | `is_mapping_done` | VARCHAR | 1 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 33 | `is_valueset_done` | VARCHAR | 1 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 34 | `is_master_done` | VARCHAR | 1 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 35 | `district_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 36 | `district_name` | VARCHAR | 256 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 37 | `county_medical_community_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 38 | `county_medical_community_name` | VARCHAR | 256 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 39 | `grassroots_flag` | VARCHAR | 10 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 40 | `org_sort` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 41 | `is_county_medical_community` | VARCHAR | 10 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 42 | `mdm_oid` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 43 | `parent_mdm_oid` | VARCHAR | 255 | 0 | 否 | 否 | 否 | —（来源未提供） |

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794608394241`：Task `person_address`（`task_id=268879443917160449`），table_group=SOURCE，字段 `etl_task_column.table_id=462794608394241`
- `etl_task_table.id=462794612858881`：Task `person_contact`（`task_id=268893739715805185`），table_group=SOURCE，字段 `etl_task_column.table_id=462794612858881`
- `etl_task_table.id=462794615037953`：Task `person_identification`（`task_id=311919017009297408`），table_group=SOURCE，字段 `etl_task_column.table_id=462794615037953`
- `etl_task_table.id=462794617270273`：Task `person_identity`（`task_id=311922614044407808`），table_group=SOURCE，字段 `etl_task_column.table_id=462794617270273`
- `etl_task_table.id=462794622480385`：Task `person`（`task_id=268865523863279616`），table_group=SOURCE，字段 `etl_task_column.table_id=462794622480385`
- 字段行数与去重：44 / 44 / 44 / 44 / 44 行，去重后 44 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
