# opo_qctag_org_deta

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `opo_qctag_org_deta` |
| 对象类型 | TABLE |
| 表注释 | 人体器官捐献器官明细 |
| 字段数 | 41 |
| 主键 | `don_organ_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `don_organ_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `donation_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `tran_oper_exec_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `donor_pat_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `org_proc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `transp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `organ_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `organ_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `organ_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `organ_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `organ_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `organ_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `pre_biopsy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `post_biopsy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `pres_cul_res_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `pres_cul_res_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `pres_cul_res_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `org_qua_asse_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `org_qua_asse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `org_qua_asse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `proc_org_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `org_tx_fin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `pre_proc_biop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `post_proc_biop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `marg_org_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pres_cul_pos_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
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

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；41 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
