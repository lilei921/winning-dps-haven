# person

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
| 适用版本 | 未标明（作业的 V1.0 为 WiNEX 源系统版本，不代表 HDW 模型版本） |
| 作业角色 | 目标表 |
| 快照状态 | DF 作业快照，待核实 |

## 字段清单

共 106 个已观察字段（去重后；按来源 `position` 排序）。来源未提供字段说明与默认值，故不记录；`column_jdbc_type` 为 DF 导出内部编码，不作为物理类型属性。

| 顺序 | 字段名 | 类型 | 精度 | 小数位 | 主键 | 非空 | 自增 | 说明 |
| ---: | --- | --- | ---: | ---: | :---: | :---: | :---: | --- |
| 0 | `person_id` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 1 | `person_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 2 | `pat_scope_id` | SMALLINT | 5 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 3 | `family_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 4 | `given_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 5 | `mid_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 6 | `full_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 7 | `idcard_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 8 | `idcard_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 9 | `idcard_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 10 | `idcard_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 11 | `identity_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 12 | `identity_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 13 | `identity_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 14 | `identity_no` | VARCHAR | 20 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 15 | `busi_insur_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 16 | `armymen_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 17 | `armymen_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 18 | `armymen_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 19 | `gender_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 20 | `gender_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 21 | `gender_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 22 | `birth_date` | DATE | 13 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 23 | `birth_time` | VARCHAR | 10 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 24 | `native_prov_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 25 | `native_prov_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 26 | `native_prov_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 27 | `native_city_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 28 | `native_city_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 29 | `native_city_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 30 | `nationality_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 31 | `nationality_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 32 | `nationality_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 33 | `nation_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 34 | `nation_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 35 | `nation_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 36 | `marital_status_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 37 | `marital_status_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 38 | `marital_status_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 39 | `marriage_date` | DATE | 13 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 40 | `pinyin` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 41 | `wubi` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 42 | `education_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 43 | `education_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 44 | `education_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 45 | `degree_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 46 | `degree_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 47 | `degree_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 48 | `religion_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 49 | `religion_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 50 | `religion_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 51 | `residence_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 52 | `residence_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 53 | `residence_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 54 | `occupation_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 55 | `occupation_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 56 | `occupation_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 57 | `professional_title_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 58 | `professional_title_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 59 | `professional_title_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 60 | `special_care_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 61 | `special_care_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 62 | `special_care_level_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 63 | `poverty_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 64 | `poverty_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 65 | `poverty_level_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 66 | `portrait_url` | VARCHAR | 256 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 67 | `document_type_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 68 | `document_type_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 69 | `document_type_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 70 | `source_hospital_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 71 | `real_name_auth_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 72 | `real_name_auth_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 73 | `real_name_auth_level_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 74 | `personnel_category_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 75 | `personnel_category_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 76 | `personnel_category_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 77 | `resident_population_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 78 | `residential_status` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 79 | `residential_status_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 80 | `residential_status_name` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 81 | `economic_factor_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 82 | `economic_factor_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 83 | `economic_factor_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 84 | `omrn` | VARCHAR | 24 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 85 | `imrn` | VARCHAR | 24 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 86 | `case_no` | VARCHAR | 32 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 87 | `empi_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 88 | `enabled_flag` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 89 | `return_patient_identity_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 90 | `return_patient_identity_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 91 | `return_patient_identity_name` | VARCHAR | 128 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 92 | `secrecy_level_code` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 93 | `secrecy_level_no` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 94 | `hospital_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 95 | `sys_soid` | VARCHAR | 64 | 0 | 是 | 是 | 否 | —（来源未提供） |
| 96 | `is_del` | SMALLINT | 5 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 97 | `created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 98 | `modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 99 | `hosp_scope_soid` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 100 | `sys_data_source` | VARCHAR | 32 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 101 | `is_sync` | VARCHAR | 8 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 102 | `local_created_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 103 | `local_modified_at` | TIMESTAMP | 29 | 6 | 否 | 否 | 否 | —（来源未提供） |
| 104 | `source_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |
| 105 | `local_table_created_at` | VARCHAR | 64 | 0 | 否 | 否 | 否 | —（来源未提供） |

## 来源与核实

- 提取来源：`05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json`（`schemaVersion=1`，原始工作簿 `WiNEX-患者信息_20261201094934.xlsx`）。
- `etl_task_table.id=462794617876480`：Task `person`（`task_id=268865523863279616`），table_group=TARGET，字段 `etl_task_column.table_id=462794617876480`
- 字段行数与去重：106 行，去重后 106 个字段。
- 跨 Task 属性冲突：无（按字段名比较物理属性一致）
- 待核实：物理结构以数据库 catalog 为准，标准语义以正式模型设计和业务确认为准；主键、非空、类型精度均来自作业导出标志，未核实。
- 2026-12-01 尝试通过 hdw-163 连接核实：对应数据库 public schema 未发现该表，无法用 catalog 验证。
