# dial_medicine

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_medicine` |
| 对象类型 | TABLE |
| 表注释 | 血透用药记录 |
| 字段数 | 36 |
| 主键 | `dial_medicine_no`、`dial_main_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_medicine_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_main_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `prescribed_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `prescribed_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `exec_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `exec_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `exec_date_at` | date | — | — | — | 否 | 否 | — | — |
| 16 | `exec_time_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `medicine_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `medicine_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dosage` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dosage_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `dosage_form_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `dosage_form_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `med_pathway_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `med_pathway_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
