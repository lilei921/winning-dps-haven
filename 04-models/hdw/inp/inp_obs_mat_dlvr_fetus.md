# inp_obs_mat_dlvr_fetus

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_mat_dlvr_fetus` |
| 对象类型 | TABLE |
| 表注释 | 住院产科分娩胎儿 |
| 字段数 | 96 |
| 主键 | `inpat_obs_dlvr_fetus_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_obs_dlvr_fetus_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpat_obs_delivery_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `fetus_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `birth_weight` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 9 | `birth_height` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 10 | `dlvr_program_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `birth_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `placenta_peel_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `placenta_surface_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `placenta_strip_weight` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 16 | `place_strip_length` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 17 | `placenta_strip_width` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 18 | `placenta_strip_thick` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 19 | `umbcord_attach_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `umbcord_wind_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `umbcord_wind_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `total_labor_minute` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `placenta_intact_degree_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `placenta_size_length` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 25 | `placenta_size_width` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 26 | `placenta_size_thick` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 27 | `placenta_cifi_degree_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `calcification_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `fetus_membranes_intact_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `fetus_membranes_residual_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `fetus_membranes_res_size_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `fetus_membranes_distance` | numeric(3,1) | — | 3 | 1 | 否 | 否 | — | — |
| 33 | `umbcord_length` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 34 | `umbcord_twine_num` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `umbilical_cord_ligation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `umbilical_cord_ligation_other` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 37 | `pos_amn_fluid` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 38 | `pos_amn_fluid_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `pos_amn_fluid_remark` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `fetus_produce_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `fetus_delivery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `second_labor_hour` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `second_labor_minute` | smallint | — | — | — | 否 | 否 | — | — |
| 44 | `placenta_delivery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `third_labor_minute` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `total_labor_hour` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `third_labor_hour` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `umb_wind_round_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `umb_wind_round_num` | numeric(3,1) | — | 3 | 1 | 否 | 否 | — | — |
| 50 | `umbcord_wind_other_cont` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 51 | `duration_pregnancy_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `placenta_malformation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `placenta_attach_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `placenta_other_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `umb_tie_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `umb_tie_stiat_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `ftl_dlvr_pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `dlvr_diff_degree_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `dlvr_operation_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 60 | `induced_labor_way` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 61 | `nbdeath_rsn` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 62 | `membrane_rupture_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `amn_fluid_clear_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `fetus_membr_res_other_cond` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 65 | `delivery_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `fetal_prolapse_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `umbcord_wind_position` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 68 | `rough_placenta_size_length` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 69 | `rough_placenta_size_width` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 70 | `rough_placenta_size_thick` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 71 | `umbcord_wind_neck_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `umbcord_wind_neck_num` | smallint | — | — | — | 否 | 否 | — | — |
| 73 | `umbcord_wind_neck_round_num` | smallint | — | — | — | 否 | 否 | — | — |
| 74 | `placenta_other_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `placenta_size_weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 76 | `fetus_membranes_memo` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 77 | `umbcord_special_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `malformation_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 79 | `fetal_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `other_dlvr_program_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 81 | `accessory_placenta_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `accessory_placenta_length` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 83 | `accessory_placenta_width` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 84 | `accessory_placenta_thick` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 85 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 86 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 87 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 88 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 90 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 92 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 93 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 94 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；96 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
