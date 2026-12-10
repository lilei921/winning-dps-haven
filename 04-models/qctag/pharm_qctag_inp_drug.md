# pharm_qctag_inp_drug

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pharm_qctag_inp_drug` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 69 |
| 主键 | `cli_order_item_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `stat_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `medicine_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 26 | `dose_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `volume_ml` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 30 | `qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 31 | `ddd_value` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 32 | `ddd_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `ddd_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ddd_unit_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `ddd_count` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 36 | `ivf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `iv_route_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `ivpump_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `ab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `ab_special_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `key_drug_mon_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `ped_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `ab_inj_iv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `tcm_inj_iv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `ppi_inj_iv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `pn_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `pn_single_vial_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `antiem_inj_iv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `gc_inj_iv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `ertapenem_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `imipenem_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `meropenem_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `biapenem_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `tigecycline_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；69 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
