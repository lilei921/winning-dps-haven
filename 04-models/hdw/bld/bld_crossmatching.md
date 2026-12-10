# bld_crossmatching

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_crossmatching` |
| 对象类型 | TABLE |
| 表注释 | 交叉配血 |
| 字段数 | 59 |
| 主键 | `bld_crossmatching_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_crossmatching_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bld_crossmatching_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `abo_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `abo_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `rhd_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `rhd_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `rhd_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `rhe_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `rhe_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `rhe_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `rhc_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `rhc_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `rhc_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `bld_donation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `bld_bag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `item_qty` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 33 | `item_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `abo_recheck_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `abo_recheck_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `abo_recheck_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `rhd_recheck_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `rhd_recheck_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `rhd_recheck_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `bld_crossmatching_test_desc` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 41 | `bld_crossmatching_test_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `test_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `test_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `test_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `audit_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `audit_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `audit_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 56 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；59 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
