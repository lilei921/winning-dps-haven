# mahp_tumour

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_tumour` |
| 对象类型 | TABLE |
| 表注释 | 首页肿瘤信息 |
| 字段数 | 71 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `tnm_stage_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `tnm_stage_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `tnm_stage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `tnm_stage_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `tumor_stage_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `tumor_stage_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `tumor_stage_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `tnm_t_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `tnm_t_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `tnm_t_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `tnm_n_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `tnm_n_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `tnm_n_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `tnm_m_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `tnm_m_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `tnm_m_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `tumor_stage_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `tumor_stage_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `tumor_stage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `radiotherapy_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `radiotherapy_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `radiotherapy_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `radiotherapy_style_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `radiotherapy_style_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `radiotherapy_style_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `radiotherapy_device_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `radiotherapy_device_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `radiotherapy_device_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `rt_tumor_dose` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 36 | `rt_tumor_quantity` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 37 | `rt_tumor_days` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 38 | `rt_tumor_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `rt_tumor_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `rt_nodes_dose` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 41 | `rt_nodes_quantity` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 42 | `rt_nodes_days` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 43 | `rt_nodes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `rt_nodes_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `rt_metastasis_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `rt_metastasis_dose` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 47 | `rt_metastasis_quantity` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 48 | `rt_metastasis_days` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 49 | `rt_metastasis_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `rt_metastasis_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `chemotherapy_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `chemotherapy_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `chemotherapy_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `chemotherapy_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `chemotherapy_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `chemotherapy_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `cell_differentiation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `cell_differentiation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `cell_differentiation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 67 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 68 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
