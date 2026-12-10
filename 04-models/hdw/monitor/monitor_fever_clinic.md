# monitor_fever_clinic

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `monitor_fever_clinic` |
| 对象类型 | TABLE |
| 表注释 | 发热门诊监测记录 |
| 字段数 | 54 |
| 主键 | `fever_clinic_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `fever_clinic_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `fever_clinic_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `current_address` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 15 | `current_telephone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 17 | `temp` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 18 | `rr` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 19 | `pulse` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 20 | `sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 21 | `dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 22 | `sao2` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 23 | `brief_epih` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 24 | `vaccination_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 25 | `underlying_disease` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 26 | `level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `escort_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `escort_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `escort_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `operated_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `operated_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `operated_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `flua_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `flub_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `fluc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `hpiv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `sars_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `rsv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `adv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `pathogen_other` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `chest_ct_findings` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 43 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 48 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 51 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；54 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
