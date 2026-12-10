# treatment_ivr_therapy

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `treatment_ivr_therapy` |
| 对象类型 | TABLE |
| 表注释 | 介入治疗记录 |
| 字段数 | 65 |
| 主键 | `treatment_ivr_therapy_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `treatment_ivr_therapy_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `adm_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `adm_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `adm_room_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `enc_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `age` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 22 | `cli_order_requisition_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `cli_order_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cli_order_req_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cli_order_req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `treat_oprt_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `treat_oprt_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `treat_oprt_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `ivr_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `ivr_room_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `ivr_room_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `ext_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `image_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ivr_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `ivr_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `ivr_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `ivr_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `ivr_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `ivr_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `ivr_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `ivr_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `ivr_doctor1_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `ivr_doctor1_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `ivr_doctor1_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `ivr_doctor2_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `ivr_doctor2_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `ivr_doctor2_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `ivr_content_desc` | text | — | — | — | 否 | 否 | — | — |
| 50 | `ivr_process_desc` | text | — | — | — | 否 | 否 | — | — |
| 51 | `ivr_chart_format` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `ivr_chart_content` | text | — | — | — | 否 | 否 | — | — |
| 53 | `ivr_chart_location` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 54 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 57 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 62 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；65 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
