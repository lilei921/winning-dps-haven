# raod_outp_analys_rslt_detl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `raod_outp_analys_rslt_detl` |
| 对象类型 | TABLE |
| 表注释 | 门诊问题分析结果明细 |
| 字段数 | 60 |
| 主键 | `raod_outp_analys_rslt_detl_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `raod_outp_analys_rslt_detl_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `a_cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `a_cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `a_medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `a_medicine_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `a_commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `a_commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `a_pscr_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `a_pscr_doc_by_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 12 | `a_pscr_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `a_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `a_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 15 | `a_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `a_dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `a_dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `a_dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `b_cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `b_cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `b_medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `b_medicine_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `b_commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `b_commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `b_pscr_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `b_pscr_doc_by_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 27 | `b_pscr_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `b_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `b_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `b_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `b_dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `b_dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `b_dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `tip_desc` | text | — | — | — | 否 | 否 | — | — |
| 35 | `tip_title_desc` | character varying(1000) | 1000 | — | — | 否 | 否 | — | — |
| 36 | `summary_desc` | text | — | — | — | 否 | 否 | — | — |
| 37 | `ref_desc` | text | — | — | — | 否 | 否 | — | — |
| 38 | `tip_other_desc` | text | — | — | — | 否 | 否 | — | — |
| 39 | `rslt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `rslt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `rslt_level_code` | character varying(40) | 40 | — | — | 否 | 否 | — | — |
| 42 | `rslt_title_code` | character varying(40) | 40 | — | — | 否 | 否 | — | — |
| 43 | `rslt_severity` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 44 | `rslt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `encrypt_method` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `rule_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `level_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 54 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
