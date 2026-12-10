# bld_transfusion_ar

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_transfusion_ar` |
| 对象类型 | TABLE |
| 表注释 | 输血不良反应 |
| 字段数 | 46 |
| 主键 | `bld_adverse_reaction_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_adverse_reaction_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bld_tranfusion_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `bld_tranfusion_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `source_record_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bld_donation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `bld_component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bld_component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `bld_tranfusion_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `bld_tranfusion_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `bld_adverse_reaction_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `bld_adverse_reaction_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `bld_adverse_reaction_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `bld_adverse_reaction_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `bld_adverse_reaction_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 24 | `clinical_management` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 25 | `blood_bank_management` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 26 | `adverse_reaction_outcome` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 27 | `bld_adverse_reaction_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `bld_adverse_reaction_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `bld_adverse_reaction_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `bld_tran_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 31 | `bld_tran_vol_unit` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 32 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `created_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `created_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
