# PERSON_AGGREGATE · 个人汇总信息

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `PERSON_AGGREGATE` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 77 |
| DF 主键标志 | `PERSON_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

按 PERSON_ID 记录个人、患者标识、门住院编号、地址及联系信息的汇总快照；汇总来源与刷新机制未知。

person 任务按 PERSON_ID 与 HOSPITAL_SOID 关联 PERSON；目标 idcard_no、identity_no、omrn、imrn 取自本表。

相关模型：[PERSON](PERSON.md)、[person](../../../../../../04-models/hdw/person.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `PERSON_ID` | NUMERIC | 19 | 0 | 是 | 是 | 个人标识 |
| 1 | `FULL_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 全名 |
| 2 | `GENDER_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 性别·编码 |
| 3 | `BIRTH_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 出生·日期 |
| 4 | `BIRTH_TIME` | TIMESTAMP | 7 | 0 | 否 | 否 | 出生·时间 |
| 5 | `NATIVE_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·省·编码 |
| 6 | `NATIVE_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·市·编码 |
| 7 | `NATIONALITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 国籍·编码 |
| 8 | `NATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 民族·编码 |
| 9 | `MARITAL_STATUS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 婚姻·状态·编码 |
| 10 | `MARITAL_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 婚姻·日期 |
| 11 | `PINYIN` | VARCHAR | 64 | 0 | 否 | 否 | 拼音 |
| 12 | `WUBI` | VARCHAR | 64 | 0 | 否 | 否 | 五笔 |
| 13 | `EDUCATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 学历·编码 |
| 14 | `DEGREE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 学位·编码 |
| 15 | `RELIGION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 宗教·编码 |
| 16 | `PROFESSIONAL_TITLE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 专业技术职称·编码 |
| 17 | `SPECIAL_CARE_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 特殊照护等级·编码 |
| 18 | `POVERTY_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 贫困等级·编码 |
| 19 | `PORTRAIT_URL` | VARCHAR | 256 | 0 | 否 | 否 | 头像地址 |
| 20 | `REAL_NAME_AUTH_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 实名认证·等级·编码 |
| 21 | `REAL_NAME_AUTH_METHOD_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 实名认证·方式·编码 |
| 22 | `DOCUMENT_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 文档/证件·类型·编码 |
| 23 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 业务角色标识 |
| 24 | `PREG_BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 孕产相关（待核实）·业务角色标识 |
| 25 | `CONFIDENTIALITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 保密·编码 |
| 26 | `CONFIDENTIALITY_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 保密·等级·编码 |
| 27 | `ANONYM` | NVARCHAR | 128 | 0 | 否 | 否 | 匿名名称 |
| 28 | `PATIENT_ID` | NUMERIC | 19 | 0 | 否 | 否 | 患者·标识 |
| 29 | `OMRN` | VARCHAR | 24 | 0 | 否 | 否 | 门诊病历号（缩写待核实） |
| 30 | `IMRN` | VARCHAR | 24 | 0 | 否 | 否 | 住院病历号（缩写待核实） |
| 31 | `THIRD_OMRN` | VARCHAR | 24 | 0 | 否 | 否 | 第三方·门诊病历号（缩写待核实） |
| 32 | `THIRD_IMRN` | VARCHAR | 24 | 0 | 否 | 否 | 第三方·住院病历号（缩写待核实） |
| 33 | `CASE_NO` | VARCHAR | 32 | 0 | 否 | 否 | 病案号 |
| 34 | `HOSP_TIMES` | NUMERIC | 6 | 0 | 否 | 否 | 住院次数（待核实） |
| 35 | `MOBILE` | VARCHAR | 64 | 0 | 否 | 否 | 手机 |
| 36 | `PHONE` | VARCHAR | 64 | 0 | 否 | 否 | 电话 |
| 37 | `EMAIL` | VARCHAR | 64 | 0 | 否 | 否 | 电子邮件 |
| 38 | `ADDR_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·省·编码 |
| 39 | `ADDR_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·市·编码 |
| 40 | `ADDR_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 地址·区县·编码 |
| 41 | `ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 地址·详细信息 |
| 42 | `BIRTH_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 出生·省·编码 |
| 43 | `BIRTH_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 出生·市·编码 |
| 44 | `BIRTH_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 出生·区县·编码 |
| 45 | `BIRTH_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 出生·详细信息 |
| 46 | `WORK_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 工作·省·编码 |
| 47 | `WORK_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 工作·市·编码 |
| 48 | `WORK_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 工作·区县·编码 |
| 49 | `WORK_ADDRESS` | NVARCHAR | 256 | 0 | 否 | 否 | 工作·地址 |
| 50 | `COMPANY_NAME` | VARCHAR | 50 | 0 | 否 | 否 | 单位·名称 |
| 51 | `KOSEKI_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 户籍（待核实）·省·编码 |
| 52 | `KOSEKI_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 户籍（待核实）·市·编码 |
| 53 | `KOSEKI_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 户籍（待核实）·区县·编码 |
| 54 | `KOSEKI_ADDRESS` | NVARCHAR | 256 | 0 | 否 | 否 | 户籍（待核实）·地址 |
| 55 | `IDCARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 证件号码 |
| 56 | `ENABLED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 启用·标志 |
| 57 | `OCCUPATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 职业·编码 |
| 58 | `PERSONNEL_CATEGORY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 人员类别·编码 |
| 59 | `PREMIUM_CUSTOMER_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 优质客户（待核实）·标志 |
| 60 | `CREATION_CHANNEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 建档渠道·编码 |
| 61 | `CONTACT_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 联系人/联系·名称 |
| 62 | `RELATIONSHIP_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 关系·编码 |
| 63 | `CONTACT_PHONE` | VARCHAR | 64 | 0 | 否 | 否 | 联系人/联系·电话 |
| 64 | `MED_CARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 就诊卡·号码/代码 |
| 65 | `IN_HOS_CARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 住院·卡·号码/代码 |
| 66 | `PASSPORT_CARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 护照·卡·号码/代码 |
| 67 | `GA_CARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | GA卡（含义待核实）·号码/代码 |
| 68 | `ALLERGY_STATUS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 过敏·状态·编码 |
| 69 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 否 | 医院SOID（标识体系待核实） |
| 70 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 否 | 删除标志 |
| 71 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 创建时间 |
| 72 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 修改时间 |
| 73 | `MODIFIED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 修改人 |
| 74 | `CREATED_BY` | NUMERIC | 19 | 0 | 否 | 否 | 创建人 |
| 75 | `NATIVE_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·区县·编码 |
| 76 | `NATIVE_TOWN_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·乡镇·编码 |

## 待核实事项

与 PERSON 的一对一关系、数据冲突优先级、汇总时效待核实；仅汇总表变化是否触发重抽待验证。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。

## WxP 模型设计器元数据（2026-12-07 采集）

> 与上文来源**并列保留、不互相覆盖**。以下为 WxP 模型设计器（`moduleName=WiNEX HIS`，画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`）登记值；类型为 `java.*` 逻辑类型，不是物理 DDL。
> 实体 classId：`fc436039-6d0e-a199-84a3-13bddcd1bae6`。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人信息标识 | — |
| 1 | `FULL_NAME` | 姓名 | java.lang.String | 128 | 0 | 否 | 否 | 姓名 | — |
| 2 | `GENDER_CODE` | 性别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 性别代码 | — |
| 3 | `BIRTH_DATE` | 出生日期 | java.util.Date | — | 0 | 否 | 否 | 出生日期 | — |
| 4 | `BIRTH_TIME` | 出生时间 | java.time.LocalTime | — | 0 | 否 | 否 | 出生时间 | — |
| 5 | `NATIVE_PROV_CODE` | 籍贯-省代码 | java.lang.Long | 19 | 0 | 否 | 否 | 籍贯-省代码 | — |
| 6 | `NATIVE_CITY_CODE` | 籍贯-市代码 | java.lang.Long | 19 | 0 | 否 | 否 | 籍贯-市代码 | — |
| 7 | `NATIVE_COUNTY_CODE` | 籍贯-区县代码 | java.lang.Long | 19 | 0 | 否 | 否 | 籍贯-区县代码 | 行政区划代码 |
| 8 | `NATIVE_TOWN_CODE` | 籍贯-乡镇、街道代码 | java.lang.Long | 19 | 0 | 否 | 否 | 籍贯-乡镇、街道代码 | 行政区划代码 |
| 9 | `NATIONALITY_CODE` | 国籍代码 | java.lang.Long | 19 | 0 | 否 | 否 | 国籍代码 | — |
| 10 | `NATION_CODE` | 民族代码 | java.lang.Long | 19 | 0 | 否 | 否 | 民族代码 | — |
| 11 | `MARITAL_STATUS_CODE` | 婚姻状态代码 | java.lang.Long | 19 | 0 | 否 | 否 | 婚姻状态代码 | — |
| 12 | `MARITAL_DATE` | 结婚日期 | java.util.Date | — | 0 | 否 | 否 | 结婚日期 | — |
| 13 | `PINYIN` | 拼音 | java.lang.String | 64 | 0 | 否 | 否 | 拼音 | — |
| 14 | `WUBI` | 五笔 | java.lang.String | 64 | 0 | 否 | 否 | 五笔 | — |
| 15 | `EDUCATION_CODE` | 学历代码 | java.lang.Long | 19 | 0 | 否 | 否 | 学历代码 | — |
| 16 | `DEGREE_CODE` | 学位代码 | java.lang.Long | 19 | 0 | 否 | 否 | 学位代码 | — |
| 17 | `RELIGION_CODE` | 宗教信仰代码 | java.lang.Long | 19 | 0 | 否 | 否 | 宗教信仰代码 | — |
| 18 | `PROFESSIONAL_TITLE_CODE` | 职称级别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 职称级别代码 | — |
| 19 | `SPECIAL_CARE_LEVEL_CODE` | 关照等级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 关照等级代码 | — |
| 20 | `POVERTY_LEVEL_CODE` | 贫困等级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 贫困等级代码 | — |
| 21 | `PORTRAIT_URL` | 照片链接地址 | java.lang.String | 256 | 0 | 否 | 否 | 照片链接地址 | — |
| 22 | `REAL_NAME_AUTH_LEVEL_CODE` | 实名认证等级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 实名认证等级代码 | — |
| 23 | `REAL_NAME_AUTH_METHOD_CODE` | 实名认证方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 实名认证方式代码 | — |
| 24 | `DOCUMENT_TYPE_CODE` | 档案类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 档案类型代码 | — |
| 25 | `BIZ_ROLE_ID` | 患者业务角色标识 | java.lang.Long | 19 | 0 | 否 | 否 | 患者业务角色标识 | — |
| 26 | `PREG_BIZ_ROLE_ID` | 孕产业务角色标识 | java.lang.Long | 19 | 0 | 否 | 否 | 孕产业务角色标识 | — |
| 27 | `CONFIDENTIALITY_CODE` | 信息保密方式代码 | java.lang.Long | 19 | 0 | 否 | 否 | 信息保密方式代码 | — |
| 28 | `CONFIDENTIALITY_LEVEL_CODE` | 信息保密等级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 信息保密等级代码 | — |
| 29 | `ANONYM` | 化名 | java.lang.String | 128 | 0 | 否 | 否 | 化名 | — |
| 30 | `PATIENT_ID` | 患者信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | 患者信息标识 | — |
| 31 | `OMRN` | 门诊病历号 | java.lang.String | 24 | 0 | 否 | 否 | 门诊病历号 | — |
| 32 | `IMRN` | 住院病历号 | java.lang.String | 24 | 0 | 否 | 否 | 住院病历号 | — |
| 33 | `THIRD_OMRN` | 第三方门诊号 | java.lang.String | 24 | 0 | 否 | 否 | 第三方门诊号 | — |
| 34 | `THIRD_IMRN` | 第三方住院号 | java.lang.String | 24 | 0 | 否 | 否 | 第三方住院号 | — |
| 35 | `CASE_NO` | 病案号 | java.lang.String | 32 | 0 | 否 | 否 | 病案号 | — |
| 36 | `HOSP_TIMES` | 住院次数 | java.lang.Integer | — | 0 | 否 | 否 | 住院次数 | — |
| 37 | `MOBILE` | 手机 | java.lang.String | 64 | 0 | 否 | 否 | 手机 | — |
| 38 | `PHONE` | 固话 | java.lang.String | 64 | 0 | 否 | 否 | 固话 | — |
| 39 | `EMAIL` | 邮件 | java.lang.String | 64 | 0 | 否 | 否 | 邮件 | — |
| 40 | `ADDR_PROV_CODE` | 联系地址-省代码 | java.lang.Long | 19 | 0 | 否 | 否 | 联系地址-省代码 | — |
| 41 | `ADDR_CITY_CODE` | 联系地址-市代码 | java.lang.Long | 19 | 0 | 否 | 否 | 联系地址-市代码 | — |
| 42 | `ADDR_COUNTY_CODE` | 联系地址-区代码 | java.lang.Long | 19 | 0 | 否 | 否 | 联系地址-区代码 | — |
| 43 | `ADDR_DETAIL` | 联系地址 | java.lang.String | 256 | 0 | 否 | 否 | 联系地址 | — |
| 44 | `BIRTH_PROV_CODE` | 出生地址-省代码 | java.lang.Long | 19 | 0 | 否 | 否 | 出生地址-省代码 | — |
| 45 | `BIRTH_CITY_CODE` | 出生地址-市代码 | java.lang.Long | 19 | 0 | 否 | 否 | 出生地址-市代码 | — |
| 46 | `BIRTH_COUNTY_CODE` | 出生地址-区代码 | java.lang.Long | 19 | 0 | 否 | 否 | 出生地址-区代码 | — |
| 47 | `BIRTH_DETAIL` | 出生地址 | java.lang.String | 256 | 0 | 否 | 否 | 出生地址 | — |
| 48 | `WORK_PROV_CODE` | 单位地址-省代码 | java.lang.Long | 19 | 0 | 否 | 否 | 单位地址-省代码 | — |
| 49 | `WORK_CITY_CODE` | 单位地址-市代码 | java.lang.Long | 19 | 0 | 否 | 否 | 单位-市代码 | — |
| 50 | `WORK_COUNTY_CODE` | 单位地址-区代码 | java.lang.Long | 19 | 0 | 否 | 否 | 单位地址-区代码 | — |
| 51 | `WORK_ADDRESS` | 单位地址 | java.lang.String | 256 | 0 | 否 | 否 | 单位地址 | — |
| 52 | `COMPANY_NAME` | 单位名称 | java.lang.String | 50 | 0 | 否 | 否 | 单位名称 | — |
| 53 | `KOSEKI_PROV_CODE` | 户籍地址-省代码 | java.lang.Long | 19 | 0 | 否 | 否 | 户籍地址-省代码 | — |
| 54 | `KOSEKI_CITY_CODE` | 户籍地址-市代码 | java.lang.Long | 19 | 0 | 否 | 否 | 户籍地址-市代码 | — |
| 55 | `KOSEKI_COUNTY_CODE` | 户籍地址-区代码 | java.lang.Long | 19 | 0 | 否 | 否 | 户籍地址-区代码 | — |
| 56 | `KOSEKI_ADDRESS` | 户籍地址 | java.lang.String | 256 | 0 | 否 | 否 | 户籍地址 | — |
| 57 | `IDCARD_NO` | 身份证号 | java.lang.String | 64 | 0 | 否 | 否 | 身份证号 | — |
| 58 | `ENABLED_FLAG` | 启用标志 | java.lang.Long | 19 | 0 | 否 | 否 | 启用标志 | — |
| 59 | `OCCUPATION_CODE` | 职业分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 职业分类代码 | — |
| 60 | `PERSONNEL_CATEGORY_CODE` | 人员类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 人员类别代码 | — |
| 61 | `PREMIUM_CUSTOMER_FLAG` | 是否高客标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否高客标志 | — |
| 62 | `CREATION_CHANNEL_CODE` | 建档渠道代码 | java.lang.Long | 19 | 0 | 否 | 否 | 建档渠道代码 | — |
| 63 | `CONTACT_NAME` | 联系人姓名 | java.lang.String | 128 | 0 | 否 | 否 | 联系人姓名 | — |
| 64 | `RELATIONSHIP_CODE` | 联系人关系代码 | java.lang.Long | 19 | 0 | 否 | 否 | 联系人关系 | — |
| 65 | `CONTACT_PHONE` | 联系人电话 | java.lang.String | 64 | 0 | 否 | 否 | 联系人电话 | — |
| 66 | `MED_CARD_NO` | 医保卡号 | java.lang.String | 64 | 0 | 否 | 否 | 医保卡号 | — |
| 67 | `IN_HOS_CARD_NO` | 院内就诊卡 | java.lang.String | 64 | 0 | 否 | 否 | 院内就诊卡 | — |
| 68 | `PASSPORT_CARD_NO` | 护照 | java.lang.String | 64 | 0 | 否 | 否 | 护照 | — |
| 69 | `GA_CARD_NO` | 港澳通行证 | java.lang.String | 64 | 0 | 否 | 否 | 港澳通行证 | — |
| 70 | `ALLERGY_STATUS_CODE` | 过敏状态代码 | java.lang.Long | 19 | 0 | 否 | 否 | 过敏状态代码 | — |
| 71 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | 医院SOID | — |
| 72 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 否 | 逻辑删除 | — |
| 73 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 创建日期时间 | — |
| 74 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 最后修改日期时间 | — |
| 75 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 最后修改人员标识 | — |
| 76 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | 创建人员标识 | — |

本节的待核实事项与同批采集的其他表一致：物理类型、长度语义、默认值、自增、索引与主外键约束未从设计器导出；字段顺序为设计器返回顺序；表/字段说明为设计器登记值，业务口径未确认。
