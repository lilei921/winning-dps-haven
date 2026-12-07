# PERSONAL_IDENTITY · 个人身份信息

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `PERSONAL_IDENTITY` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 9 |
| DF 主键标志 | `PERSONAL_IDENTITY_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 PERSONAL_IDENTITY_ID 标识个人身份记录，包含身份类别、身份号码及启用标志。

person_identity 主表；个人标识和身份号码直接映射，MODIFIED_AT 用于增量。

相关模型：[PERSON](PERSON.md)、[person_identity](../../../../../../04-models/hdw/person_identity.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `PERSONAL_IDENTITY_ID` | NUMERIC | 19 | 0 | 是 | 是 | 个人身份记录标识 |
| 1 | `PERSON_ID` | NUMERIC | 19 | 0 | 否 | 是 | 个人标识 |
| 2 | `IDENTITY_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 身份·类型·编码 |
| 3 | `IDENTITY_NO` | VARCHAR | 64 | 0 | 否 | 否 | 身份号码 |
| 4 | `ENABLED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 启用·标志 |
| 5 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 6 | `IS_DEL` | SMALLINT | 5 | 0 | 否 | 是 | 删除标志 |
| 7 | `CREATED_AT` | TIMESTAMP | 23 | 3 | 否 | 是 | 创建时间 |
| 8 | `MODIFIED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 修改时间 |

## 待核实事项

身份类别的业务枚举、启用标志含义及唯一性待核实；不等同于证件表。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person_identity`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。
