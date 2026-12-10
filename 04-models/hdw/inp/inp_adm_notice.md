# inp_adm_notice

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_adm_notice` |
| 对象类型 | TABLE |
| 表注释 | 住院入院通知 |
| 字段数 | 68 |
| 主键 | `outp_cert_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_register_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 2 | `outp_cert_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `bed_appointment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `marital_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `marital_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `contact_relationship_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `contact_relationship_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `contact_relationship_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `contact_telephone_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `postal_code` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `situation_statement` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 32 | `severity_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `severity_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `severity_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `planned_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `planned_adm_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `planned_adm_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `planned_adm_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `planned_adm_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `planned_adm_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `planned_adm_ward_iname` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `planned_adm_bedspace_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `payment_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `payment_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `payment_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `prepaid_amount` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 47 | `inpat_admitted_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `admission_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `admission_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `admission_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `med_insti_insur_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `inpat_admission_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `inpat_admission_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `inpat_admission_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `transfer_from_hosp_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 56 | `transfer_from_hosp_ext_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
