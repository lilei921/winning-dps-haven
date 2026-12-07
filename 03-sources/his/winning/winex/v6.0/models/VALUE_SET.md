# VALUE_SET · 源系统值域字典

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `VALUE_SET` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 16 |
| DF 主键标志 | `VALUE_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 VALUE_ID 标识值域记录，包含编码体系、概念、值代码、描述、状态、父级值及医院范围。

五个 Task 均读取本表；例如 person 中 valueset(PERSON.GENDER_CODE,'value_no') 获取性别代码值。

相关模型：[person_address](../../../../../../04-models/hdw/person_address.md)、[person_contact](../../../../../../04-models/hdw/person_contact.md)、[person_identification](../../../../../../04-models/hdw/person_identification.md)、[person_identity](../../../../../../04-models/hdw/person_identity.md)、[person](../../../../../../04-models/hdw/person.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `VALUE_ID` | NUMERIC | 19 | 0 | 是 | 是 | 值标识 |
| 1 | `CONCEPT_DESC_ID` | NUMERIC | 19 | 0 | 否 | 否 | 概念描述·标识 |
| 2 | `CONCEPT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 概念·标识 |
| 3 | `CODE_SYSTEM_ID` | NUMERIC | 19 | 0 | 否 | 是 | 编码体系·标识 |
| 4 | `VALUE_NO` | NVARCHAR | 128 / 32（冲突） | 0 | 否 | 否 | 值代码 |
| 5 | `PINYIN` | VARCHAR | 128 | 0 | 否 | 否 | 拼音 |
| 6 | `VALUE_DESC` | NVARCHAR | 128 | 0 | 否 | 否 | 值描述 |
| 7 | `WUBI` | VARCHAR | 128 | 0 | 否 | 否 | 五笔 |
| 8 | `VALUE_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 值·状态 |
| 9 | `DESCRIPTION` | NVARCHAR | 256 | 0 | 否 | 否 | 描述 |
| 10 | `SEQ_NO` | SMALLINT | 5 | 0 | 否 | 否 | 排序号 |
| 11 | `PARENT_VALUE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 父级值标识 |
| 12 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 13 | `IS_DEL` | SMALLINT | 5 | 0 | 否 | 是 | 删除标志 |
| 14 | `CREATED_AT` | TIMESTAMP | 23 | 3 | 否 | 是 | 创建时间 |
| 15 | `MODIFIED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 修改时间 |

## 待核实事项

VALUE_NO 长度存在 32/128 冲突；值域有效状态、编码体系与医院限定规则待核实。

### 快照冲突

| 字段 | 属性 | Task | 观察值 |
| --- | --- | --- | --- |
| VALUE_NO | column_precision | person_address | 128 |
| VALUE_NO | column_precision | person_contact | 32 |
| VALUE_NO | column_precision | person_identification | 128 |
| VALUE_NO | column_precision | person_identity | 128 |
| VALUE_NO | column_precision | person | 128 |

保留全部观察值，不选择多数值作为真实长度；待 Oracle catalog 核实。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person_address`、`person_contact`、`person_identification`、`person_identity`、`person`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。
