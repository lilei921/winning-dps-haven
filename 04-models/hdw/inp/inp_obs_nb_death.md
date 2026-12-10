# inp_obs_nb_death

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_nb_death` |
| 对象类型 | TABLE |
| 表注释 | 住院产科新生儿死亡登记 |
| 字段数 | 32 |
| 主键 | `newborn_death_register_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `newborn_death_register_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `nb_death_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `nb_death_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `nb_death_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `nbdeath_rsn` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `nb_death_cause_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `nb_death_cause_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `nb_death_cause_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `nb_death_diag_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `nb_death_diag_reason_others` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `nb_death_conf_diag_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `nb_death_conf_diag_gest_week` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `mrsumm` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 15 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `record_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `record_by_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `nb_death_antenatal_conf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `nb_death_postpartum_conf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `nb_death_conf_diag_post_days` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
