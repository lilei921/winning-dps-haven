# dict_employee

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_employee` |
| 对象类型 | TABLE |
| 表注释 | 字典-员工代码 |
| 字段数 | 71 |
| 主键 | `employee_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_employee_serial_no_seq'::regclass) | — |
| 2 | `employee_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `user_id` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 15 | `sex_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `sex_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `sex_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `marital_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `marital_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `employee_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `employee_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `employee_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `highest_expertise_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `highest_expertise_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `highest_expertise_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `admin_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `admin_position_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `admin_position_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `employee_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `employee_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `employee_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `entry_date_at` | date | — | — | — | 否 | 否 | — | — |
| 34 | `resign_date_at` | date | — | — | — | 否 | 否 | — | — |
| 35 | `nurscategory` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `employee_intro_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 37 | `employee_specialty` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 38 | `employee_id_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `employee_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `doc_lic_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `nurse_lic_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `medins_info_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 43 | `local_medins_info_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `national_medins_info_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 45 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `appointed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `portrait_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 49 | `signature_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 50 | `signature_hash` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 51 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `secrecy_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `secrecy_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 60 | `reserved_01` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 61 | `reserved_02` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `reg_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `on_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `primary_prac_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
