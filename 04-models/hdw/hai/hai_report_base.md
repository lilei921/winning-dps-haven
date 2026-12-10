# hai_report_base

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_report_base` |
| 对象类型 | TABLE |
| 表注释 | 院感报告卡填报信息 |
| 字段数 | 51 |
| 主键 | `hai_report_base_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_report_base_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `report_fill_main_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `visit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medical_record_num` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `biz_role_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `biz_role_sex_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 8 | `biz_role_age` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `bed_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `pat_in_date` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `pat_manager_doctor` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `biz_role_diag` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `discharged_date` | date | — | — | — | 否 | 否 | — | — |
| 14 | `inp_day_count` | smallint | — | — | — | 否 | 否 | — | — |
| 15 | `house_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `baby_birth_weight` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `baby_current_weight` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `biz_role_infect_diag_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `biz_role_infect_diag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `biz_role_infect_part_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `biz_role_infect_part_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `pat_infect_confirm_date` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `biz_role_infect_at` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `resis_mchan_flag_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `resis_mchan_flag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `biz_role_infect_dept_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 27 | `biz_role_infect_dept_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `biz_role_infect_ward_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 29 | `biz_role_infect_ward_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `biz_role_dx_relation_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `biz_role_dx_relation_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `biz_role_outcome_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `biz_role_outcome_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `biz_role_outcome_date` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 35 | `pat_infect_diag_relation` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 36 | `biz_role_rsk_factor_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 37 | `biz_role_rsk_factor_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 38 | `biz_role_medical_history` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `biz_role_birth_date` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 48 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
