# BIZ_ROLE_CONTACT · 业务角色联系人

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `BIZ_ROLE_CONTACT` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 16 |
| DF 主键标志 | `BIZ_ROLE_CONTACT_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 BIZ_ROLE_CONTACT_ID 标识业务角色下联系人记录，包含姓名、关系、联系方式类型、性别、出生信息等。

person_contact 按 ROLE.BIZ_ROLE_ID、HOSPITAL_SOID 左连接本表；SQL 条件 BIZ_ROLE_CONTACT.IS_DEL=0；目标 contact_name 和关系编码使用本表。

相关模型：[ROLE](ROLE.md)、[person_contact](../../../../../../04-models/hdw/person_contact.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `BIZ_ROLE_CONTACT_ID` | NUMERIC | 19 | 0 | 是 | 是 | 业务角色联系人标识 |
| 1 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 是 | 业务角色标识 |
| 2 | `CONTACT_RELATIONSHIP_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 联系人/联系·关系·编码 |
| 3 | `CONTACT_TYPE_CODES` | NVARCHAR | 1024 | 0 | 否 | 否 | 联系人/联系·类型·编码集合 |
| 4 | `PINYIN` | VARCHAR | 64 | 0 | 否 | 否 | 拼音 |
| 5 | `WUBI` | VARCHAR | 64 | 0 | 否 | 否 | 五笔 |
| 6 | `CONTACT_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 联系人/联系·名称 |
| 7 | `GENDER_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 性别·编码 |
| 8 | `BIRTH_DATE` | DATE | 10 | 0 | 否 | 否 | 出生·日期 |
| 9 | `BIRTH_TIME` | VARCHAR | 10 | 0 | 否 | 否 | 出生·时间 |
| 10 | `DEFAULT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 默认·标志 |
| 11 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 12 | `IS_DEL` | SMALLINT | 5 | 0 | 否 | 是 | 删除标志 |
| 13 | `CREATED_AT` | TIMESTAMP | 23 | 3 | 否 | 是 | 创建时间 |
| 14 | `MODIFIED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 修改时间 |
| 15 | `AGE` | NVARCHAR | 32 | 0 | 否 | 否 | 年龄 |

## 待核实事项

联系人数量、默认记录取法、删除标志实际枚举及关联基数待核实。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person_contact`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。
