# PERSONAL_TELECOM · 个人通信联系方式

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `PERSONAL_TELECOM` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 11 |
| DF 主键标志 | `PERSONAL_TELECOM_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 PERSONAL_TELECOM_ID 标识个人通信记录，包含联系用途、方式、号码、默认及启用标志。

person_contact 主表；按 PERSON_ID、HOSPITAL_SOID 左连接 ROLE，再通过角色关联 BIZ_ROLE_CONTACT。

相关模型：[PERSON](PERSON.md)、[person_contact](../../../../../../04-models/hdw/person_contact.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `PERSONAL_TELECOM_ID` | NUMERIC | 19 | 0 | 是 | 是 | 个人通信标识 |
| 1 | `PERSON_ID` | NUMERIC | 19 | 0 | 否 | 是 | 个人标识 |
| 2 | `CONTACT_USE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 联系方式用途·编码 |
| 3 | `CONTACT_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 联系人/联系·编码 |
| 4 | `CONTACT_NO` | VARCHAR | 64 | 0 | 否 | 否 | 联系号码 |
| 5 | `DEFAULT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 默认·标志 |
| 6 | `ENABLED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 启用·标志 |
| 7 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 8 | `IS_DEL` | SMALLINT | 5 | 0 | 否 | 是 | 删除标志 |
| 9 | `CREATED_AT` | TIMESTAMP | 23 | 3 | 否 | 是 | 创建时间 |
| 10 | `MODIFIED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 修改时间 |

## 待核实事项

不能直接把通信号码认定为联系人本人号码或手机号；角色关联可能产生多行，需验证。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person_contact`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。

## WxP 模型设计器元数据（2026-12-07 采集）

> 与上文来源**并列保留、不互相覆盖**。以下为 WxP 模型设计器（`moduleName=WiNEX HIS`，画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`）登记值；类型为 `java.*` 逻辑类型，不是物理 DDL。
> 实体 classId：`1A1D6ADF-01C6-4706-9329-502A3FEC92ED`。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_TELECOM_ID` | 个人联系方式标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人联系方式标识是个人联系方式表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人联系方式中的个人信息标识 | — |
| 2 | `CONTACT_USE_CODE` | 联系方式使用类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者联系方式使用类型在特定编码体系中的代码 | — |
| 3 | `CONTACT_CODE` | 联系方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识个人联系方式在特定编码体系中的代码 | 联系方式代码 |
| 4 | `CONTACT_COUNTRY_CODE` | 国家代码 | java.lang.Long | 19 | 0 | 否 | 否 | 国家代码 | 国际手机区号代码 |
| 5 | `CONTACT_NO` | 联系号码 | java.lang.String | 64 | 0 | 否 | 否 | 标识个人联系方式在编码体系中的代码 | — |
| 6 | `DEFAULT_FLAG` | 是否默认 | java.lang.Long | 19 | 0 | 否 | 否 | 是否默认的标志 | — |
| 7 | `ENABLED_FLAG` | 启用标志 | java.lang.Long | 19 | 0 | 否 | 否 | 标识个人联系方式是否启用 | 标志代码 |
| 8 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 9 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 10 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 11 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

本节的待核实事项与同批采集的其他表一致：物理类型、长度语义、默认值、自增、索引与主外键约束未从设计器导出；字段顺序为设计器返回顺序；表/字段说明为设计器登记值，业务口径未确认。
