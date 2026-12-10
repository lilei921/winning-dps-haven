# inp_obs_nb_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_nb_enc` |
| 对象类型 | TABLE |
| 表注释 | 住院产科新生儿就诊 |
| 字段数 | 27 |
| 主键 | `encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `curr_hospital_born_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 3 | `mat_dlv_newborn_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `mother_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `newborn_admitted_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `newborn_mother_one_bed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `newborn_direction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `newborn_direction_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 10 | `newborn_direction_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `newborn_performer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `newborn_performer_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `sec_newborn_performer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `sec_newborn_performer_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 17 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 21 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 24 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；27 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
