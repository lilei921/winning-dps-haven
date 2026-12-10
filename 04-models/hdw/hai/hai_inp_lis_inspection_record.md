# hai_inp_lis_inspection_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_lis_inspection_record` |
| 对象类型 | TABLE |
| 表注释 | 住院检验送检记录表 |
| 字段数 | 35 |
| 主键 | `inp_lis_inspection_record_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_lis_inspection_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `apply_num_unique` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `apply_num` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `clinical_item_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `clinical_item_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `specimen_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `specimen_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `apply_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `apply_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `apply_ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `apply_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `apply_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `apply_doctor_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `sampling_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `exam_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `exam_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 23 | `third_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 29 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 32 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；35 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
