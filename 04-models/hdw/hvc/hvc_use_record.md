# hvc_use_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hvc_use_record` |
| 对象类型 | TABLE |
| 表注释 | HVC_高值耗材使用记录 |
| 字段数 | 55 |
| 主键 | `hvc_use_record_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hvc_use_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `source_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `mrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `idcard_no` | character varying(18) | 18 | — | — | 否 | 否 | — | — |
| 13 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `age_year` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 17 | `age_month` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `room_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 25 | `bed_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 26 | `implant_hvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `material_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `material_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `product_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `product_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `mfr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `mfr_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `product_provider_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `product_provider_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `hvc_unit` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 36 | `hvc_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 37 | `hvc_use_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hvc_use_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `hvc_use_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `use_nurse_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `use_nurse_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `use_nurse_signature` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `use_nurse_signature_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 49 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 52 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；55 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
