# PERSONAL_IDENTIFICATION · 个人证件信息

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `PERSONAL_IDENTIFICATION` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 10 |
| DF 主键标志 | `PERSONAL_IDENTIFICATION_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 PERSONAL_IDENTIFICATION_ID 标识个人证件记录；包含证件类型、证件号、来源及到期时间。

person_identification 主表；证件号、PERSON_ID 与证件记录标识直接映射，类型及来源编码需结合值域。

相关模型：[PERSON](PERSON.md)、[person_identification](../../../../../../04-models/hdw/person_identification.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `PERSONAL_IDENTIFICATION_ID` | NUMERIC | 19 | 0 | 是 | 是 | 个人证件标识 |
| 1 | `PERSON_ID` | NUMERIC | 19 | 0 | 否 | 是 | 个人标识 |
| 2 | `IDCARD_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 证件·类型·编码 |
| 3 | `IDCARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 证件号码 |
| 4 | `IDENTIFICATION_SOURCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 证件来源·编码 |
| 5 | `IDENTIFICATION_EXPIRED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 证件到期时间 |
| 6 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 7 | `IS_DEL` | SMALLINT | 5 | 0 | 否 | 是 | 删除标志 |
| 8 | `CREATED_AT` | TIMESTAMP | 23 | 3 | 否 | 是 | 创建时间 |
| 9 | `MODIFIED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 修改时间 |

## 待核实事项

证件类别枚举、证件有效期及多证件取主记录规则待核实；区别于个人身份记录。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person_identification`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。

## WxP 模型设计器元数据（2026-12-07 采集）

> 与上文来源**并列保留、不互相覆盖**。以下为 WxP 模型设计器（`moduleName=WiNEX HIS`，画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`）登记值；类型为 `java.*` 逻辑类型，不是物理 DDL。
> 实体 classId：`9C455144-DF9E-4E24-9929-111BFAF9EB5B`。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_IDENTIFICATION_ID` | 个人证件信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人证件信息标识是个人证件信息表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人证件信息中的个人信息标识 | — |
| 2 | `IDCARD_TYPE_CODE` | 身份证件类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体身份证件所属类别在特定编码体系中的代码 | 身份证件类别（卫宁标）代码 |
| 3 | `IDCARD_NO` | 身份证件号码 | java.lang.String | 64 | 0 | 否 | 否 | 个体的身份证件上的唯一法定标识符 | — |
| 4 | `IDENTIFICATION_SOURCE_CODE` | 证件信息来源代码 | java.lang.Long | 19 | 0 | 否 | 否 | 证件信息来源在特定编码体系中的代码 | 证件信息来源代码 |
| 5 | `IDENTIFICATION_EXPIRED_AT` | 证件有效期截止日期时间 | java.time.LocalDateTime | 0 | 0 | 否 | 否 | 证件有效期截止当时的公元纪年日期时间的完整描述 | — |
| 6 | `MED_INSTI_INSUR_ID` | 证件费别标识 | java.lang.Long | 19 | 0 | 否 | 否 | 只有证件类型是医保就医凭证的时候才会关联医疗机构的医疗保险标识 | — |
| 7 | `IDENTIFICATION_EFFECTIVE_AT` | 证件有效期开始日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 证件有效期开始日期时间 | — |
| 8 | `ISSUE_AT` | 签发日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 签发时间 | — |
| 9 | `ISSUE_PLACE` | 签发地 | java.lang.String | 256 | 0 | 否 | 否 | 签发地 | — |
| 10 | `DEFAULT_FLAG` | 默认标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否默认的标志 | — |
| 11 | `FRONT_IMG_URL` | 证件照正面路径地址 | java.lang.String | 256 | 0 | 否 | 否 | 证件照正面 | — |
| 12 | `BACK_IMG_URL` | 证件照反面路径地址 | java.lang.String | 256 | 0 | 否 | 否 | 证件照反面 | — |
| 13 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 14 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 15 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 16 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

本节的待核实事项与同批采集的其他表一致：物理类型、长度语义、默认值、自增、索引与主外键约束未从设计器导出；字段顺序为设计器返回顺序；表/字段说明为设计器登记值，业务口径未确认。
