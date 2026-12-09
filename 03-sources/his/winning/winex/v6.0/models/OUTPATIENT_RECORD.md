# OUTPATIENT_RECORD

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（winning；沿用仓库 HIS 产品分类） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；原未登记版本） |
| 数据库类型 | Oracle |
| Schema | `WINDBA` |
| 表名 | `OUTPATIENT_RECORD` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 98 |
| DF 主键标志 | `ENCOUNTER_ID` |
| 作业角色 | 源表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `ENCOUNTER_ID` | NUMERIC | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `OMRN` | VARCHAR | 30 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `OUTPATIENT_RET_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `HOSPITAL_SOID` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 5 | `IS_DEL` | NUMERIC | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 6 | `CREATED_AT` | TIMESTAMP | 7 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 7 | `MODIFIED_AT` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `BIRTH_DATE` | TIMESTAMP | 7 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `BIRTH_TIME` | VARCHAR | 10 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `NATIVE_PROV_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `NATIVE_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `FAMILY_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `GIVEN_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `MID_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `FULL_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `PINYIN` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `WUBI` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `CONTACT_FAMILY_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `CONTACT_GIVEN_NAME` | NVARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `CONTACT_MID_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `CONTACT_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `CONTACT_TELEPHONE_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `GENDER_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `AGE` | NVARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `AGE_SEGMENT_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `AGE_NUMERIC` | NUMERIC | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `NATIONALITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `NATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `RELIGION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `MARITAL_STATUS_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `IDCARD_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `IDCARD_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `IDENTITY_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `IDENTITY_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `TELEPHONE_NO` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `EDUCATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `DEGREE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `OCCUPATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `PROFESSIONAL_TITLE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `POVERTY_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `SPECIAL_CARE_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `PATIENT_SECRET_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `ADDR_COUNTRY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `ADDR_PROVINCE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `ADDR_CITY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `ADDR_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `ADDR_TOWN_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `ADDR_VILLAGE` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `ADDR_HOUSE_NO` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `POSTAL_CODE` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `ADDR_DETAIL` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `COMPANY_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `COMPANY_NATURE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `COMPANY_TELEPHONE` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `PORTRAIT_URL` | NVARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `REAL_NAME_AUTH_LEVEL_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `DOCUMENT_TYPE_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `CHILD_FLAG` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `INVOICE_ORG_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `EMPI` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `HEALTH_CARE_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `INSURANCE_CARE_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `PATIENT_PRIVACY_RULES_ID` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `NATIVE_COUNTY_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `NATIVE_TOWN_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `RETIREMENT_ACCOUNT_NO` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `SECOND_NAME` | NVARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `DOCUMENT_TYPE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `POVERTY_LEVEL_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `NATIVE_CITY_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `ADDR_PROVINCE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `COMPANY_NATURE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `IDENTITY_TYPE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `DEGREE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `ADDR_TOWN_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `SPECIAL_CARE_LEVEL_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `ADDR_CITY_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `OCCUPATION_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `NATIONALITY_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `MARITAL_STATUS_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `OUTPATIENT_RET_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `NATIVE_COUNTY_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `ADDR_COUNTY_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `RELIGION_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 85 | `NATIVE_TOWN_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `PROFESSIONAL_TITLE_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `ADDR_COUNTRY_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `EDUCATION_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `REAL_NAME_AUTH_LEVEL_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `NATION_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `NATIVE_PROV_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 92 | `IDCARD_TYPE_DES` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 93 | `PATIENT_SECRET_LEVEL_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 94 | `GENDER_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 95 | `AGE_SEGMENT_DES` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 96 | `IDENTITY_VERIFICATION_CODE` | NUMERIC | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 97 | `INTERNET_BUY_FLAG` | NUMERIC | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 98 | `CALL_SERIAL_NUM` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |

## 来源与核实

- [winex_batch1.json](../../../../../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `outpatient_record`（`531128499130368`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531351213420544`，并核对 job_id、task_id、table_name。
- 98 条字段记录，98 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
