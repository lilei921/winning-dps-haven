# dws_od_inp_encounter_cp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_encounter_cp_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_住院临床路径宽表 |
| 字段数 | 50 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一次住院临床路径 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一次住院临床路径 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次住院临床路径 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 14 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 15 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 当前入院入区日期时间 |
| 16 | `current_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前科室代理键 |
| 17 | `current_dept_no` | character varying | 16 | — | — | 否 | 否 | — | 当前科室编码 |
| 18 | `current_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 当前科室名称 |
| 19 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前诊疗组代理键 |
| 20 | `current_medical_group_no` | character varying | 16 | — | — | 否 | 否 | — | 当前诊疗组编码 |
| 21 | `current_medical_group_name` | character varying | 64 | — | — | 否 | 否 | — | 当前诊疗组名称 |
| 22 | `current_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 23 | `current_ward_no` | character varying | 16 | — | — | 否 | 否 | — | 当前病区编码 |
| 24 | `current_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 当前病区名称 |
| 25 | `discharged_from_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院出区日期时间 |
| 26 | `discharged_from_hospital_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间 |
| 27 | `inpatient_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院医生代理键 |
| 28 | `inpatient_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 住院医生编码 |
| 29 | `inpatient_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 住院医生名称 |
| 30 | `cli_path_execution_id` | character varying | 64 | — | — | 否 | 否 | — | 临床路径执行标识 |
| 31 | `cli_path_id` | character varying | 64 | — | — | 否 | 否 | — | 临床路径标识 |
| 32 | `cli_path_exec_status` | character varying | 64 | — | — | 否 | 否 | — | 临床路径执行状态 |
| 33 | `cli_path_exec_status_no` | character varying | 64 | — | — | 否 | 否 | — | 临床路径执行状态编码 |
| 34 | `cli_path_exec_status_name` | character varying | 64 | — | — | 否 | 否 | — | 临床路径执行状态名称 |
| 35 | `cp_enter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入径标志；1:是,0:否 |
| 36 | `cp_variation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 路径变异标志；1:是,0:否 |
| 37 | `cp_cure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 路径治愈标志；1:是,0:否 |
| 38 | `cp_turnaround_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 路径好转标志；1:是,0:否 |
| 39 | `cp_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 路径死亡标志；1:是,0:否 |
| 40 | `cp_finish_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 路径完成标志；1:是,0:否 |
| 41 | `cp_variation_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 变异次数 |
| 42 | `discharged_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 43 | `discharged_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 出院诊断编码 |
| 44 | `discharged_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 出院诊断名称 |
| 45 | `clin_pathway_key` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径代理键 |
| 46 | `clin_pathway_no` | character varying | 64 | — | — | 否 | 否 | — | 临床路径编码 |
| 47 | `clin_pathway_name` | character varying | 128 | — | — | 否 | 否 | — | 临床路径名称 |
| 48 | `cli_path_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 临床路径开始日期时间 |
| 49 | `cli_path_close_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 临床路径结束日期时间 |
| 50 | `eligible_cp_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 符合临床路径入径条件标志；1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；50 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
