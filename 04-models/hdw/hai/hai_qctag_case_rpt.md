# hai_qctag_case_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_qctag_case_rpt` |
| 对象类型 | TABLE |
| 表注释 | 院感专项_院内感染报病卡 |
| 字段数 | 61 |
| 主键 | `report_fill_main_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `report_fill_main_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `biz_role_infect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `pat_infect_confirm_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `infect_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `infect_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `infect_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `infect_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `infect_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `infect_part_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `infect_part_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `infect_part_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `hai_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `miss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `late_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `clabsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `cvc_clabsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `picc_clabsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `port_clabsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `umbili_clabsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `vap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `cauti_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `hd_infection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `mdro_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `mdro_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `mdro_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `mrsa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `vre_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `crkp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `crec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `crpa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `crab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `mdro_strain_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 1 | — |
| 45 | `mdro_strain_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `inf_strain_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
