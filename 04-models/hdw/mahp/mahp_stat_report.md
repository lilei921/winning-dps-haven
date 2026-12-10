# mahp_stat_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_stat_report` |
| 对象类型 | TABLE |
| 表注释 | 病案综合统计表 |
| 字段数 | 51 |
| 主键 | `stat_date_at`、`stat_type_no`、`report_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `stat_date_at` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 2 | `stat_type_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `stat_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `stat_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `stat_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `report_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `open_beds` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 15 | `beg_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 16 | `within_adm_all_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 17 | `within_trans_in_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 18 | `within_disch_all_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 19 | `within_disch_cure_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 20 | `within_disch_better_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 21 | `within_disch_healed_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 22 | `within_disch_death_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 23 | `within_disch_other_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 24 | `within_trans_out_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 25 | `within_trans_escort_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 26 | `end_qty` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 27 | `avg_hospital_day` | numeric(5,2) | — | 5 | 2 | 否 | 否 | 0 | — |
| 28 | `inp_total_amount` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 29 | `inp_wstrn_med_amount` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 30 | `inp_insur_amount` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 31 | `inp_insur_count` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 32 | `emergency_count` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 33 | `emergency_count_success` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 34 | `within_dcad_count` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 35 | `within_emad_count` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 36 | `within_icu_count` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 37 | `within_tobd_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 38 | `exec_hospital_area_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `exec_hospital_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 48 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
