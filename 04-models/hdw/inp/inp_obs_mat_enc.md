# inp_obs_mat_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_mat_enc` |
| 对象类型 | TABLE |
| 表注释 | 住院产科孕产妇就诊 |
| 字段数 | 30 |
| 主键 | `encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `spouse_biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `gravidity` | smallint | — | — | — | 否 | 否 | — | — |
| 6 | `parity` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `last_menses_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `expected_birth_date` | date | — | — | — | 否 | 否 | — | — |
| 9 | `number_of_birth` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `gestational_age` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `gestational_age_day` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `miscarry_num` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `abortions_num` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `pregnant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `lactation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `gestation_week` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `gestation_day` | smallint | — | — | — | 否 | 否 | — | — |
| 18 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 24 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
