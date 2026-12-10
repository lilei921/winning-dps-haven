# bld_group_test

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_group_test` |
| 对象类型 | TABLE |
| 表注释 | 血型鉴定 |
| 字段数 | 74 |
| 主键 | `bld_group_test_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_group_test_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `bld_group_test_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `req_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `req_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `req_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `collect_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `collect_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `collect_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `collect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `test_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `test_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `test_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `test_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `labtest_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `labtest_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `labtest_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `audit_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `audit_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `audit_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `rpt_review_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `rpt_release_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `abo_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `abo_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `abo_reverse_bld_typing_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `abo_reverse_bld_typing_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `rhd_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `rhd_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `rhd_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `rhe_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `rhe_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `rhe_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `rhc_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `rhc_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `rhc_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `bld_antibody_screening_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `hbsag_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `hcv_antigen_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hiv_antigen_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `syphilis_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hcvcag_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `a_cell_antigen_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `b_cell_antigen_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `a_cell_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `b_cell_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `o_cell_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 64 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 66 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 68 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 71 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；74 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
