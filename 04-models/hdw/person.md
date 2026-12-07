# person · 个人信息

> HDW 侧表结构快照，从 DF 作业 JSON 提取；**DF 作业快照，待核实**。
> 仅代表该作业已导出的字段，不等同数据库完整结构或已评审的正式标准模型。

## 基本信息

| 项目 | 内容 |
| --- | --- |
| 所属仓库 | HDW |
| 数据库类型 | Greenplum（PostgreSQL） |
| 登记数据库 | `HOSPITAL_HDW_GA2604`（作业数据源登记，非核实结果） |
| Schema | `public` |
| 表名 | `person` |
| 表说明 | C.11.9.01.01.1.001 个人信息 #PERSON# |
| 适用版本 | 未标明（作业原登记 V1.0，源模型已统一归入 WiNEX v6.0，不代表 HDW 模型版本） |
| 作业角色 | 目标表 |
| 快照状态 | DF 作业快照，待核实 |

## 模型解读

标准个人基础信息模型；快照主键标志为 person_id、pat_scope_id、hospital_soid、sys_soid。不是就诊人次粒度。

主要来源 PERSON 与 PERSON_AGGREGATE；person_id 取 PERSON.PERSON_ID，idcard_no、identity_no 取 PERSON_AGGREGATE.IDCARD_NO，omrn/imrn 取汇总表，gender_code/name 通过 valueMapping，gender_no 通过 valueset。

相关模型：[PERSON](../../03-sources/his/winning/winex/v6.0/models/PERSON.md)、[PERSON_AGGREGATE](../../03-sources/his/winning/winex/v6.0/models/PERSON_AGGREGATE.md)、[VALUE_SET](../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md)、[value_mapping](value_mapping.md)、[basedata_organization](basedata_organization.md)。

## 字段清单

共 106 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值；说明列为基于字段命名的初步中文释义，非正式字段注释，默认值未导出；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 初步释义 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `person_id` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 个人标识 |
| 1 | `person_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 个人编号 |
| 2 | `pat_scope_id` | SMALLINT | 5 | 0 | 是 | 是 | 否 | 患者范围标识（语义待核实） |
| 3 | `family_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 姓 |
| 4 | `given_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 名 |
| 5 | `mid_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 中间名 |
| 6 | `full_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 全名 |
| 7 | `idcard_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件·类型·编码 |
| 8 | `idcard_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件·类型·号码/代码 |
| 9 | `idcard_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 证件·类型·名称 |
| 10 | `idcard_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 证件号码 |
| 11 | `identity_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 身份·类型·编码 |
| 12 | `identity_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 身份·类型·号码/代码 |
| 13 | `identity_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 身份·类型·名称 |
| 14 | `identity_no` | VARCHAR | 20 | 0 | 否 | 否 | 否 | 身份号码 |
| 15 | `busi_insur_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 商业保险·标志 |
| 16 | `armymen_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 军人·标志 |
| 17 | `armymen_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 军人·类型·号码/代码 |
| 18 | `armymen_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 军人·类型·名称 |
| 19 | `gender_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 性别·编码 |
| 20 | `gender_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 性别·号码/代码 |
| 21 | `gender_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 性别·名称 |
| 22 | `birth_date` | DATE | 13 | 0 | 否 | 否 | 否 | 出生·日期 |
| 23 | `birth_time` | VARCHAR | 10 | 0 | 否 | 否 | 否 | 出生·时间 |
| 24 | `native_prov_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 籍贯·省·编码 |
| 25 | `native_prov_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 籍贯·省·号码/代码 |
| 26 | `native_prov_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 籍贯·省·名称 |
| 27 | `native_city_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 籍贯·市·编码 |
| 28 | `native_city_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 籍贯·市·号码/代码 |
| 29 | `native_city_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 籍贯·市·名称 |
| 30 | `nationality_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 国籍·编码 |
| 31 | `nationality_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 国籍·号码/代码 |
| 32 | `nationality_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 国籍·名称 |
| 33 | `nation_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 民族·编码 |
| 34 | `nation_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 民族·号码/代码 |
| 35 | `nation_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 民族·名称 |
| 36 | `marital_status_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 婚姻·状态·编码 |
| 37 | `marital_status_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 婚姻·状态·号码/代码 |
| 38 | `marital_status_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 婚姻·状态·名称 |
| 39 | `marriage_date` | DATE | 13 | 0 | 否 | 否 | 否 | 婚姻·日期 |
| 40 | `pinyin` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 拼音 |
| 41 | `wubi` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 五笔 |
| 42 | `education_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 学历·编码 |
| 43 | `education_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 学历·号码/代码 |
| 44 | `education_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 学历·名称 |
| 45 | `degree_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 学位·编码 |
| 46 | `degree_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 学位·号码/代码 |
| 47 | `degree_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 学位·名称 |
| 48 | `religion_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 宗教·编码 |
| 49 | `religion_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 宗教·号码/代码 |
| 50 | `religion_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 宗教·名称 |
| 51 | `residence_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 居住类型·编码 |
| 52 | `residence_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 居住类型·号码/代码 |
| 53 | `residence_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 居住类型·名称 |
| 54 | `occupation_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 职业·编码 |
| 55 | `occupation_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 职业·号码/代码 |
| 56 | `occupation_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 职业·名称 |
| 57 | `professional_title_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 专业技术职称·编码 |
| 58 | `professional_title_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 专业技术职称·号码/代码 |
| 59 | `professional_title_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 专业技术职称·名称 |
| 60 | `special_care_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 特殊照护等级·编码 |
| 61 | `special_care_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 特殊照护等级·号码/代码 |
| 62 | `special_care_level_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 特殊照护等级·名称 |
| 63 | `poverty_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 贫困等级·编码 |
| 64 | `poverty_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 贫困等级·号码/代码 |
| 65 | `poverty_level_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 贫困等级·名称 |
| 66 | `portrait_url` | VARCHAR | 256 | 0 | 否 | 否 | 否 | 头像地址 |
| 67 | `document_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 文档/证件·类型·编码 |
| 68 | `document_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 文档/证件·类型·号码/代码 |
| 69 | `document_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 文档/证件·类型·名称 |
| 70 | `source_hospital_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 来源医院SOID |
| 71 | `real_name_auth_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 实名认证·等级·编码 |
| 72 | `real_name_auth_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 实名认证·等级·号码/代码 |
| 73 | `real_name_auth_level_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 实名认证·等级·名称 |
| 74 | `personnel_category_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 人员类别·编码 |
| 75 | `personnel_category_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 人员类别·号码/代码 |
| 76 | `personnel_category_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 人员类别·名称 |
| 77 | `resident_population_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 常住人口·标志 |
| 78 | `residential_status` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 居住状态 |
| 79 | `residential_status_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 居住状态代码 |
| 80 | `residential_status_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 居住状态名称 |
| 81 | `economic_factor_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 经济因素·编码 |
| 82 | `economic_factor_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 经济因素·号码/代码 |
| 83 | `economic_factor_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 经济因素·名称 |
| 84 | `omrn` | VARCHAR | 24 | 0 | 否 | 否 | 否 | 门诊病历号（缩写待核实） |
| 85 | `imrn` | VARCHAR | 24 | 0 | 否 | 否 | 否 | 住院病历号（缩写待核实） |
| 86 | `case_no` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 病案号 |
| 87 | `empi_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | EMPI号码 |
| 88 | `enabled_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 启用·标志 |
| 89 | `return_patient_identity_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 返诊患者身份（待核实）·编码 |
| 90 | `return_patient_identity_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 返诊患者身份（待核实）·号码/代码 |
| 91 | `return_patient_identity_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | 返诊患者身份（待核实）·名称 |
| 92 | `secrecy_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 保密等级·编码 |
| 93 | `secrecy_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 保密等级·号码/代码 |
| 94 | `hospital_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 医院SOID（标识体系待核实） |
| 95 | `sys_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | 来源系统SOID（标识体系待核实） |
| 96 | `is_del` | SMALLINT | 5 | 0 | 否 | 否 | 否 | 删除标志 |
| 97 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 创建时间 |
| 98 | `modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 修改时间 |
| 99 | `hosp_scope_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 医院范围SOID（语义待核实） |
| 100 | `sys_data_source` | VARCHAR | 32 | 0 | 否 | 否 | 否 | 系统数据来源 |
| 101 | `is_sync` | VARCHAR | 8 | 0 | 否 | 否 | 否 | 同步标志 |
| 102 | `local_created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 本地创建时间 |
| 103 | `local_modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | 本地修改时间 |
| 104 | `source_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 源表创建时间相关字段（语义待核实） |
| 105 | `local_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | 本地表创建时间相关字段（语义待核实） |

## 待核实事项

empi_no 等配置未给出源表达式；person 表中证件和身份号码本案例来自同一字段，不代表两者业务含义相同。实际粒度、复合键、跨系统标识及有效记录需核实。
本案例的 106 条映射记录覆盖目标字段，9 条未提供 source_column_name（`idcard_type_name`、`identity_type_name`、`busi_insur_flag`、`armymen_flag`、`armymen_type_no`、`armymen_type_name`、`empi_no`、`secrecy_level_code`、`secrecy_level_no`）；不能据此断言实际写入为空。字段转换和执行配置以原 Job 为准。

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794617876480`：Task `person`（`task_id=268865523863279616`），table_group=TARGET，字段 `etl_task_column.table_id=462794617876480`
- 字段行数与去重：106 行，去重后 106 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
