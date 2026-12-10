# ads_inp_gyn_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_gyn_d` |
| 对象类型 | TABLE |
| 表注释 | ADS层-妇科住院汇总表 |
| 字段数 | 38 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 11 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 12 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 13 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 14 | `gyn_inp_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 15 | `gyn_pid_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 16 | `gyn_pid_std_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 17 | `gyn_ec_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 18 | `gyn_ec_conserv_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 19 | `gyn_ec_complex_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 20 | `gyn_ec_complex_mdt_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 21 | `gyn_ec_moltype_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 22 | `gyn_cc_init_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 23 | `gyn_cc_init_path_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 24 | `gyn_oc_nonsur_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 25 | `gyn_oc_nonsur_path_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 26 | `gyn_aub_curet_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 27 | `gyn_aub_curet_ca_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 28 | `gyn_pfd_implant_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 29 | `gyn_pfd_implant_sdm_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 30 | `gyn_pfd_implant_reg_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 31 | `gyn_endo_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 32 | `gyn_endo_recur_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 33 | `gyn_malig_lv4_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 34 | `gyn_malig_lv4_mdt_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 35 | `gyn_ec_sur_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 36 | `gyn_ec_early_low_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 37 | `gyn_ec_early_low_sln_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 38 | `gyn_ec_figo2023_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
