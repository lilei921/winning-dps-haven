# outpatient_record

> 核实状态：DF 作业快照，待数据库 catalog 与正式模型核实。仅记录本次导出观察到的字段及属性，不推断缺失值、业务释义、约束或实际 DDL。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODS（WiNEX 原始同步层） |
| 适用版本 | 未登记，待核实 |
| 数据库类型 | Greenplum |
| Schema | `ods_win60` |
| 表名 | `outpatient_record` |
| 对象类型 | TABLE |
| 导出表说明 | 未导出 |
| 字段数 | 100 |
| DF 主键标志 | `encounter_id` |
| 作业角色 | 目标表 |

## 字段定义

按原始 `position` 排序；DF 类型、precision、scale 和标志原样保留，不能直接视为物理 DDL。否表示 DF 标志为 0；未导出表示快照无此值，不等同于数据库不存在约束或默认值。

| 位置 | 字段 | DF 类型 | precision | scale | 主键 | 非空 | 自增 | 默认值 | 导出注释 |
| ---: | --- | --- | ---: | ---: | --- | --- | --- | --- | --- |
| 1 | `encounter_id` | numeric | 19 | 0 | 是 | 是 | 否 | 未导出 | 未导出 |
| 2 | `omrn` | varchar | 30 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 3 | `outpatient_ret_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 4 | `hospital_soid` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 5 | `is_del` | numeric | 6 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 6 | `created_at` | timestamp | 29 | 6 | 否 | 是 | 否 | 未导出 | 未导出 |
| 7 | `modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 8 | `birth_date` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 未导出 |
| 9 | `birth_time` | varchar | 10 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 10 | `native_prov_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 11 | `native_city_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 12 | `family_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 13 | `given_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 14 | `mid_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 15 | `full_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 16 | `pinyin` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 17 | `wubi` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 18 | `contact_family_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 19 | `contact_given_name` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 20 | `contact_mid_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 21 | `contact_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 22 | `contact_telephone_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 23 | `gender_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 24 | `age` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 25 | `age_segment_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 26 | `age_numeric` | numeric | 6 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 27 | `nationality_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 28 | `nation_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 29 | `religion_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 30 | `marital_status_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 31 | `idcard_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 32 | `idcard_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 33 | `identity_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 34 | `identity_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 35 | `telephone_no` | varchar | 64 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 36 | `education_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 37 | `degree_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 38 | `occupation_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 39 | `professional_title_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 40 | `poverty_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 41 | `special_care_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 42 | `patient_secret_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 43 | `addr_country_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 44 | `addr_province_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 45 | `addr_city_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 46 | `addr_county_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 47 | `addr_town_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 48 | `addr_village` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 49 | `addr_house_no` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 50 | `postal_code` | varchar | 8 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 51 | `addr_detail` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 52 | `company_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 53 | `company_nature_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 54 | `company_telephone` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 55 | `portrait_url` | varchar | 512 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 56 | `real_name_auth_level_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 57 | `document_type_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 58 | `child_flag` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 59 | `invoice_org_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 60 | `empi` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 61 | `health_care_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 62 | `insurance_care_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 63 | `patient_privacy_rules_id` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 64 | `native_county_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 65 | `native_town_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 66 | `retirement_account_no` | varchar | 32 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 67 | `second_name` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 68 | `document_type_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 69 | `poverty_level_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 70 | `native_city_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 71 | `addr_province_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 72 | `company_nature_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 73 | `identity_type_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 74 | `degree_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 75 | `addr_town_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 76 | `special_care_level_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 77 | `addr_city_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 78 | `occupation_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 79 | `nationality_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 80 | `marital_status_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 81 | `outpatient_ret_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 82 | `native_county_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 83 | `addr_county_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 84 | `religion_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 85 | `native_town_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 86 | `professional_title_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 87 | `addr_country_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 88 | `education_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 89 | `real_name_auth_level_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 90 | `nation_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 91 | `native_prov_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 92 | `idcard_type_des` | varchar | 256 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 93 | `patient_secret_level_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 94 | `gender_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 95 | `age_segment_des` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 96 | `identity_verification_code` | numeric | 19 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 97 | `internet_buy_flag` | numeric | 19 | 0 | 否 | 是 | 否 | 未导出 | 未导出 |
| 98 | `call_serial_num` | varchar | 128 | 0 | 否 | 否 | 否 | 未导出 | 未导出 |
| 99 | `lake_modified_at` | timestamp | 29 | 6 | 否 | 否 | 否 | 未导出 | 数据进入时间 |
| 100 | `lake_del_flag` | INTEGER | 10 | 0 | 否 | 否 | 否 | 未导出 | 数据删除标记(0-未删除,1-已删除) |

## 来源与核实

- [winex_batch1.json](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)（提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`）。
- Task `outpatient_record`（`531128499130368`）；按 `etl_task_table.id = etl_task_column.table_id` 关联，表 ID `531128925692129`，并核对 job_id、task_id、table_name。
- 100 条字段记录，100 个唯一字段。字段映射与同步配置见原始 Job，不在模型文件中重复保存。
- 待核实：实际产品/模型版本、数据库完整字段、物理主外键/约束、默认值及未提供的业务语义。
