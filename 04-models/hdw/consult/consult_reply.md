# consult_reply

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `consult_reply` |
| 对象类型 | TABLE |
| 表注释 | 住院会诊答复 |
| 字段数 | 33 |
| 主键 | `inpatient_consult_reply_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpatient_consult_reply_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inp_consult_apply_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inp_emr_set_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `emr_resource_location` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 5 | `inp_consult_reply_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inp_consult_reply_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `inp_consult_reply_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inp_consult_treatment_advice` | text | — | — | — | 否 | 否 | — | — |
| 9 | `consult_replay_content` | text | — | — | — | 否 | 否 | — | — |
| 10 | `consult_reply_ca_info` | text | — | — | — | 否 | 否 | — | — |
| 11 | `consult_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `consult_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `consult_order_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `consult_bill_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `consult_bill_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `consult_bill_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `consult_bill_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `invited_reply_dept_info` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 19 | `status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `created_by_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
