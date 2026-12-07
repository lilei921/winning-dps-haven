# CONTACT_ADDRESS · 联系人地址信息

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | 8EFC847E-8B26-4C9F-A1DC-2DF68025475B |
| 表名 | `CONTACT_ADDRESS` |
| 表说明 | 联系人地址信息 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 18 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `CONTACT_ADDRESS_ID` | 联系人地址标识 | java.lang.Long | 19 | 0 | 是 | 是 | 联系人地址标识是联系人地址信息表的唯一标识 | — |
| 1 | `BIZ_ROLE_CONTACT_ID` | 业务角色联系人信息标识 | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 2 | `ADDRESS_TYPE_CODE` | 地址类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | 地址类别代码 |
| 3 | `ADDR_COUNTRY_CODE` | 地址-国家代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | 世界各国和地区名称代码 |
| 4 | `ADDR_PROVINCE_CODE` | 地址-省代码（自治区、直辖市） | java.lang.Long | 19 | 0 | 否 | 否 | — | 行政区划代码 |
| 5 | `ADDR_CITY_CODE` | 地址-市代码（地区、州） | java.lang.Long | 19 | 0 | 否 | 否 | — | 行政区划代码 |
| 6 | `ADDR_COUNTY_CODE` | 地址-县代码（区） | java.lang.Long | 19 | 0 | 否 | 否 | — | 行政区划代码 |
| 7 | `ADDR_TOWN_CODE` | 地址-乡代码（镇、街道办事处） | java.lang.Long | 19 | 0 | 否 | 否 | — | 行政区划代码 |
| 8 | `ADDR_VILLAGE_CODE` | 地址-村（街、路、弄等）代码 | java.lang.Long | 19 | 0 | 否 | 否 | 地址-村（街、路、弄等）代码 | 行政区划代码 |
| 9 | `ADDR_VILLAGE` | 地址-村（街、路、弄等） | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 10 | `ADDR_HOUSE_NO` | 地址-门牌号码 | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 11 | `ADDR_DETAIL` | 详细地址 | java.lang.String | 256 | 0 | 否 | 否 | — | — |
| 12 | `POSTAL_CODE` | 邮政编码 | java.lang.String | 8 | 0 | 否 | 否 | — | — |
| 13 | `DEFAULT_FLAG` | 是否默认 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 14 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 15 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 16 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 17 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="CONTACT_ADDRESS", projectName="winex")`，采集日期 2026-12-07。
- classId `8EFC847E-8B26-4C9F-A1DC-2DF68025475B` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
