# person_contact · 个人联系方式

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
| 适用版本 | 未标明（作业原登记 V1.0，源模型已统一归入 WiNEX v6.0，不代表 HDW 模型版本） |
| 作业角色 | 目标表 |
| 快照状态 | DF 作业快照，待核实 |

## 模型解读

标准个人联系方式记录；快照主键标志为 personal_telecom_id、hospital_soid、sys_soid。

主表 PERSONAL_TELECOM，关联 ROLE、BIZ_ROLE_CONTACT 获取联系人姓名及关系编码；关系编码经 valueMapping。

相关模型：[person](person.md)、[VALUE_SET](../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md)、[PERSONAL_TELECOM](../../03-sources/his/winning/winex/v6.0/models/PERSONAL_TELECOM.md)、[BIZ_ROLE_CONTACT](../../03-sources/his/winning/winex/v6.0/models/BIZ_ROLE_CONTACT.md)、[ROLE](../../03-sources/his/winning/winex/v6.0/models/ROLE.md)、[basedata_organization](basedata_organization.md)、[value_mapping](value_mapping.md)。

## 字段清单

共 45 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值；说明列为基于字段命名的初步中文释义，非正式字段注释，默认值未导出；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 初步释义 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `personal_telecom_id` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 个人通信标识 |
| 1 | `person_id` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 个人标识 |
| 2 | `pat_scope_id` | SMALLINT | 5 | 0 | 否 | 否 | 否 | 患者范围标识（语义待核实） |
| 3 | `contact_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 联系人/联系·名称 |
| 4 | `contact_relationship_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 联系人/联系·关系·编码 |
| 5 | `contact_relationship_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 联系人/联系·关系·号码/代码 |
| 6 | `contact_relationship_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 联系人/联系·关系·名称 |
| 7 | `addr_country_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·国家·编码 |
| 8 | `addr_country_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·国家·号码/代码 |
| 9 | `addr_country_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·国家·名称 |
| 10 | `addr_province_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·省·编码 |
| 11 | `addr_province_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·省·号码/代码 |
| 12 | `addr_province_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·省·名称 |
| 13 | `addr_city_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·市·编码 |
| 14 | `addr_city_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·市·号码/代码 |
| 15 | `addr_city_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·市·名称 |
| 16 | `addr_county_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·区县·编码 |
| 17 | `addr_county_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·区县·号码/代码 |
| 18 | `addr_county_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·区县·名称 |
| 19 | `addr_town_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·乡镇·编码 |
| 20 | `addr_town_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 地址·乡镇·号码/代码 |
| 21 | `addr_town_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·乡镇·名称 |
| 22 | `addr_village` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·村 |
| 23 | `addr_house_no` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 地址·门牌号 |
| 24 | `postal_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 邮政·编码 |
| 25 | `postal_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 邮政·号码/代码 |
| 26 | `postal_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 邮政·名称 |
| 27 | `addr_detail` | VARCHAR | 1024 | 0 | 否 | 否 | 否 | 地址·详细信息 |
| 28 | `contact_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 联系人/联系·编码 |
| 29 | `contact_desc` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 联系人/联系·描述 |
| 30 | `contact_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 联系号码 |
| 31 | `default_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 默认·标志 |
| 32 | `enabled_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 启用·标志 |
| 33 | `hospital_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 医院SOID（标识体系待核实） |
| 34 | `sys_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 来源系统SOID（标识体系待核实） |
| 35 | `is_del` | SMALLINT | 5 | 0 | 否 | 否 | 否 | 删除标志 |
| 36 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 创建时间 |
| 37 | `modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 修改时间 |
| 38 | `is_sync` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 同步标志 |
| 39 | `local_created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 本地创建时间 |
| 40 | `local_modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 本地修改时间 |
| 41 | `source_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 源表创建时间相关字段（语义待核实） |
| 42 | `local_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 本地表创建时间相关字段（语义待核实） |
| 43 | `sys_data_source` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 系统数据来源 |
| 44 | `hosp_scope_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 医院范围SOID（语义待核实） |

## 待核实事项

多个地址字段未配置源表达式；角色及联系人左连接可能放大行数，需验证目标键重复，不把未配置等同于实际 NULL。
本案例的 45 条映射记录覆盖目标字段，22 条未提供 source_column_name（`addr_country_code`、`addr_country_no`、`addr_country_name`、`addr_province_code`、`addr_province_no`、`addr_province_name`、`addr_city_code`、`addr_city_no`、`addr_city_name`、`addr_county_code`、`addr_county_no`、`addr_county_name`、`addr_town_code`、`addr_town_no`、`addr_town_name`、`addr_village`、`addr_house_no`、`postal_code`、`postal_no`、`postal_name`、`addr_detail`、`sys_data_source`）；不能据此断言实际写入为空。字段转换和执行配置以原 Job 为准。

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794609418240`：Task `person_contact`（`task_id=268893739715805185`），table_group=TARGET，字段 `etl_task_column.table_id=462794609418240`
- 字段行数与去重：45 行，去重后 45 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
