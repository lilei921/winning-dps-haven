# coop_qctag_mt_recog

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `coop_qctag_mt_recog` |
| 对象类型 | TABLE |
| 表注释 | 业务协同医技报告互信记录 |
| 字段数 | 43 |
| 主键 | `mt_recog_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mt_recog_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `inp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `outp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `recog_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `lab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `pathol_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `source_hosp_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `source_hosp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `recog_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `recog_status_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `recog_oper_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `recog_oper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `recog_oper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `mutual_recog_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `mutual_scope_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 38 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；43 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
