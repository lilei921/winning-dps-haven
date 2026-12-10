# hrp_empl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hrp_empl` |
| 对象类型 | TABLE |
| 表注释 | 职工信息表 |
| 字段数 | 92 |
| 主键 | `empl_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `empl_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `empl_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `empl_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `gender_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `idcard_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `empl_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `empl_email` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `procreative_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `political_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `political_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `first_work_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `work_start_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `work_end_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `residential_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `nationality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `nationality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `ethnic_group_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `ethnic_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `staff_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `empl_work_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `empl_work_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `position_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `position_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `appt_expertise_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `appt_expertise_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `expertise_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `expertise_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `talent_pool_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `title_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `title_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `title_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `title_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `title_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `title_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `empl_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `empl_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `lic_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `doc_lic_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `reg_nurse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `nurse_lic_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `anes_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `emergency_staff_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `hemo_expertise_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `education_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `education_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `phy_practice_scope_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `phy_practice_scope_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `phy_practice_scope_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `phy_practice_scope_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `highest_degree_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `highest_degree_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 64 | `highest_edu_college_code` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 65 | `highest_edu_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `highest_degree_college_code` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 67 | `highest_degree_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `personal_summary` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 69 | `yearend_summary` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 70 | `entry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `entry_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `entry_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 74 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 75 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 76 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 78 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 80 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 81 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 82 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 83 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `on_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `primary_prac_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `work_end_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `work_end_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 89 | `tcm_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `ped_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `psy_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `fixed_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；92 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
