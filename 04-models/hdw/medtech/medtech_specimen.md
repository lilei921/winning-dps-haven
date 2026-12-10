# medtech_specimen

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_specimen` |
| 对象类型 | TABLE |
| 表注释 | 检验标本采集记录 |
| 字段数 | 57 |
| 主键 | `medtech_specimen_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_specimen_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `specimen_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `specimen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `specimen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `medtech_lis_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `req_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `device_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `device_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `sample_place_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sample_place_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `collector_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `collector_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `collector_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `collection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `collection_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `collection_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `collection_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `barcode_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `bargroup_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `specimen_count` | integer | — | — | — | 否 | 否 | — | — |
| 41 | `third_barcode_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `source_org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `source_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `labtest_org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `labtest_org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 54 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；57 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
