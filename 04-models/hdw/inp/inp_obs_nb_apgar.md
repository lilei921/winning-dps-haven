# inp_obs_nb_apgar

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_nb_apgar` |
| 对象类型 | TABLE |
| 表注释 | 住院产科新生儿评分 |
| 字段数 | 38 |
| 主键 | `newborn_apgar_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `newborn_apgar_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `created_by_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `apgar_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `apgar_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `apgar_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `newborn_heart_rate` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 10 | `newborn_heart_rate_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `newborn_heart_rate_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `newborn_heart_rate_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `newborn_breath_regular_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `newborn_breath_regular_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `newborn_breath_regular_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `newborn_muscle_tension_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `newborn_muscle_tension_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `newborn_muscle_tension_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `newborn_laryngeal_reflex_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `newborn_laryngeal_reflex_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `newborn_laryngeal_reflex_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `newborn_skin_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `newborn_skin_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `newborn_skin_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `newborn_fraction` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `memo` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 35 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；38 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
