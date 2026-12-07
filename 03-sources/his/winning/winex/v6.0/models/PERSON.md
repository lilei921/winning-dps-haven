# PERSON · 个人基础信息

> 核实状态：DF 作业快照，待数据库/正式模型核实。中文名称、字段释义及业务粒度为基于命名、结构与本作业的初步解读，不是厂商字段注释或已确认业务口径。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，实际产品版本待核实） |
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

## WxP 模型设计器元数据（补充观察，版本待核实）

> 本节为 2026-12-01 从 WxP 模型设计器取得的**补充观察**，不替换上文 DF 作业快照。两来源字段集合与释义均有差异，按 [05 源系统知识库设计](../../../../../../00-docs/design/05-source-system-knowledge.md#表级模型资产)并列记录、不互相覆盖。

### 来源与范围

| 属性 | 内容 |
| --- | --- |
| 元数据来源 | WxP 模型设计器，classId `2174AFB3-556B-412C-BB99-A19E4C95E668` |
| 项目集 / 模块 / 画布 | `WiNEX` / `WiNEX HIS` / `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`） |
| WxP 表说明 | 个人信息 |
| WxP 负责人 | 周钢 |
| 字段数 | 79（WxP 已观察），DF 快照 95，交集 69 |
| 核实状态 | WxP 模型设计器元数据，版本待核实；非数据库 catalog 或 DF 作业快照验证 |

### 字段集合差异

- **WxP 独有 10 个**（DF 快照无）：`ARRIVE_CITY_DATE`、`DEATH_DATE`、`GCP_SCHEME_NAME`、`GCP_SCHEME_NO`、`GCP_SUBJECT_NO`、`GCP_TYPE_CODE`、`LOCAL_RESIDENCE_FLAG`、`POPULATION_CATEGORY_CODE`、`REPORT_INPATIENT_NO`、`STAY_PERIOD`。
- **DF 快照独有 26 个**（WxP 无）：`NATION_NAME`、`INP_MED_INSTI_INSUR_CODE`、`SHIPPING_ADDR_DETAIL`、`PERSONNEL_CATEGORY_NAME`、`OUTP_MED_INSTI_INSUR_ID`、`OUTP_MED_INSTI_INSUR_CODE`、`COMPANY_NAME`、`COMPANY_TELEPHONE`、`BIRTH_ADDR_DETAIL`、`CONTACT_RELATIONSHIP_CODE`、`PERMANENT_ADDR_DETAIL`、`BIZ_ROLE_ID`、`CONTACT_NAME`、`INP_MED_INSTI_INSUR_NAME`、`CARD_NO`、`INP_MED_INSTI_INSUR_ID`、`NATIONALITY_NAME`、`CONTACT_ADDR_DETAIL`、`CONTACT_RELATIONSHIP_NAME`、`MARITAL_STATUS_NAME`、`NATIVE_NAME`、`OUTP_MED_INSTI_INSUR_NAME`、`RESIDENCE_ADDR_DETAIL`、`GENDER`、`CONTACT_PHONE_NO`、`EMPLOYMENT_CLASSIFY_NAME`。
- 字段集合不一致说明两来源**可能不是同一版本或同一层模型**；不据此判定谁对谁错，也不合并为单一权威字段表。

### 共有字段释义差异（摘录）

WxP 提供正式字段注释；DF 快照的"初步释义"为基于字段名的推断。同名同字段但含义不同时，以 WxP 注释作为**另一种来源的语义证据**，不直接替换推断，需业务或数据库元数据裁决。

| 字段 | WxP 字段注释 | DF 快照初步释义 |
| --- | --- | --- |
| `PERSON_NO` | 个人信息编码 | 个人编号 |
| `FULL_NAME` | 姓名 | 全名 |
| `OMRN` | 门诊号 | 门诊病历号（缩写待核实） |
| `IMRN` | 住院号 | 住院病历号（缩写待核实） |
| `MED_CARD_NO` | 医保卡号 | 就诊卡·号码/代码 |
| `MPI` | 患者主索引 | MPI标识（待核实） |
| `PINYIN` | 拼音码 | 拼音 |
| `WUBI` | 五笔码 | 五笔 |
| `DOCUMENT_TYPE_CODE` | 档案类型代码 | 文档/证件·类型·编码 |
| `RESIDENCE_TYPE_CODE` | 户籍类型代码 | 居住类型·编码 |
| `HOUSE_HOLD_CODE` | 户别类型代码 | 户籍·编码 |
| `PSYCHOTROPICS_RECORD_NO` | 精麻药品使用备案号 | 精神药品相关记录（待核实）·号码/代码 |
| `SPECIAL_CARE_LEVEL_CODE` | 关照等级代码 | 特殊照护等级·编码 |
| `OCCUPATION_CODE` | 从业状况代码 | 职业·编码 |
| `MARRIAGE_DATE` | 结婚日期 | 婚姻·日期 |
| `EMPLOYMENT_CLASSIFY_CODE` | 职业分类代码 | 就业分类·编码 |

### WxP 完整字段注释（79）

WxP 来源未提供类型、长度、精度、主键/非空标志及字段顺序，下表仅列字段名与注释。

| 字段 | WxP 字段注释 |
| --- | --- |
| `ARRIVE_CITY_DATE` | 抵达城市日期 |
| `ASSUMED_NAME` | 患者别名 |
| `BIRTH_DATE` | 出生日期 |
| `BIRTH_TIME` | 出生时间 |
| `CREATED_AT` | 创建日期时间 |
| `CREATION_CHANNEL_CODE` | 建档渠道代码 |
| `DEATH_DATE` | 死亡日期时间 |
| `DEGREE_CODE` | 学位代码 |
| `DOCUMENT_TYPE_CODE` | 档案类型代码 |
| `ECONOMIC_FACTOR_CODE` | 经济因素代码 |
| `EDUCATION_CODE` | 学历代码 |
| `EMPLOYEE_ID` | 员工标识 |
| `EMPLOYEE_NO` | 员工编码 |
| `EMPLOYMENT_CLASSIFY_CODE` | 职业分类代码 |
| `ENABLED_FLAG` | 启用标志 |
| `FAMILY_NAME` | 姓 |
| `FOREIGN_INFO` | 外籍 |
| `FULL_NAME` | 姓名 |
| `GCP_SCHEME_NAME` | GCP方案名称 |
| `GCP_SCHEME_NO` | GCP方案编号 |
| `GCP_SUBJECT_NO` | GCP受试者编号 |
| `GCP_TYPE_CODE` | 临床试验项目类型代码 |
| `GENDER_CODE` | 性别代码 |
| `GIVEN_NAME` | 名 |
| `HOSPITAL_SOID` | 医院SOID |
| `HOUSE_HOLD_CODE` | 户别类型代码 |
| `HUMAN_SPECIES_CODE` | 患者人种代码 |
| `IDCARD_NO` | 身份证号 |
| `IMRN` | 住院号 |
| `INSURANCE_COMPANY_ID` | 保险公司标识 |
| `IS_DEL` | 逻辑删除 |
| `LOCAL_RESIDENCE_FLAG` | 本市户籍标志 |
| `MARITAL_STATUS_CODE` | 婚姻状况代码 |
| `MARRIAGE_DATE` | 结婚日期 |
| `MED_CARD_NO` | 医保卡号 |
| `MID_NAME` | 中间名 |
| `MODIFIED_AT` | 最后修改日期时间 |
| `MPI` | 患者主索引 |
| `NATIONALITY_CODE` | 国籍代码 |
| `NATION_CODE` | 民族代码 |
| `NATIVE_CITY_CODE` | 籍贯-市（地区、州） |
| `NATIVE_COUNTY_CODE` | 籍贯-区县代码 |
| `NATIVE_PROV_CODE` | 籍贯-省（自治区、直辖市） |
| `NATIVE_TOWN_CODE` | 籍贯-乡镇、街道代码 |
| `OCCUPATION_CODE` | 从业状况代码 |
| `OMRN` | 门诊号 |
| `PATIENT_PRIVACY_RULES_ID` | 患者隐私规则标识 |
| `PERSONNEL_CATEGORY_CODE` | 人员类别代码 |
| `PERSON_ID` | 个人信息标识 |
| `PERSON_NO` | 个人信息编码 |
| `PHONE_NO` | 手机号 |
| `PINYIN` | 拼音码 |
| `POPULATION_CATEGORY_CODE` | 人群分类代码 |
| `PORTRAIT_URL` | 照片链接地址 |
| `POVERTY_LEVEL_CODE` | 贫困等级代码 |
| `PREMIUM_CUSTOMER_FLAG` | 高客标志 |
| `PROFESSIONAL_TITLE_CODE` | 职称代码 |
| `PSYCHOTROPICS_RECORD_NO` | 精麻药品使用备案号 |
| `REAL_NAME_AUTH_LEVEL_CODE` | 实名认证级别代码 |
| `RELIGION_CODE` | 宗教信仰代码 |
| `REPORT_INPATIENT_NO` | 报病号 |
| `RESEARCH_PROJECT_CODE_EXT` | 科研项目码 |
| `RESEARCH_PROJECT_NAME` | 科研项目名称 |
| `RESIDENCE_TYPE_CODE` | 户籍类型代码 |
| `RESIDENTIAL_STATUS` | 居住状态 |
| `RESIDENT_POPULATION_FLAG` | 是否常住人口标志 |
| `RETURN_PATIENT_IDENTITY_CODE` | 回国患者身份代码 |
| `SMS_ENABLED_FLAG` | 是否愿意接收短信标志 |
| `SOURCE_COUNTRY_CODE` | 来源地国家代码 |
| `SOURCE_HOSPITAL_SOID` | 建档医疗机构 |
| `SOURCE_LOCATION` | 来源地 |
| `SPECIAL_CARE_LEVEL_CODE` | 关照等级代码 |
| `SPECIAL_IDENTITY_TYPE_CODE` | 特殊身份类型代码 |
| `SPECIAL_TRIP_FLAG` | 是否专程来本埠标志 |
| `STAY_PERIOD` | 居留期限 |
| `THREE_NO_BIND_PERSON_ID` | 三无人员绑定的患者标识 |
| `THREE_NO_FLAG` | 三无人员标志 |
| `VIP_CARD_NO` | VIP卡号 |
| `WUBI` | 五笔码 |

### 本节待核实事项

- WxP 元数据与 DF 快照的字段集合差异是版本差异、逻辑模型与物理表差异还是来源错误，未确认。
- WxP 注释如 `MPI=患者主索引`、`OMRN=门诊号` 与 DF 快照的推断释义不同，需数据库 catalog 或业务确认后裁决；本节不指定哪一方为权威。
- WxP 未提供类型、主键与非空，不能用于修正上文 DF 快照的物理属性。
- WxP 血缘查询中 PERSON 作为源有 246 条关系、核心键 `PERSON_ID` 179 条，属平台元数据统计，未作为源系统表间约束证据。

### 本节证据

- WxP MCP `model_query_table_info("PERSON")` → classId `2174AFB3-556B-412C-BB99-A19E4C95E668`，显示名"个人信息"，负责人周钢，项目 WiNEX；查询日期 2026-12-01。
- WxP MCP `model_query_fields_by_table_name(projectName="WiNEX", tableName="PERSON")` → 79 条字段注释，已逐项列于上表。
- WxP MCP `model_analyze(classId)` → `context.projectSet=WiNEX`、`component=患者档案`、`moduleName=WiNEX HIS`、`tableName=PERSON`。
- 字段集合差异由本节 79 字段与上文 DF 快照 95 字段做集合比较得出。

## 待核实事项

个人是否等于患者、编号唯一范围及记录有效规则待核实。不能以 PERSON_ID 直接统计就诊人次。

## 证据

- [WiNEX-患者信息.json](../../../../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)（提取基线 Commit `d09b5b4`，源 blob `e923e55941fec4d660444541049ab5b4ac8db5de`）。
- 表记录与字段通过 `etl_task_table.id = etl_task_column.table_id` 并核对 task_id 关联。Task：`person`。
- 业务用途及关联依据为该作业的 etl_task_step、etl_task_step_join、etl_task_mapping；实际数据、数据库 catalog 与原始 Excel 尚未独立校验。

## WxP 模型设计器元数据（2026-12-07 采集）

> 与上文来源**并列保留、不互相覆盖**。以下为 WxP 模型设计器（`moduleName=WiNEX HIS`，画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`）登记值；类型为 `java.*` 逻辑类型，不是物理 DDL。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 是 | 是 | 个人信息标识是个人信息表的唯一标识 | — |
| 1 | `PERSON_NO` | 个人信息编码 | java.lang.String | 64 | 0 | 否 | 否 | 个人信息在编码体系中的编码 | — |
| 2 | `FAMILY_NAME` | 姓 | java.lang.String | 64 | 0 | 否 | 否 | 个体在公安户籍管理部门正式登记注册的姓氏 | — |
| 3 | `GIVEN_NAME` | 名 | java.lang.String | 64 | 0 | 否 | 否 | 个体在公安户籍管理部门正式登记注册的名称 | — |
| 4 | `MID_NAME` | 中间名 | java.lang.String | 128 | 0 | 否 | 否 | 个体在公安户籍管理部门正式登记注册的姓氏和名称之间的名字 | — |
| 5 | `FULL_NAME` | 姓名 | java.lang.String | 128 | 0 | 否 | 否 | 个体在公安户籍管理部门正式登记注册的姓氏和名称 | — |
| 6 | `GENDER_CODE` | 性别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体生理性别在特定编码体系中的代码 | 生理性别代码 |
| 7 | `BIRTH_DATE` | 出生日期 | java.time.LocalDate | 0 | 0 | 否 | 否 | 个体出生当天的公元纪年日期的完整描述 | — |
| 8 | `BIRTH_TIME` | 出生时间 | java.lang.String | 10 | 0 | 否 | 否 | 出生当时的公元纪年的完整时间 | — |
| 9 | `IDCARD_NO` | 身份证号 | java.lang.String | 64 | 0 | 否 | 否 | 个体的身份证件上的唯一法定标识符 | — |
| 10 | `MED_CARD_NO` | 医保卡号 | java.lang.String | 64 | 0 | 否 | 否 | 患者所参加的医疗保险使用的卡号 | — |
| 11 | `PHONE_NO` | 手机号 | java.lang.String | 64 | 0 | 否 | 否 | 患者档案中个人手机号 | — |
| 12 | `OMRN` | 门诊号 | java.lang.String | 64 | 0 | 否 | 否 | 按照某一特定编码规则赋予门诊就诊对象的顺序号 | — |
| 13 | `IMRN` | 住院号 | java.lang.String | 64 | 0 | 否 | 否 | 按照某一特定编码规则赋予住院就诊对象的顺序号 | — |
| 14 | `NATIVE_PROV_CODE` | 籍贯-省（自治区、直辖市） | java.lang.Long | 19 | 0 | 否 | 否 | 患者祖居地或原籍所在地的省、自治区或直辖市名称 | — |
| 15 | `NATIVE_CITY_CODE` | 籍贯-市（地区、州） | java.lang.Long | 19 | 0 | 否 | 否 | 患者祖居地或原籍所在地的市、地区或州的名称 | — |
| 16 | `NATIVE_COUNTY_CODE` | 籍贯-区县代码 | java.lang.Long | 19 | 0 | 否 | 否 | 籍贯-区县代码 | 行政区划代码 |
| 17 | `NATIVE_TOWN_CODE` | 籍贯-乡镇、街道代码 | java.lang.Long | 19 | 0 | 否 | 否 | 籍贯-乡镇、街道代码 | 行政区划代码 |
| 18 | `NATIONALITY_CODE` | 国籍代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体所属国籍在特定编码体系中的代码 | 世界各国和地区名称代码 |
| 19 | `NATION_CODE` | 民族代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体所属民族的类别再特定编码体系中的代码 | 民族类别代码 |
| 20 | `MARITAL_STATUS_CODE` | 婚姻状况代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体当前婚姻状况在特定编码体系中的代码 | 婚姻状况（国标）代码 |
| 21 | `PINYIN` | 拼音码 | java.lang.String | 64 | 0 | 否 | 否 | 拼音码 | — |
| 22 | `WUBI` | 五笔码 | java.lang.String | 64 | 0 | 否 | 否 | 五笔码 | — |
| 23 | `EDUCATION_CODE` | 学历代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体受教育最高程度的类别在特定编码体系中的代码 | 学历（国标）代码 |
| 24 | `DEGREE_CODE` | 学位代码 | java.lang.Long | 19 | 0 | 否 | 否 | 学位代码在特定编码体系中的代码 | 学位（卫宁标）代码 |
| 25 | `RELIGION_CODE` | 宗教信仰代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体的宗教信仰再特定编码体系中的代码 | 宗教信仰代码 |
| 26 | `RESIDENCE_TYPE_CODE` | 户籍类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识本人户籍类型的代码 | — |
| 27 | `OCCUPATION_CODE` | 从业状况代码 | java.lang.Long | 19 | 0 | 否 | 否 | 个体从事职业所属类别在特定编码体系中的代码 | 从业状况(个人身份)代码 |
| 28 | `EMPLOYMENT_CLASSIFY_CODE` | 职业分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 职业分类 | 职业分类与代码(2015版) |
| 29 | `PROFESSIONAL_TITLE_CODE` | 职称代码 | java.lang.Long | 19 | 0 | 否 | 否 | 职称在特定编码体系中的代码 | 专业技术职务代码 |
| 30 | `SPECIAL_CARE_LEVEL_CODE` | 关照等级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 关照等级在特定编码体系中的代码 | 关照等级代码 |
| 31 | `POVERTY_LEVEL_CODE` | 贫困等级代码 | java.lang.Long | 19 | 0 | 否 | 否 | 贫困等级在特定编码体系中的代码 | 贫困等级代码 |
| 32 | `PORTRAIT_URL` | 照片链接地址 | java.lang.String | 256 | 0 | 否 | 否 | 患者档案中个人信息照片链接地址 | — |
| 33 | `DOCUMENT_TYPE_CODE` | 档案类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 档案类型在特定编码体系中的代码 | 档案类型代码 |
| 34 | `REAL_NAME_AUTH_LEVEL_CODE` | 实名认证级别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 实名认证级别在特定编码体系中的代码 | 实名认证等级代码 |
| 35 | `ENABLED_FLAG` | 启用标志 | java.lang.Long | 19 | 0 | 否 | 否 | 标识个人信息是否启用 | 标志代码 |
| 36 | `MARRIAGE_DATE` | 结婚日期 | java.time.LocalDate | 0 | 0 | 否 | 否 | 个体当前婚姻办理结婚登记的公元纪年日期 | — |
| 37 | `PERSONNEL_CATEGORY_CODE` | 人员类别代码 | java.lang.Long | 19 | 0 | 否 | 否 | 患者类别的标识代码 | — |
| 38 | `SOURCE_HOSPITAL_SOID` | 建档医疗机构 | java.lang.Long | 19 | 0 | 否 | 否 | 建档医疗机构 | — |
| 39 | `RESIDENT_POPULATION_FLAG` | 是否常住人口标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否是常住人口标志 | — |
| 40 | `SPECIAL_TRIP_FLAG` | 是否专程来本埠标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否专程来本埠标志 | — |
| 41 | `VIP_CARD_NO` | VIP卡号 | java.lang.String | 256 | 0 | 否 | 否 | VIP卡号 | — |
| 42 | `PSYCHOTROPICS_RECORD_NO` | 精麻药品使用备案号 | java.lang.String | 256 | 0 | 否 | 否 | 精麻药品使用备案号在编码体系中的代码 | — |
| 43 | `RESIDENTIAL_STATUS` | 居住状态 | java.lang.Long | 19 | 0 | 否 | 否 | 居民居住状态在特定编码体系中的代码 | — |
| 44 | `EMPLOYEE_ID` | 员工标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人信息中的员工标识 | — |
| 45 | `EMPLOYEE_NO` | 员工编码 | java.lang.String | 64 | 0 | 否 | 否 | 员工在编码体系中的编码 | — |
| 46 | `SPECIAL_IDENTITY_TYPE_CODE` | 特殊身份类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 特殊身份类型代码 | — |
| 47 | `INSURANCE_COMPANY_ID` | 保险公司标识 | java.lang.Long | 19 | 0 | 否 | 否 | 个人信息中的保险公司标识 | — |
| 48 | `ECONOMIC_FACTOR_CODE` | 经济因素代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者经济状况的代码 | — |
| 49 | `MPI` | 患者主索引 | java.lang.String | 64 | 0 | 否 | 否 | 患者主索引信息在编码体系中的代码 | — |
| 50 | `CREATION_CHANNEL_CODE` | 建档渠道代码 | java.lang.Long | 19 | 0 | 否 | 否 | 标识患者建档渠道在特定编码体系中的代码 | — |
| 51 | `PREMIUM_CUSTOMER_FLAG` | 高客标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否是高客标志 | — |
| 52 | `THREE_NO_FLAG` | 三无人员标志 | java.lang.Long | 19 | 0 | 否 | 否 | 三无人员标志 | — |
| 53 | `THREE_NO_BIND_PERSON_ID` | 三无人员绑定的患者标识 | java.lang.Long | 19 | 0 | 否 | 否 | 三无人员绑定的患者标识 | — |
| 54 | `ASSUMED_NAME` | 患者别名 | java.lang.String | 128 | 0 | 否 | 否 | 患者别名 | — |
| 55 | `PATIENT_PRIVACY_RULES_ID` | 患者隐私规则标识 | java.lang.Long | 19 | 0 | 否 | 否 | 患者隐私规则标识 | — |
| 56 | `HUMAN_SPECIES_CODE` | 患者人种代码 | java.lang.Long | 19 | 0 | 否 | 否 | 患者人种 | 人种代码 |
| 57 | `SOURCE_LOCATION` | 来源地 | java.lang.String | 256 | 0 | 否 | 否 | 来源地 | — |
| 58 | `SOURCE_COUNTRY_CODE` | 来源地国家代码 | java.lang.Long | 19 | 0 | 否 | 否 | 来源地国家 | 世界各国和地区名称代码 |
| 59 | `RETURN_PATIENT_IDENTITY_CODE` | 回国患者身份代码 | java.lang.Long | 19 | 0 | 否 | 否 | 回国患者身份 | 回国患者身份代码 |
| 60 | `RESEARCH_PROJECT_CODE_EXT` | 科研项目码 | java.lang.String | 50 | 0 | 否 | 否 | 科研项目码 | — |
| 61 | `RESEARCH_PROJECT_NAME` | 科研项目名称 | — | 512 | 0 | 否 | 否 | 科研项目名称 | — |
| 62 | `GCP_SCHEME_NO` | GCP方案编号 | java.lang.String | 256 | 0 | 否 | 否 | GCP方案编号 | — |
| 63 | `GCP_SCHEME_NAME` | GCP方案名称 | java.lang.String | 512 | 0 | 否 | 否 | GCP方案名称 | — |
| 64 | `GCP_SUBJECT_NO` | GCP受试者编号 | java.lang.String | 256 | 0 | 否 | 否 | GCP受试者编号 | — |
| 65 | `SMS_ENABLED_FLAG` | 是否愿意接收短信标志 | java.lang.Long | 19 | 0 | 否 | 否 | 是否愿意接收短信标志 | 标志代码 |
| 66 | `GCP_TYPE_CODE` | 临床试验项目类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 临床试验项目类型代码 | 临床试验项目类型代码 |
| 67 | `FOREIGN_INFO` | 外籍 | java.lang.String | 256 | 0 | 否 | 否 | 外籍 | — |
| 68 | `HOUSE_HOLD_CODE` | 户别类型代码 | java.lang.Long | 19 | 0 | 否 | 否 | 户别类型 | 户籍性质代码 |
| 69 | `DEATH_DATE` | 死亡日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | 死亡日期时间 | — |
| 70 | `STAY_PERIOD` | 居留期限 | java.lang.String | 256 | 0 | 否 | 否 | 居留期限，比如居住满6个月 | — |
| 71 | `LOCAL_RESIDENCE_FLAG` | 本市户籍标志 | java.lang.Long | 19 | 0 | 否 | 否 | 本市户籍标志 | — |
| 72 | `POPULATION_CATEGORY_CODE` | 人群分类代码 | java.lang.Long | 19 | 0 | 否 | 否 | 人群分类 | 人群分类代码 |
| 73 | `ARRIVE_CITY_DATE` | 抵达城市日期 | java.util.Date | — | 0 | 否 | 否 | 抵达城市日期 | — |
| 74 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 是 | — | — |
| 75 | `REPORT_INPATIENT_NO` | 报病号 | java.lang.String | 128 | 0 | 否 | 否 | 报病号 | — |
| 76 | `IS_DEL` | 逻辑删除 | java.lang.Boolean | — | 0 | 否 | 是 | — | — |
| 77 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 是 | — | — |
| 78 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |

本节的待核实事项与同批采集的其他表一致：物理类型、长度语义、默认值、自增、索引与主外键约束未从设计器导出；字段顺序为设计器返回顺序；表/字段说明为设计器登记值，业务口径未确认。
