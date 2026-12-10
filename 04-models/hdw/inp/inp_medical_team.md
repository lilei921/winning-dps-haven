# inp_medical_team

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_medical_team` |
| 对象类型 | TABLE |
| 表注释 | 住院患者所在医疗组 |
| 字段数 | 28 |
| 主键 | `inpat_med_team_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_med_team_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `medical_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `medical_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `medical_team_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `operated_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `operated_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 23 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 25 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；28 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
