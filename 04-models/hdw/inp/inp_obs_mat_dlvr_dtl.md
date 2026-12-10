# inp_obs_mat_dlvr_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_mat_dlvr_dtl` |
| 对象类型 | TABLE |
| 表注释 | 住院产科分娩详情 |
| 字段数 | 51 |
| 主键 | `inpat_obs_dlvr_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_obs_dlvr_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpat_obs_delivery_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `delivery_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `delivery_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `delivery_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `surgery_indication` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `fetal_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `fetal_position_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `fetal_position_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `fetal_head_chium_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `fetal_head_chium_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `fetal_head_chium_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `under_thorn_length` | numeric(3,1) | — | 3 | 1 | 否 | 否 | — | — |
| 14 | `fetal_head_suc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `fetal_head_suc_negpress` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 16 | `fetal_head_suc_success_num` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 17 | `fetal_head_suc_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `forcep_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `forcep_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `forcep_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `forcep_success_times` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `hipdeli_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hipdeli_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `breechdeli_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `amn_fluid_sharp_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `amn_fluid_sharp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `amn_fluid_sharp_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `amn_fluid_vol` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 29 | `unknow_amn_fluid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `surgery_name_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `surgery_name_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `surgery_indication_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `complication_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `complication_other` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 35 | `post_uterus_height_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `post_uterus_height_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `post_uterus_height_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `prom_natur_birth_measure` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 39 | `other_prom_natur_birth_mea` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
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
