# pis_ptsr

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pis_ptsr` |
| 对象类型 | TABLE |
| 表注释 | 病理组织标本库 |
| 字段数 | 45 |
| 主键 | `pis_ptsr_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pis_ptsr_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pis_ptsr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `spec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `gender` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 8 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `person_id_card` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `inp_count` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `biobank_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `clinic_diag_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 14 | `registration_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `spec_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `spec_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 17 | `consent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `collect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `samp_barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `samp_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `store_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `initial_storage_volume` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `volume_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `remaining_storage_volume` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `samp_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 26 | `store_temp` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 27 | `in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `store_location_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `speci_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sub_inventory_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `ftc_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 32 | `donor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `store_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
