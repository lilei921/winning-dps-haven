# PERSONAL_ADDRESS · 个人地址信息

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `PERSONAL_ADDRESS` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 17 |
| DF 主键标志 | `PERSONAL_ADDRESS_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 PERSONAL_ADDRESS_ID 标识个人的一条地址记录，PERSON_ID 指向所属个人；地址类型、行政区、详细地址及默认标志为主要属性。

person_address 主表；主键、PERSON_ID 直接映射，MODIFIED_AT 用于增量。

相关模型：[PERSON](PERSON.md)、[person_address](../../../../../../04-models/hdw/person_address.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `PERSONAL_ADDRESS_ID` | NUMERIC | 19 | 0 | 是 | 是 | 个人地址标识 |
| 1 | `PERSON_ID` | NUMERIC | 19 | 0 | 否 | 是 | 个人标识 |
| 2 | `ADDRESS_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址类型·编码 |
| 3 | `ADDR_COUNTRY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·国家·编码 |
| 4 | `ADDR_PROVINCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·省·编码 |
| 5 | `ADDR_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·市·编码 |
| 6 | `ADDR_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·区县·编码 |
| 7 | `ADDR_TOWN_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·乡镇·编码 |
| 8 | `ADDR_VILLAGE` | NVARCHAR | 128 | 0 | 否 | 否 | 地址·村 |
| 9 | `ADDR_HOUSE_NO` | NVARCHAR | 128 | 0 | 否 | 否 | 地址·门牌号 |
| 10 | `POSTAL_CODE` | VARCHAR | 8 | 0 | 否 | 否 | 邮政·编码 |
| 11 | `ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 地址·详细信息 |
| 12 | `DEFAULT_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 默认·标志 |
| 13 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 14 | `IS_DEL` | SMALLINT | 5 | 0 | 否 | 是 | 删除标志 |
| 15 | `CREATED_AT` | TIMESTAMP | 23 | 3 | 否 | 是 | 创建时间 |
| 16 | `MODIFIED_AT` | TIMESTAMP | 23 | 3 | 否 | 否 | 修改时间 |

## 待核实事项

同一人可有多类地址是基于表结构的推断；默认标志取值及地址有效性待核实。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person_address`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。

## WxP 模型设计器元数据（2026-12-07 采集）

> 与上文来源**并列保留、不互相覆盖**。以下为 WxP 模型设计器（`moduleName=WiNEX HIS`，画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`）登记值；类型为 `java.*` 逻辑类型，不是物理 DDL。
> 实体 classId：`F117FD7B-9FFE-4875-BD42-AB0C444BB7EA`。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSONAL_ADDRESS_ID` | 地址信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 地址信息标识是个人地址信息表的唯一标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | 个人地址信息中的个人信息标识 | — |
| 2 | `ADDRESS_TYPE_CODE` | 地址类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个人地址所属类别在特定编码体系中的代码 | 地址类别代码 |
| 3 | `ADDR_COUNTRY_CODE` | 地址-国家代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者所在国家在特定编码体系中的代码 | 世界各国和地区名称代码 |
| 4 | `ADDR_PROVINCE_CODE` | 地址-省代码（自治区、直辖市） | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者所在省（自治区、直辖市）在特定编码体系中的代码 | 行政区划代码 |
| 5 | `ADDR_CITY_CODE` | 地址-市代码（地区、州） | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者所在市（地区、州）在特定编码体系中的代码 | 行政区划代码 |
| 6 | `ADDR_COUNTY_CODE` | 地址-县代码（区） | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者家庭所在县(区）在特定编码体系中的代码 | 行政区划代码 |
| 7 | `ADDR_TOWN_CODE` | 地址-乡代码（镇、街道办事处） | java.lang.Long | 19 | 0 | 否 | 否 | 标识参合地区所在乡(镇、街道办事处）在特定编码体系中的代码 | 行政区划代码 |
| 8 | `ADDR_VILLAGE_CODE` | 地址-村（街、路、弄等）代码 | java.lang.Long | 19 | 0 | 否 | 否 | 地址-村（街、路、弄等） | 行政区划代码 |
| 9 | `ADDR_VILLAGE` | 地址-村（街、路、弄等） | java.lang.String | 128 | 0 | 否 | 否 | 地址的村或城市的街、路、里、弄等名称 | — |
| 10 | `ADDR_HOUSE_NO` | 地址-门牌号码 | java.lang.String | 128 | 0 | 否 | 否 | 标识房屋地址的号码 | — |
| 11 | `POSTAL_CODE` | 邮政编码 | java.lang.String | 8 | 0 | 否 | 否 | 由阿拉伯数字组成，用来表示与地址对应的邮局及其投递区域的邮政通信编码 | — |
| 12 | `ADDR_DETAIL` | 详细地址 | java.lang.String | 256 | 0 | 否 | 否 | 对地理位置的一个详细的描述 | — |
| 13 | `DEFAULT_FLAG` | 是否默认 | java.lang.Long | 19 | 0 | 否 | 否 | 是否默认的标志 | — |
| 14 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 16 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 17 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

本节的待核实事项与同批采集的其他表一致：物理类型、长度语义、默认值、自增、索引与主外键约束未从设计器导出；字段顺序为设计器返回顺序；表/字段说明为设计器登记值，业务口径未确认。
