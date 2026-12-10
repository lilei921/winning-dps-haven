# pe_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_encounter` |
| 对象类型 | TABLE |
| 表注释 | 体检就诊 |
| 字段数 | 88 |
| 主键 | `encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_cause` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 6 | `encounter_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `pe_register_seq_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `armymen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `armymen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `pe_register_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `pe_register_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `pe_register_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `exam_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `pe_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `org_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `department_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `department_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `department_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `pe_company_record_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `pe_company_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `pe_company_employee_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 29 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `pe_encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `pe_encounter_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `pe_encounter_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `cs_channel_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `cs_channel_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `cs_channel_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `pe_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `pe_package_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `pe_package_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `pe_appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `pe_appointed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 43 | `pe_vip_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `pe_vip_level_no` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `pe_vip_level_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `pe_privacy_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `locked_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `locked_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `locked_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `locked_by_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 52 | `locked_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `pe_registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `pe_register_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `pe_register_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `pe_register_operator_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 57 | `cancel_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `cancel_method_no` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `cancel_method_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 60 | `canceling_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `canceling_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `canceling_by_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 63 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `cancel_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 65 | `gd_print_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `gd_recovery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `gd_recovery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `gd_recovery_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `gd_recovery_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `gd_recovery_by_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 71 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `secrecy_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `secrecy_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 78 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 79 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 80 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 82 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 84 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 85 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 87 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；88 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
