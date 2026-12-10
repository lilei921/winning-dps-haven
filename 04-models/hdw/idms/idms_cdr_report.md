# idms_cdr_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `idms_cdr_report` |
| 对象类型 | TABLE |
| 表注释 | 传染病报告卡 |
| 字段数 | 105 |
| 主键 | `cdr_report_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cdr_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cdr_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `report_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `amendment_notes` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `guardian_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `guardian_idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `guardian_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `guardian_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `guardian_other_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 22 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 23 | `nation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `nation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `phone` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 27 | `jurisdiction_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `resident_addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `resident_addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `resident_addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `resident_addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `resident_addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `resident_addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `resident_addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `resident_addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `resident_addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `residence_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `patient_group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `cdr_group_no1` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `cdr_group_no2` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `cdr_group_no3` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `onset_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `diagnosis_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `diagnosis_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `diagnosis_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 56 | `diagnosis_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 57 | `cdr_level1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `cdr_level1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `cdr_level2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `cdr_level2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `cdr_level3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `cdr_level3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `hepatitis_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `hepatitis_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `cdr_other_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `cdr_other_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `isxtzz` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `lbbz` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `szkbbz` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `xbbz` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `hepatitis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 73 | `rpt_org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `rpt_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `rpt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `rpt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `rpt_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `rpt_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `rpt_ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `rpt_ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 81 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 82 | `reviewed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `reviewed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `reviewed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 85 | `reviewed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `reviewed_note` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 87 | `org_telephone` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 88 | `withdrawal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `withdrawal_note` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 90 | `revise_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 91 | `cdc_receive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `cdc_cardid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `cdc_error_info` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 94 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `sys_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 97 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 98 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 99 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 101 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 102 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 103 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；105 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
