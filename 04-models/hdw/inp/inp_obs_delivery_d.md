# inp_obs_delivery_d

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_delivery_d` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 48 |
| 主键 | `hosp_scope_soid`、`sys_soid`、`delivery_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hospital_key` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 4 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 5 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 7 | `sys_data_source` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 8 | `is_del` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 12 | `delivery_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 14 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 15 | `encounter_type_key` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 16 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 17 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 18 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 是 | — | — |
| 19 | `dept_key` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 20 | `delivery_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 21 | `birth_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 22 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 23 | `gw28_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 24 | `cesarean_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 25 | `nullipara_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 26 | `vaginal_delivery_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 27 | `spinal_anesthesia_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 28 | `intrapartum_cs_convert_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 29 | `preterm_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 30 | `gw28_delivery_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 31 | `cesarean_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 32 | `nullipara_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 33 | `nullipara_cesarean_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 34 | `vaginal_delivery_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 35 | `vaginal_spinal_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 36 | `preterm_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 37 | `early_preterm_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 38 | `early_preterm_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 39 | `pph_sev_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 40 | `pph_sev_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 41 | `pph_sev_bt_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 42 | `pph_sev_bt_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 43 | `maternal_death_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 44 | `maternal_death_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 45 | `hysterectomy_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 46 | `hysterectomy_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 47 | `unplanned_reoperation_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 48 | `unplanned_reoperation_pat_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
