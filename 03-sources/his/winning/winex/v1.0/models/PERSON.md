# PERSON · 个人基础信息

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | DF 登记 V1.0（真实产品/模型版本待核实） |
| 数据库 | Oracle |
| Schema | WINDBA |
| 表名 | `PERSON` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 95 |
| DF 主键标志 | `PERSON_ID` |
| 当前作业用途 | 业务源表 |

## 模型解读

以 PERSON_ID 标识的个人基础信息记录；包含姓名、人口学、证件、患者相关编号、身份及扩展属性。不是就诊或出院事件表。

person 任务以本表为主表，按 PERSON_ID、HOSPITAL_SOID 左连接 PERSON_AGGREGATE。姓名、性别编码及创建/修改时间直接或经函数映射；目标证件号、门诊/住院病历号取自汇总表。

相关模型：[PERSON_AGGREGATE](PERSON_AGGREGATE.md)、[person](../../../../../../04-models/hdw/person.md)。

## 字段定义

保留 DF 原始 column_type、column_precision、column_scale、position 及主键/非空标志；长度/精度不是转换后的物理 DDL（特别是日期、时间戳与整数）。本次无 column_comment、default_value 值，故释义由字段名推断，默认值均为未导出；否仅表示 DF 标志为 0。所有字段 auto_increment_1=0，实际自增机制、主外键及约束未核实。

| 位置 | 字段 | DF 类型 | precision | scale | 主键标志 | 非空标志 | 初步释义 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- |
| 0 | `PERSON_ID` | NUMERIC | 19 | 0 | 是 | 是 | 个人标识 |
| 1 | `PERSON_NO` | VARCHAR | 64 | 0 | 否 | 否 | 个人编号 |
| 2 | `FAMILY_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 姓 |
| 3 | `GIVEN_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 名 |
| 4 | `MID_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 中间名 |
| 5 | `FULL_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 全名 |
| 6 | `GENDER_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 性别·编码 |
| 7 | `BIRTH_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 出生·日期 |
| 8 | `BIRTH_TIME` | VARCHAR | 10 | 0 | 否 | 否 | 出生·时间 |
| 9 | `IDCARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 证件号码 |
| 10 | `MED_CARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 就诊卡·号码/代码 |
| 11 | `PHONE_NO` | VARCHAR | 64 | 0 | 否 | 否 | 电话·号码/代码 |
| 12 | `OMRN` | VARCHAR | 64 | 0 | 否 | 否 | 门诊病历号（缩写待核实） |
| 13 | `IMRN` | VARCHAR | 64 | 0 | 否 | 否 | 住院病历号（缩写待核实） |
| 14 | `NATIVE_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·省·编码 |
| 15 | `NATIVE_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·市·编码 |
| 16 | `NATIONALITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 国籍·编码 |
| 17 | `NATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 民族·编码 |
| 18 | `MARITAL_STATUS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 婚姻·状态·编码 |
| 19 | `PINYIN` | VARCHAR | 64 | 0 | 否 | 否 | 拼音 |
| 20 | `WUBI` | VARCHAR | 64 | 0 | 否 | 否 | 五笔 |
| 21 | `EDUCATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 学历·编码 |
| 22 | `DEGREE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 学位·编码 |
| 23 | `RELIGION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 宗教·编码 |
| 24 | `RESIDENCE_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 居住类型·编码 |
| 25 | `OCCUPATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 职业·编码 |
| 26 | `PROFESSIONAL_TITLE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 专业技术职称·编码 |
| 27 | `SPECIAL_CARE_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 特殊照护等级·编码 |
| 28 | `POVERTY_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 贫困等级·编码 |
| 29 | `PORTRAIT_URL` | VARCHAR | 256 | 0 | 否 | 否 | 头像地址 |
| 30 | `DOCUMENT_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 文档/证件·类型·编码 |
| 31 | `REAL_NAME_AUTH_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 实名认证·等级·编码 |
| 32 | `ENABLED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 启用·标志 |
| 33 | `MARRIAGE_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 婚姻·日期 |
| 34 | `PERSONNEL_CATEGORY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 人员类别·编码 |
| 35 | `SOURCE_HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 否 | 来源医院SOID |
| 36 | `RESIDENT_POPULATION_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 常住人口·标志 |
| 37 | `SPECIAL_TRIP_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 特殊出行（待核实）·标志 |
| 38 | `VIP_CARD_NO` | VARCHAR | 256 | 0 | 否 | 否 | VIP卡·号码/代码 |
| 39 | `PSYCHOTROPICS_RECORD_NO` | VARCHAR | 256 | 0 | 否 | 否 | 精神药品相关记录（待核实）·号码/代码 |
| 40 | `RESIDENTIAL_STATUS` | NUMERIC | 19 | 0 | 否 | 否 | 居住状态 |
| 41 | `EMPLOYEE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 员工·标识 |
| 42 | `EMPLOYEE_NO` | VARCHAR | 64 | 0 | 否 | 否 | 员工·号码/代码 |
| 43 | `SPECIAL_IDENTITY_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 特殊身份·类型·编码 |
| 44 | `INSURANCE_COMPANY_ID` | NUMERIC | 19 | 0 | 否 | 否 | 保险公司·标识 |
| 45 | `ECONOMIC_FACTOR_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 经济因素·编码 |
| 46 | `MPI` | VARCHAR | 64 | 0 | 否 | 否 | MPI标识（待核实） |
| 47 | `CREATION_CHANNEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 建档渠道·编码 |
| 48 | `PREMIUM_CUSTOMER_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 优质客户（待核实）·标志 |
| 49 | `THREE_NO_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 三无（定义待核实）·标志 |
| 50 | `THREE_NO_BIND_PERSON_ID` | NUMERIC | 19 | 0 | 否 | 否 | 三无（定义待核实）·绑定·个人标识 |
| 51 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 医院SOID（标识体系待核实） |
| 52 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 删除标志 |
| 53 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 创建时间 |
| 54 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 修改时间 |
| 55 | `ASSUMED_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 化名 |
| 56 | `PATIENT_PRIVACY_RULES_ID` | NUMERIC | 19 | 0 | 否 | 否 | 患者隐私规则·标识 |
| 57 | `NATIVE_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·区县·编码 |
| 58 | `NATIVE_TOWN_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 籍贯·乡镇·编码 |
| 59 | `RESEARCH_PROJECT_CODE_EXT` | VARCHAR | 50 | 0 | 否 | 否 | 研究项目·编码·扩展 |
| 60 | `HUMAN_SPECIES_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 人类类别（待核实）·编码 |
| 61 | `SOURCE_LOCATION` | NVARCHAR | 256 | 0 | 否 | 否 | 来源·位置 |
| 62 | `EMPLOYMENT_CLASSIFY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 就业分类·编码 |
| 63 | `RESEARCH_PROJECT_NAME` | VARCHAR | 512 | 0 | 否 | 否 | 研究项目·名称 |
| 64 | `SOURCE_COUNTRY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 来源·国家·编码 |
| 65 | `SMS_ENABLED_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 短信·启用·标志 |
| 66 | `RETURN_PATIENT_IDENTITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 返诊患者身份（待核实）·编码 |
| 67 | `FOREIGN_INFO` | NVARCHAR | 256 | 0 | 否 | 否 | 涉外信息 |
| 68 | `NATION_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 民族·名称 |
| 69 | `INP_MED_INSTI_INSUR_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 住院·医疗机构·保险·编码 |
| 70 | `SHIPPING_ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 邮寄·地址·详细信息 |
| 71 | `PERSONNEL_CATEGORY_NAME` | VARCHAR | 256 | 0 | 否 | 否 | 人员类别·名称 |
| 72 | `OUTP_MED_INSTI_INSUR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 门诊·医疗机构·保险·标识 |
| 73 | `OUTP_MED_INSTI_INSUR_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 门诊·医疗机构·保险·编码 |
| 74 | `COMPANY_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 单位·名称 |
| 75 | `COMPANY_TELEPHONE` | VARCHAR | 64 | 0 | 否 | 否 | 单位·电话 |
| 76 | `BIRTH_ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 出生·地址·详细信息 |
| 77 | `CONTACT_RELATIONSHIP_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 联系人/联系·关系·编码 |
| 78 | `PERMANENT_ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 长期/常住·地址·详细信息 |
| 79 | `BIZ_ROLE_ID` | NUMERIC | 19 | 0 | 否 | 否 | 业务角色标识 |
| 80 | `CONTACT_NAME` | VARCHAR | 256 | 0 | 否 | 否 | 联系人/联系·名称 |
| 81 | `INP_MED_INSTI_INSUR_NAME` | VARCHAR | 256 | 0 | 否 | 否 | 住院·医疗机构·保险·名称 |
| 82 | `HOUSE_HOLD_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 户籍·编码 |
| 83 | `CARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 卡·号码/代码 |
| 84 | `INP_MED_INSTI_INSUR_ID` | NUMERIC | 19 | 0 | 否 | 否 | 住院·医疗机构·保险·标识 |
| 85 | `NATIONALITY_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 国籍·名称 |
| 86 | `CONTACT_ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 联系人/联系·地址·详细信息 |
| 87 | `CONTACT_RELATIONSHIP_NAME` | VARCHAR | 64 | 0 | 否 | 否 | 联系人/联系·关系·名称 |
| 88 | `MARITAL_STATUS_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 婚姻·状态·名称 |
| 89 | `NATIVE_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 籍贯名称 |
| 90 | `OUTP_MED_INSTI_INSUR_NAME` | NVARCHAR | 256 | 0 | 否 | 否 | 门诊·医疗机构·保险·名称 |
| 91 | `RESIDENCE_ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 居住·地址·详细信息 |
| 92 | `GENDER` | VARCHAR | 32 | 0 | 否 | 否 | 性别 |
| 93 | `CONTACT_PHONE_NO` | VARCHAR | 64 | 0 | 否 | 否 | 联系人/联系·电话·号码/代码 |
| 94 | `EMPLOYMENT_CLASSIFY_NAME` | VARCHAR | 128 | 0 | 否 | 否 | 就业分类·名称 |

## 待核实事项

个人是否等于患者、编号唯一范围及记录有效规则待核实。不能以 PERSON_ID 直接统计就诊人次。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。
