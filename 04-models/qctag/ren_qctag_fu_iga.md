# ren_qctag_fu_iga

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ren_qctag_fu_iga` |
| 对象类型 | TABLE |
| 表注释 | 肾病专业_IgA肾病随访记录 |
| 字段数 | 44 |
| 主键 | `followup_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `followup_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `iga_main_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `thpy_strt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 19 | `dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 20 | `bsl_crea_umol` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 21 | `fu_crea_umol` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 22 | `fu_24h_urp_g` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `iga_fu_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `iga_bp_ctrl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `iga_ren_worsen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `iga_prot_lt1g_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 38 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `fu_management_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本次实际进入IgA随访管理的时间。按医院、来源、患者及本起点对应管理过程；不以预约、就诊默认日期或记录建立时间代替。重新管理填写新的实际起点。 |
| 43 | `fu_management_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本次IgA随访管理实际结束时间。明确退出填写，并与fu_management_exit_flag对应；不得用末次随访、任务关闭或统计截止回填。 |
| 44 | `fu_management_exit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | 本次IgA随访管理明确退出状态：98175已退出，98176确认仍在管理，NULL未确认。已退出需实际结束时间；结束时间为空不单独证明仍在管理。 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；44 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
