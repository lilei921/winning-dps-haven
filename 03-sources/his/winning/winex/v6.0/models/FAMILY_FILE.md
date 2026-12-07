# FAMILY_FILE · 家庭档案

> 核实状态：WxP 模型设计器元数据，2026-12-07 经 wxp-mcp `table_analysis` 采集；未用数据库 catalog 或 DF 作业快照复核。类型为设计器逻辑类型，不是物理 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning 厂商，候选 HIS 分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；模型设计器元数据版本待核实） |
| 元数据来源 | WxP 模型设计器，`moduleName` = `WiNEX HIS` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| 实体 classId | C6999285-B5C8-4F9D-A416-6EAA895EF36D |
| 表名 | `FAMILY_FILE` |
| 表说明 | 家庭档案 |
| 部门负责人 | — |
| 中心负责人 | — |
| 字段数 | 28 |

## 字段定义

说明列为设计器 `description`，术语列为 `codeSystemName`；未登记时标 `—`，不推断。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `FAMILY_FILE_ID` | 家庭档案标识 | java.lang.Long | 19 | 0 | 是 | 是 | — | — |
| 1 | `REGISTERED_RESIDENCE_TYPE_CODE` | 户口类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | — | 户籍类型代码 |
| 2 | `FAMILY_FILE_NO` | 家庭档案编号 | java.lang.String | 24 | 0 | 否 | 否 | 家庭档案编号 | — |
| 3 | `FAMILY_PHONE` | 家庭电话 | java.lang.String | 24 | 0 | 否 | 否 | 家庭电话 | — |
| 4 | `TOTAL_POPULATION_NUM` | 总人口数 | java.lang.Long | 3 | 0 | 否 | 否 | 总人口数 | — |
| 5 | `CUR_POPULATION_NUM` | 现住人口数 | java.lang.String | 3 | 0 | 否 | 否 | description17 | — |
| 6 | `PER_CAPITA_INCOME_CODE` | 人均收入 | java.lang.Long | 19 | 0 | 否 | 否 | 人均收入 | — |
| 7 | `MGMT_ORG_NO` | 管理机构编码 | java.lang.String | 16 | 0 | 否 | 否 | 管理机构编码 | — |
| 8 | `HEALTH_CONTRACT_CODE` | 保健合同 | java.lang.Long | 19 | 0 | 否 | 否 | 保健合同 | — |
| 9 | `ADDR_COUNTRY_CODE` | 地址-国家代码 | java.lang.Long | 19 | 0 | 否 | 否 | 地址-国家代码 | 世界各国和地区名称代码 |
| 10 | `ADDR_PROVINCE_CODE` | 地址-省代码（自治区、直辖市） | java.lang.Long | 19 | 0 | 否 | 否 | 地址-省代码（自治区、直辖市） | 行政区划代码 |
| 11 | `ADDR_CITY_CODE` | 地址-市代码（地区、州） | java.lang.Long | 19 | 0 | 否 | 否 | 地址-市代码（地区、州） | 行政区划代码 |
| 12 | `ADDR_COUNTY_CODE` | 地址-县代码（区） | java.lang.Long | 19 | 0 | 否 | 否 | 地址-县代码（区） | 行政区划代码 |
| 13 | `ADDR_TOWN_CODE` | 地址-乡代码（镇、街道办事处） | java.lang.Long | 19 | 0 | 否 | 否 | 地址-乡代码（镇、街道办事处） | 行政区划代码 |
| 14 | `ADDR_VILLAGE_CODE` | 地址-村代码（街、路、弄等） | java.lang.Long | 19 | 0 | 否 | 否 | 地址-村代码（街、路、弄等） | — |
| 15 | `ADDR_HOUSE_NO` | 地址-门牌号码 | java.lang.String | 128 | 0 | 否 | 否 | 地址-门牌号码 | — |
| 16 | `ADDR_DETAIL` | 详细地址 | java.lang.String | 256 | 0 | 否 | 否 | 详细地址 | — |
| 17 | `ARCHIVE_DOCT_ID` | 建档医生 | java.lang.Long | 19 | 0 | 否 | 否 | 建档医生 | — |
| 18 | `ARCHIVE_ORG_NO` | 建档机构编码 | java.lang.Long | 19 | 0 | 否 | 否 | 建档机构编码 | — |
| 19 | `ARCHIVE_DATE` | 建档日期 | java.util.Date | — | 0 | 否 | 否 | 建档日期 | — |
| 20 | `DUTY_DOCT_ID` | 责任医生 | java.lang.Long | 19 | 0 | 否 | 否 | 责任医生 | — |
| 21 | `DUTY_DOCT_PHONE` | 责任医生联系电话 | java.lang.String | 24 | 0 | 否 | 否 | 责任医生联系电话 | — |
| 22 | `INPUT_BY` | 录入人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 录入人员标识 | — |
| 23 | `INPUT_DATE` | 录入日期 | java.time.LocalDate | — | 0 | 否 | 否 | 录入日期 | — |
| 24 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 25 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 26 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 27 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

## 待核实事项

- 字段顺序为设计器 API 返回顺序，不代表物理列序。
- 类型为设计器逻辑类型（`java.*`），长度/精度的物理语义（字符或字节）未从设计器确认；默认值、自增、索引与主外键约束未导出。
- 表说明与字段说明为模型设计器登记值，业务口径未由产品/业务人员确认。

## 证据

- `wxp-mcp table_analysis(tableName="FAMILY_FILE", projectName="winex")`，采集日期 2026-12-07。
- classId `C6999285-B5C8-4F9D-A416-6EAA895EF36D` 由同一画布的 `table_analysis.canvasTables` 返回。
- 画布归属由 `model_analyze` 的 `context` 确认：`moduleName=WiNEX HIS`、`component=患者档案`、`projectSet=WiNEX`。
- 未使用数据库 catalog、DF 作业或厂商资料独立校验。
