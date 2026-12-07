# basedata_organization · 机构基础数据辅助表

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
| 适用版本 | 未标明（作业原登记 V1.0，源模型已统一归入 WiNEX v6.0，不代表 HDW 模型版本） |
| 作业角色 | HDW 辅助输入表 |
| 快照状态 | DF 作业快照，待核实 |

## 模型解读

机构基础数据，包含机构标识、编码体系、上级机构、分类、地址及主数据相关属性；id 为快照主键标志。

五个 Task 均读取该 HDW 表；医院标识映射使用 basedataorganization 函数并带 is_del=="0" 条件。

相关模型：[person_address](person_address.md)、[person_contact](person_contact.md)、[person_identification](person_identification.md)、[person_identity](person_identity.md)、[person](person.md)。

## 字段清单

共 44 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值；说明列为基于字段命名的初步中文释义，非正式字段注释，默认值未导出；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 初步释义 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `id` | VARCHAR | 255 | 0 | 是 | 是 | 否 | 标识 |
| 1 | `code_system_id` | VARCHAR | 255 | 0 | 否 | 是 | 否 | 编码体系·标识 |
| 2 | `code_system_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 编码体系·编码 |
| 3 | `code_system_name` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 编码体系·名称 |
| 4 | `parent_id` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 上级·标识 |
| 5 | `unified_social_credit_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 统一社会信用代码 |
| 6 | `code` | VARCHAR | 255 | 0 | 否 | 是 | 否 | 编码 |
| 7 | `name` | VARCHAR | 255 | 0 | 否 | 是 | 否 | 名称 |
| 8 | `short_name` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 简称 |
| 9 | `pinyin` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 拼音 |
| 10 | `wubi` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 五笔 |
| 11 | `brief_introduction` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 简介 |
| 12 | `address_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 地址·编码 |
| 13 | `address` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 地址 |
| 14 | `establishment_date` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 成立日期 |
| 15 | `telephone_no` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 电话·号码/代码 |
| 16 | `official_website` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 官方网站 |
| 17 | `legal_representative` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 法定代表人 |
| 18 | `legal_representative_idcard_type` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 法定代表人·证件·类型 |
| 19 | `legal_representative_idcard_no` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 法定代表人·证件号码 |
| 20 | `economic_category` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 经济类型 |
| 21 | `health_institution_category` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 卫生机构类别 |
| 22 | `classification_management_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 分类管理·编码 |
| 23 | `subordination_code` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 隶属关系·编码 |
| 24 | `hospital_classification` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 医院分类 |
| 25 | `hospital_classification_level` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 医院分类等级 |
| 26 | `created_by` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 创建人 |
| 27 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 创建时间 |
| 28 | `updated_by` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 更新人 |
| 29 | `updated_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 更新时间 |
| 30 | `is_del` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 删除标志 |
| 31 | `is_institution` | VARCHAR | 1 | 0 | 否 | 是 | 否 | 机构标志 |
| 32 | `is_mapping_done` | VARCHAR | 1 | 0 | 否 | 否 | 否 | 映射完成标志 |
| 33 | `is_valueset_done` | VARCHAR | 1 | 0 | 否 | 否 | 否 | 值域完成标志 |
| 34 | `is_master_done` | VARCHAR | 1 | 0 | 否 | 否 | 否 | 主数据完成标志 |
| 35 | `district_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 行政区划·编码 |
| 36 | `district_name` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 行政区划·名称 |
| 37 | `county_medical_community_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 县域医共体·编码 |
| 38 | `county_medical_community_name` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 县域医共体·名称 |
| 39 | `grassroots_flag` | VARCHAR | 10 | 0 | 否 | 否 | 否 | 基层·标志 |
| 40 | `org_sort` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 机构排序 |
| 41 | `is_county_medical_community` | VARCHAR | 10 | 0 | 否 | 否 | 否 | 县域医共体标志 |
| 42 | `mdm_oid` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 主数据OID |
| 43 | `parent_mdm_oid` | VARCHAR | 255 | 0 | 否 | 否 | 否 | 上级·主数据OID |

## 待核实事项

机构编码匹配键、机构范围、父子关系及函数行为待核实；不以导出快照断定正式约束。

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
