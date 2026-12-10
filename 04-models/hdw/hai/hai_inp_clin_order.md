# hai_inp_clin_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_clin_order` |
| 对象类型 | TABLE |
| 表注释 | 住院患者医嘱信息表 |
| 字段数 | 55 |
| 主键 | `inp_clin_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_clin_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `order_num` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `group_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 7 | `drugs_cls_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `drugs_cls_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `order_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `order_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `begin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `end_doctor_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `end_doctor_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `doctor_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `doctor_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `idm` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `gg_idm` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `lc_idm` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `item_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `drugs_specs` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `single_dose` | numeric(14,6) | — | 14 | 6 | 否 | 否 | — | — |
| 27 | `single_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `usage_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `usage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `frequency_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `frequency_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surgery_room_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 33 | `exec_dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `memo` | text | — | — | — | 否 | 否 | — | — |
| 36 | `order_content` | text | — | — | — | 否 | 否 | — | — |
| 37 | `clin_order_status_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `exec_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 42 | `third_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `current_record_at` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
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
