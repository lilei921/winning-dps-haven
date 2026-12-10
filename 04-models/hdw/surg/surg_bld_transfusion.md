# surg_bld_transfusion

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_bld_transfusion` |
| 对象类型 | TABLE |
| 表注释 | 手术输血 |
| 字段数 | 36 |
| 主键 | `surg_blood_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_blood_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `source_record_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `bld_component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `bld_component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `bld_donation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bld_bags_barcode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bld_tran_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bld_tran_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `bld_tran_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `bld_tran_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 20 | `bld_tran_vol_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `bld_transfused_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `bld_tran_react_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `bld_tran_method_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `self_bld_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
