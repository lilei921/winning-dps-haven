# pis_wax

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pis_wax` |
| 对象类型 | TABLE |
| 表注释 | 病理蜡块 |
| 字段数 | 46 |
| 主键 | `pis_wax_block_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pis_wax_block_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pis_registration_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pis_specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `wax_block_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `tissue_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `tissue_qty` | integer | — | — | — | 否 | 否 | — | — |
| 7 | `tissue_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `tissue_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `tissue_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `wax_block_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `wax_block_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `wax_block_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `decalcification_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `renovation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `reservation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `draw_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `draw_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `draw_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `drawn_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `draw_rec_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `draw_rec_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `draw_rec_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `draw_rec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `draw_remark` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `dehydrate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `dehydrate_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `dehydrate_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `dehydrate_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `dehydrate_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `dehydrate_terminate_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `embedding_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `embedding_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `embedding_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `embedded_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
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
