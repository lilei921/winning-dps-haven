# ids_register_info

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ids_register_info` |
| 对象类型 | TABLE |
| 表注释 | IDS就诊预约信息 |
| 字段数 | 43 |
| 主键 | `register_id`、`hospital_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `register_id` | numeric(19,0) | — | 19 | 0 | 是 | 是 | — | — |
| 2 | `biz_initial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `biz_resource_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 4 | `biz_resource_pool_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 5 | `cancel_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `cancel_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `dept_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 8 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `doctor_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 10 | `doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ess_category_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 15 | `ess_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `noon_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `order_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `org_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 20 | `org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `patient_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 22 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `register_type` | numeric(9,0) | — | 9 | 0 | 否 | 否 | — | — |
| 24 | `stop_flag` | numeric(9,0) | — | 9 | 0 | 否 | 否 | — | — |
| 25 | `success_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `total_fee` | numeric(19,2) | — | 19 | 2 | 否 | 否 | — | — |
| 27 | `user_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 28 | `visit_begin_time` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `visit_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `visit_end_time` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `ess_id` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 32 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
